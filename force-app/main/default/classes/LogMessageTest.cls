@isTest
private class LogMessageTest {
    @isTest
    static void createsInfoEventFromMessage() {
        LogMessage message = new LogMessage('A test log message');
        Log__e eventRecord = message.toEvent();

        System.assertEquals('A test log message', eventRecord.Log_Message__c);
        System.assertEquals(LogSeverity.INFO.name(), eventRecord.Severity__c);
        System.assertNotEquals(null, eventRecord.Request_Id__c);
        System.assertNotEquals(null, eventRecord.Quiddity__c);
    }

    @isTest
    static void formatsExceptionAndUsesErrorSeverity() {
        Exception caughtException;
        try {
            Integer.valueOf('not a number');
        } catch (Exception e) {
            caughtException = e;
        }

        LogMessage message = new LogMessage(caughtException);
        Log__e eventRecord = message.toEvent();

        System.assert(message.message.contains(caughtException.getMessage()));
        System.assert(message.message.contains(caughtException.getTypeName()));
        System.assertEquals(LogSeverity.ERROR.name(), eventRecord.Severity__c);
    }

    @isTest
    static void usesAssignedSeverityWhenCreatingEvent() {
        LogMessage message = new LogMessage('Warning message');
        message.severity = LogSeverity.WARN;

        System.assertEquals(LogSeverity.WARN.name(), message.toEvent().Severity__c);
    }
}
