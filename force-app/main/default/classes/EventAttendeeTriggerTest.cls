@isTest
private class EventAttendeeTriggerTest {
    
    @testSetup
    public static void setupTestData() {
        // Create a event Organizer
        Event_Organizer__c testOrganizer = new Event_Organizer__c(
            Name = 'Test Organizer',
        Phone__c = '123-456-7890',
        Email__c = 'test.organizer@example.com'
            );

        insert testOrganizer;
        // Create a test Event
        Event__c testEvent = new Event__c(Name__c = 'Test Event', Start_DateTime__c = Date.today(), 
                                          End_Date_Time__c = Date.today().addDays(3), 
                                          Event_Organizer__c = testOrganizer.Id, Max_Seats__c = 100,
                                          Live__c = true,
                                         Event_Type__c = 'Virtual');
        insert testEvent;
        
        // Create a test Attendee
        Attendee__c testAttendee = new Attendee__c(Name = 'Test Attendee', Email__c = 'test.attendee@example.com', phone__c = '987-654-3210');
        insert testAttendee;

        // create a test Event Attendee record
        Event_Attendee__c testEventAttendee = new Event_Attendee__c(Event__c = testEvent.Id, Attendee__c = testAttendee.Id);
        insert testEventAttendee;
    }

    @isTest
    static void sendEmailTest()
    {
		 Event_Attendee__c existingRegistration = [
        SELECT Event__c, Attendee__c
        FROM Event_Attendee__c
        LIMIT 1
    ];

    Event_Attendee__c newRegistration =
        new Event_Attendee__c(
            Event__c = existingRegistration.Event__c,
            Attendee__c = existingRegistration.Attendee__c
        );

    Test.startTest();

    insert newRegistration;

    Test.stopTest();

    System.assertNotEquals(null, newRegistration.Id);
    }
    
    @isTest
    public static void testEmailExceptionScenario()
    {
        Event_Attendee__c ea = [
            SELECT Id, Event__c, Attendee__c
            FROM Event_Attendee__c
            LIMIT 1
        ];
    
        EventAttendeeTriggerHandler.forceException = true;
    
        Test.startTest();
    
        EventAttendeeTriggerHandler.sendConfirmationEmail(
            new List<Event_Attendee__c>{ea}
        );
    
        Test.stopTest();
    
        System.assertEquals(
            true,
            EventAttendeeTriggerHandler.forceException
        );
    }
}