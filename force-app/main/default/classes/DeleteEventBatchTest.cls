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
private class DeleteEventBatchTest {
    
    @testSetup
    static void setupTestData()
    {
        // Create a event Organizer
        Event_Organizer__c testOrganizer = new Event_Organizer__c(
            Name = 'Test Organizer',
        Phone__c = '123-456-7890',
        Email__c = 'test.organizer@example.com'
            );
        
        insert testOrganizer;
        
        List<Event__c> eventsToInsert = new List<Event__c>();
        
        for(Integer i=1;i<=200;i++)
        {
            // Create a test Event
            Event__c testEvent = new Event__c(Name__c = 'Test Event'+i,
            Start_DateTime__c = Date.today().addDays(-500+i),
            End_Date_Time__c = Date.today().addDays(-400+i),
            Event_Organizer__c = testOrganizer.Id, Max_Seats__c = 100,
            Live__c = true,
            Event_Type__c = 'Virtual');
            
            eventsToInsert.add(testEvent);
        }
        
        insert eventsToInsert;
        
    }
    
    @isTest
    static void testDeleteEventBatch()
    {
        Test.startTest();
        
        DeleteEventBatch deleteBatch = new DeleteEventBatch();
        Database.executeBatch(deleteBatch,200);
        
        Test.stopTest();
    }
}