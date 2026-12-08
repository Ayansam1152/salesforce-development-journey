public class LoggerQueueable Implements Queueable {

    private List<System_Log__c> logRecords;
    
    public LoggerQueueable(System_Log__c logRecord) {
        logRecords = new List<System_Log__c>();
        logRecords.add(logRecord);
    }

    public LoggerQueueable(List<System_Log__c> logRecords) {
        this.logRecords = logRecords;
    }

    public void execute(QueueableContext context){
        if(logRecords != null && !logRecords.isEmpty()){
            Database.insert(logRecords, false, AccessLevel.SYSTEM_MODE);
        }
    }
}