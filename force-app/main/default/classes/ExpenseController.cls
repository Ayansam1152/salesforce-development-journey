public with sharing class ExpenseController {
    
    @AuraEnabled(cacheable=true)
    public static List<AggregateResult> getExpenseGroupByType(Date startDate, Date endDate)
    {
        return [Select Expense_Type__c, SUM(Expense_Amount__c) totalAmount from Expense__c 
        where Expense_Date__c >= :startDate AND Expense_Date__c <= :endDate
        Group By Expense_Type__c];
    }
}