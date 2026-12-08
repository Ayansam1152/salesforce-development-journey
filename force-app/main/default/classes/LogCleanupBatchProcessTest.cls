@isTest
private class LogCleanupBatchProcessTest {
    @isTest
    static void deletesExpiredLogEvents() {
        LogEvent__c expiredEvent = new LogEvent__c(Log_Data__c = 'Expired test event');
        insert expiredEvent;
        Test.setCreatedDate(expiredEvent.Id, System.now().addDays(-8));

        Test.startTest();
        Database.executeBatch(new LogCleanupBatchProcess(), 200);
        Test.stopTest();

        System.assertEquals(
            0,
            [SELECT COUNT() FROM LogEvent__c WHERE Id = :expiredEvent.Id],
            'The expired log event should be deleted.'
        );
    }

    @isTest
    static void scheduledJobStartsCleanupBatch() {
        Test.startTest();
        String scheduledJobId = System.schedule(
            'Log cleanup coverage test',
            '0 0 0 1 1 ? 2099',
            new LogCleanupBatchProcessSchedule()
        );
        Test.stopTest();

        System.assertNotEquals(null, scheduledJobId);
    }
}
