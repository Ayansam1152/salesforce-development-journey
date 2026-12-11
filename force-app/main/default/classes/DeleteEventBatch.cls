public with sharing class DeleteEventBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    // Retain state across batch execute() transactions
    private Integer totalRecordsProcessed = 0;
    private Integer totalRecordsDeleted = 0;
    private Integer totalRecordsFailed = 0;
    
    private List<String> failureMessages = new List<String>();
    
    public Database.QueryLocator start(Database.BatchableContext context) {
        // TODO: add a WHERE clause to filter records
        String query = 'SELECT Id, Name FROM Event__c WHERE Live__c = true AND End_Date_Time__c < LAST_N_MONTHS:2';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext context, List<Event__c> eventList) {
        if (eventList.isEmpty()) {
            return;
        }
        
        // Master-Detail cascade deletion handles child records
        Database.DeleteResult[] results =
            Database.delete(eventList, false);
        
        for (Integer i = 0; i < results.size(); i++) {
            
            if (results[i].isSuccess()) {
                
                totalRecordsDeleted++;
                
                System.debug(
                    'Event deleted successfully: ' + eventList[i].Id
                    );
                
            } else {
                
                totalRecordsFailed++;
                
                for (Database.Error err : results[i].getErrors()) {
                    
                    String errorMessage =
                        'Event Id: ' + eventList[i].Id +
                        ' | Status: ' + err.getStatusCode() +
                        ' | Error: ' + err.getMessage();
                    
                    failureMessages.add(errorMessage);
                    
                    System.debug(errorMessage);
                }
            }
        }
    }
    
    public void finish(Database.BatchableContext context) {
        AsyncApexJob job = [
            SELECT Id, Status, JobItemsProcessed,
                   TotalJobItems, NumberOfErrors
            FROM AsyncApexJob
            WHERE Id = :context.getJobId()
        ];
        
        System.debug('========== EVENT CLEANUP SUMMARY ==========');
        System.debug('Batch Status: ' + job.Status);
        System.debug('Total Events Deleted: ' + totalRecordsDeleted);
        System.debug('Total Events Failed: ' + totalRecordsFailed);
        System.debug('Batch Errors: ' + job.NumberOfErrors);
        System.debug('Batch Items Processed: ' + job.JobItemsProcessed);
        System.debug('============================================');
        
        if (!failureMessages.isEmpty()) {
            System.debug('========== FAILURE DETAILS ==========');
            
            for (String message : failureMessages) {
                System.debug(message);
            }
        }
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new String[] {'ayansam1152@gmail.com'});
        email.setSubject('Batch Processing Completed: Event Deletion');
        email.setSenderDisplayName('Event Deletion Batch');
        
        email.setHtmlBody('The batch processing for deleting Event__c records has completed successfully. Please check the logs for any errors.');
        
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{email});
        System.debug('Email prepared for attendee: ' + email.getToAddresses());
    }
}