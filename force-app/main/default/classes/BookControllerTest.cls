@isTest
private class BookControllerTest {
    private class BookSearchResponseMock implements HttpCalloutMock {
        private Integer statusCode;
        private String responseBody;

        BookSearchResponseMock(Integer statusCode, String responseBody) {
            this.statusCode = statusCode;
            this.responseBody = responseBody;
        }

        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(statusCode);
            response.setBody(responseBody);
            return response;
        }
    }

    @isTest
    static void testSearchBooks_success()
    {
        //Arrange
        Test.setMock(HttpCalloutMock.class, new BookApiMock());

        // Act
        Test.startTest();
        String result = BookController.searchBooks('Atomic Habit');
        List<BookSearchController.BookDTO> result2 = BookSearchController.searchBooks('Atomic Habit');
        Test.stopTest();

        //Assert

        System.assertNotEquals(null, result, 'Response should not be null');
        System.assert(result.contains('"success":true'), 'Expected successful API response');
        System.assert(result.contains('Atomic Habit'), 'Expected book was not returned');

        System.assertNotEquals(null, result2[0], 'Response should not be null');
        System.assert(result2[0].name.contains('Atomic Habit'), 'Expected book was not returned');
        System.assertEquals(
            'https://i.dr.com.tr/cache/book.jpg',
            result2[0].image,
            'Expected the relative image path to be normalized.'
        );
    }

    @isTest
    static void testSearchBooksReturnsEmptyListWhenApiResultIsNull() {
        Test.setMock(
            HttpCalloutMock.class,
            new BookSearchResponseMock(200, '{"success":true,"result":null}')
        );

        Test.startTest();
        List<BookSearchController.BookDTO> result = BookSearchController.searchBooks('No Results');
        Test.stopTest();

        System.assertEquals(0, result.size());
    }

    @isTest
    static void testSearchBooksWrapsNonSuccessStatus() {
        Test.setMock(
            HttpCalloutMock.class,
            new BookSearchResponseMock(503, '{"message":"Unavailable"}')
        );

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            BookSearchController.searchBooks('Unavailable');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Expected a non-success status to be surfaced.');
    }

    @isTest
    static void testSearchBooksWrapsMalformedApiResponse() {
        Test.setMock(
            HttpCalloutMock.class,
            new BookSearchResponseMock(200, 'not json')
        );

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            BookSearchController.searchBooks('Malformed');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Expected malformed JSON to be surfaced.');
    }
}