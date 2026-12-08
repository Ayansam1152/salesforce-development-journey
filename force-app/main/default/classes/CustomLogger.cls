public class CustomLogger {
    public static Final String ENVIRONMENT;
    private System_Log__c log;
    private static String transactionId;
    private static Boolean isTransactionIdGenerated = false;
    
    static
    {
        Boolean isSandbox = [SELECT Id, IsSandbox FROM Organization].IsSandbox;
        
        ENVIRONMENT = isSandbox ? 'Sandbox' : 'Production';
    }
    
    public CustomLogger(String userId)
    {
        log = new System_Log__c(User__c = userId, Request_ID__c = System.Request.getCurrent().getRequestId());
    }
    
    public static String getTransactionId()
    {
        if(isTransactionIdGenerated == false)
        {
            transactionId = UUID.randomUUID().toString();
            isTransactionIdGenerated = true;
        }
        
        return transactionId;
    }
    
    public static String getProcessType() {
        // 1. Check Trigger context first (Quiddity reflects the transaction entry point, not the current stack)
        if (Trigger.isExecuting) {
            return 'Trigger';
        }
        
        System.Quiddity q = System.Request.getCurrent().getQuiddity();
        
        switch on q {
            when AURA {
                return 'LWC';
            }
            when BATCH_APEX {
                return 'Batch';
            }
            when INVOCABLE_ACTION {
                return 'Flow';
            }
            when REST, SOAP, BULK_API, INBOUND_EMAIL_SERVICE {
                return 'Integration';
            }
            when else {
                // Covers SYNCHRONOUS, QUEUEABLE, FUTURE, SCHEDULED, ANONYMOUS, VF, etc.
                return 'Apex';
            }
        }
    }
    
    public CustomLogger withLimitSnapshots(String value)
    {
        Map<String,Object> limits = new Map<String,Object>{
            'label' => value,
            'cpuTime' => new Map<String, Integer>{
                'used' => Limits.getCpuTime(),
                'limit' => Limits.getLimitCpuTime()
            },
            'heapSize' => new Map<String,Integer>{
                'used' => Limits.getHeapSize(),
                'limit' => Limits.getLimitHeapSize()
            },
            'soqlQueries' => new Map<String,Integer>{
                'used' => Limits.getQueries(),
                'limit' => Limits.getLimitQueries()
            },
            'queryRows' => new Map<String,Integer>{
                'used' => Limits.getQueryRows(),
                'limit' => Limits.getLimitQueryRows()
            },
            'dmlStatements' => new Map<String,Integer>{
                'used' => Limits.getDmlStatements(),
                'limit' => Limits.getLimitDmlStatements()
            },
            'dmlRows' => new Map<String,Integer>{
                'used' => Limits.getDmlRows(),
                'limit' => Limits.getLimitDmlRows()
            },
            'callouts' => new Map<String,Integer>{
                'used' => Limits.getCallouts(),
                'limit' => Limits.getLimitCallouts()
            },
            'futureCalls' => new Map<String,Integer>{
                'used' => Limits.getFutureCalls(),
                'limit' => Limits.getLimitFutureCalls()
            },
            'queueableJobs' => new Map<String,Integer>{
                'used' => Limits.getQueueableJobs(),
                'limit' => Limits.getLimitQueueableJobs()
            },
            'emailInvocations' => new Map<String,Integer>{
                'used' => Limits.getEmailInvocations(),
                'limit' => Limits.getLimitEmailInvocations()
            }
        };

        String snapshot = Json.serializePretty(limits);
        this.log.Limit_Snapshots__c = snapshot;
        
        return this;
    }
    
    public CustomLogger withLogLevel(String value)
    {
        this.log.Log_Level__c= value;
        return this;
    }
    
    public CustomLogger withSource(String value)
    {
        this.log.Source__c= value;
        return this;
    }
    
    public CustomLogger withProject(String value)
    {
        this.log.Initiative__c= value;
        return this;
    }
    
    public CustomLogger withLineNumber(Integer value)
    {
        this.log.Line_Number__c= value;
        return this;
    }
    
    public CustomLogger withMethodName(String value)
    {
        this.log.Method_Name__c= value;
        return this;
    }
    
    public CustomLogger withPriority(String value)
    {
        this.log.Priority__c= value;
        return this;
    }
    
    public CustomLogger withTransactionId(String value)
    {
        this.log.Transaction_ID__c= value;
        return this;
    }
    
    public CustomLogger withEnvironment(String value)
    {
        this.log.Environment__c= value;
        return this;
    }
    
    
    public CustomLogger withProcessType(String value)
    {
        this.log.Process_Type__c= value;
        return this;
    }
     
    
    public CustomLogger withRequestType(String value)
    {
        this.log.Request_Type__c= value;
        return this;
    }
    
    public CustomLogger withLogMessage(String value)
    {
        this.log.Log_Message__c= value;
        return this;
    }
    
    public CustomLogger withStackTrace(String value)
    {
        this.log.Stack_Trace__c= value;
        return this;
    }
    
    public CustomLogger withAdditionalDetails(String value)
    {
        this.log.Additional_Details__c= value;
        return this;
    }

     public CustomLogger withRecordId(String value)
    {
        this.log.Record_Id__c= value;
        return this;
    }

     public CustomLogger withRecordName(String value)
    {
        this.log.Record_Name__c= value;
        return this;
    }

     public CustomLogger withRecordType(String value)
    {
        this.log.Record_Type__c= value;
        return this;
    }
    
    /*
    public CustomLogger withRequestId(String value)
    {
        this.log.Request_ID__c= value;
        return this;
    }
     */
    
    public System_Log__c build()
    {
        insert as system this.log;
        
        return this.log;
    }

    public void buildAsync(System_Log__c logRecord)
    {
       if((Limits.getLimitQueueableJobs() - Limits.getQueueableJobs()) >= 1)
        {
            System.enqueueJob(new LoggerQueueable(logRecord));
        }
        else
        {
            Database.insert(logRecord, false, AccessLevel.SYSTEM_MODE);
        }
    }
    
    public void buildAsync(List<System_Log__c> logRecords)
    {
        // check the existing queueable jobs in the queue and if there are more than 10 jobs, then insert the log records directly instead of enqueuing a new job

        if((Limits.getLimitQueueableJobs() - Limits.getQueueableJobs()) >= 1)
        {
            System.enqueueJob(new LoggerQueueable(logRecords));
        }
        else
        {
            Database.insert(logRecords, false, AccessLevel.SYSTEM_MODE);
        }

    }
    
    public System_Log__c buildWithoutInsert()
    {
        return this.log;
    }
}