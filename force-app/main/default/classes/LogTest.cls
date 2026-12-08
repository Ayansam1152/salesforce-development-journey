@isTest
private class LogTest {
    @isTest
    static void buffersAndPublishesMessagesAndExceptions() {
        Log logger = Log.get();
        logger.add('Default severity message');
        logger.add('Warning message', LogSeverity.WARN);

        Exception caughtException;
        try {
            Integer.valueOf('not a number');
        } catch (Exception e) {
            caughtException = e;
        }
        logger.add(caughtException, LogSeverity.DEBUG);

        Test.startTest();
        logger.publish();
        logger.publish('Published message');
        logger.publish(caughtException);
        Test.stopTest();
    }
}
