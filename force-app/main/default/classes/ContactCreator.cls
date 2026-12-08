public with sharing class ContactCreator {
    
    public static Contact createContact() {
        Long uniqueId = DateTime.now().getTime();
        
        Contact newContact = new Contact(
            FirstName = 'Tom',
        LastName = 'Johnson'+uniqueId,
        Email = 'tom.johnson'+uniqueId+'@example.com',
        Phone = '123-456-7890',
        Department = 'Sales',
        Title = 'Sales Representative'
            );
        
        try{
            insert newContact;
        }
        catch(Exception e)
        {
            System_Log__c logger = new CustomLogger(UserInfo.getUserId())
                .withSource('ContactCreator')
                .withLogLevel('ERROR')
                .withPriority('High')
                .withTransactionId(CustomLogger.getTransactionId())
                .withEnvironment(CustomLogger.ENVIRONMENT)
                .withLogMessage('Error occurred while creating contact')
                .withStackTrace(e.getMessage())
                .withMethodName('createContact')
                .withProcessType(CustomLogger.getProcessType())
                .withRecordId(null)
                .withRecordName(null)
                .withRecordType('Contact')
                .withAdditionalDetails(JSON.serializePretty(newContact))
                .buildWithoutInsert();
            
            insert logger;
        }
        
        return newContact;
    }
}