public class CustomLoggerTest {
	
    public static void run()
    {
        new CustomLogger(UserInfo.getUserId())
             .withLogLevel('ERROR')
            .withSource('CustomLoggerTest')
            .withProject(Project_Config__mdt.getInstance('Car_Rental_Management').Project_ID__c)
            .withLineNumber(42)
            .withMethodName('testBuildAndInsert')
            .withPriority('High')
            .withTransactionId(CustomLogger.getTransactionId())
            .withEnvironment(CustomLogger.ENVIRONMENT)
            .withRequestType('Inbound')
            .withLogMessage('Logging Framework Testing - With Unique Request I')
            .withStackTrace('Class.CustomLoggerTest.testBuildAndInsert: line 42, column 1')
            .withAdditionalDetails('Additional Details')
            .withLimitSnapshots('Before All Processed')
            .build();
    }
    
    public static void run1()
    {
        new CustomLogger(UserInfo.getUserId())
             .withLogLevel('ERROR')
            .withSource('CustomLoggerTest')
            .withProject(Project_Config__mdt.getInstance('Car_Rental_Management').Project_ID__c)
            .withLineNumber(42)
            .withMethodName('testBuildAndInsert')
            .withPriority('High')
            .withTransactionId(CustomLogger.getTransactionId())
            .withEnvironment(CustomLogger.ENVIRONMENT)
            .withRequestType('Inbound')
            .withLogMessage('Logging Framework Testing - With Unique Request ID')
            .withStackTrace('Class.CustomLoggerTest.testBuildAndInsert: line 42, column 1')
            .withLimitSnapshots('Before All Processed')
            .withAdditionalDetails('Additional Details')
            .build();
    }
}