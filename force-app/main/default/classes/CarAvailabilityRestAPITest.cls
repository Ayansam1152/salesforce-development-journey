/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 *
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class CarAvailabilityRestAPITest {
    @testSetup
    static void setupTestData() {
        List<Contact> contacts = TestDataFactory.createContacts(1);
        List<Car__c> cars  = TestDataFactory.createCars(1);
        List<Booking__c> bookings = TestDataFactory.createBookings(1, contacts, cars);
    }
    
    @isTest
    public static void getAvailableCars()
    {
        Test.startTest();
        CarAvailabilityRestAPI.ResponseWrapper response = requestCars(
            formatDate(Date.today().addDays(10)),
            formatDate(Date.today().addDays(15)),
            'Pune',
            null,
            null
        );
        
        Test.stopTest();
        
        // System.debug(response);
        System.assertEquals(true, response.isSuccess);
        System.assertEquals(200, RestContext.response.statusCode);
    }

    @isTest
    static void returnsBadRequestWhenDatesAreMissing() {
        CarAvailabilityRestAPI.ResponseWrapper response = requestCars(
            null,
            formatDate(Date.today().addDays(1)),
            'Pune',
            null,
            null
        );

        System.assertEquals(false, response.isSuccess);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals('Start date and end date are required', response.message);
    }

    @isTest
    static void returnsBadRequestWhenLocationIsMissing() {
        CarAvailabilityRestAPI.ResponseWrapper response = requestCars(
            formatDate(Date.today().addDays(1)),
            formatDate(Date.today().addDays(2)),
            ' ',
            null,
            null
        );

        System.assertEquals(false, response.isSuccess);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals('Location is required', response.message);
    }

    @isTest
    static void returnsBadRequestWhenDatesAreInvalidOrReversed() {
        CarAvailabilityRestAPI.ResponseWrapper invalidDateResponse = requestCars(
            'not-a-date',
            'also-not-a-date',
            'Pune',
            null,
            null
        );

        System.assertEquals(false, invalidDateResponse.isSuccess);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assert(invalidDateResponse.message.startsWith('Invalid date format.'));

        CarAvailabilityRestAPI.ResponseWrapper reversedDateResponse = requestCars(
            formatDate(Date.today().addDays(2)),
            formatDate(Date.today().addDays(1)),
            'Pune',
            null,
            null
        );

        System.assertEquals(false, reversedDateResponse.isSuccess);
        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals('Start date cannot be after end date', reversedDateResponse.message);
    }

    @isTest
    static void appliesOptionalFiltersAndReturnsEmptyResults() {
        CarAvailabilityRestAPI.ResponseWrapper filteredResponse = requestCars(
            formatDate(Date.today().addDays(10)),
            formatDate(Date.today().addDays(15)),
            'Pune',
            'Petrol',
            'Automatic'
        );
        System.assertEquals(true, filteredResponse.isSuccess);
        System.assertEquals(1, filteredResponse.availableCars.size());

        CarAvailabilityRestAPI.ResponseWrapper emptyResponse = requestCars(
            formatDate(Date.today().addDays(10)),
            formatDate(Date.today().addDays(15)),
            'No Matching Location',
            null,
            null
        );
        System.assertEquals(false, emptyResponse.isSuccess);
        System.assertEquals(200, RestContext.response.statusCode);
        System.assertEquals(0, emptyResponse.availableCars.size());
    }

    private static CarAvailabilityRestAPI.ResponseWrapper requestCars(
        String startDate,
        String endDate,
        String location,
        String fuelType,
        String transmissionType
    ) {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        if (startDate != null) {
            req.params.put('startDate', startDate);
        }
        if (endDate != null) {
            req.params.put('endDate', endDate);
        }
        if (location != null) {
            req.params.put('location', location);
        }
        if (fuelType != null) {
            req.params.put('fuelType', fuelType);
        }
        if (transmissionType != null) {
            req.params.put('transmissionType', transmissionType);
        }

        RestContext.request = req;
        RestContext.response = res;
        return CarAvailabilityRestAPI.getAvailableCars();
    }
    
    private static String formatDate(Date inputDate){
        return inputDate.year()+'-'+inputDate.month()+'-'+inputDate.day();
    }
}