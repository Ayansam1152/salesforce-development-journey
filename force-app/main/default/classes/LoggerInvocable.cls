public with sharing class LoggerInvocable {
    @InvocableMethod(
    label='Create log record for tracing purpose!'
        description='Logs a message to the custom Logger object'
        category='System Log'
        iconName = 'slds:utility:bug')
        
    public static void log(List<request> requestList){
        if(requestList.size() > 0){
            Request req = requestList[0];
            
            System_Log__c logger = new CustomLogger(UserInfo.getUserId())
                .withSource(req.source)
                .withLogLevel(req.logLevel)
                .withPriority(req.priority)
                .withTransactionId(CustomLogger.getTransactionId())
                .withEnvironment(CustomLogger.ENVIRONMENT)
                .withLogMessage(req.logMessage)
                .withStackTrace(req.stackTrace)
                .withProcessType(CustomLogger.getProcessType())
                .withMethodName('NA')
                .withRecordId(req.recordId)
                .withRecordName(req.recordName)
                .withRecordType(req.objectLabel)
                .buildWithoutInsert();
            
            logger.FlowType__c = req.flowType;
            logger.FlowNode__c = req.flowNode;
            logger.FlowInterviewGUID__c = req.flowInterviewGuid;
            logger.Status__c = 'Success';
            
            insert logger;
            
        }
    }
    
    public class Request{
        @invocableVariable(label ='The Source of the log record. i.e Flow' required=true)
        public String source;
        
        @invocableVariable(label ='Log Level'
        description='Provide the level of the Log. Valid values are: DEBUG, INFO, WARN, ERROR' required=true)
            public String logLevel;
        
        @invocableVariable(label ='Priority'
        description='Provide the priority of the Log. Valid values are: LOW, MEDIUM, CRITICAL' required=true)
            public String priority;
        
        @invocableVariable(label ='Log Title'
        description='Title of the Log. e.g. Error While creating record' required=true)
            public String logMessage;
        
        @invocableVariable(label ='Log Details'
        description='Provide the more info about the Log eg. Error details or additional context' required=true)
            public String stackTrace;
        
        @invocableVariable(label ='Type of the Flow'
        description='Valid values are Screen Flow, Record Trigger Flow, Scheduled Flow, Auto Launched Flow, Approval Process, Platform Event Trigger Flow' required=true)
            public String flowType;
        
        @invocableVariable(label ='Flow Element Name'
        description='Provide the label of the flow element which is failing' required=true)
            public String flowNode;
        
        @invocableVariable(label ='Unique Flow Interview Id' required=true)
        public String flowInterviewGuid;
        
        @invocableVariable(label ='Id of the record which is failing'
        required=false)
            public String recordId;
        
        @invocableVariable(label ='The name Identifier of the record which is failing'
        description='The name identifier. eg. CaseNumber for case, name for account' required=false)
            public String recordName;
        
        @invocableVariable(label ='Object Label'
        description='The Object level. eg. Account, Opportunity, Order, System Log' required=false)
            public String objectLabel;
        
    }
    
}