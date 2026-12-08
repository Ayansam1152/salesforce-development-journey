public with sharing class AccountHelper {

    @AuraEnabled(cacheable=true)
    public static List<Account> getAccountList(Id accountId) {
        return [SELECT Name, Phone FROM Account WHERE Id = :accountId];
    }
}