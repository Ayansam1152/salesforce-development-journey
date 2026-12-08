public with sharing class AccountClass {
   
    @AuraEnabled(cacheable = true)
    public static List<Account> getAccounts(String searchText){
        if(String.isBlank(searchText) || String.isEmpty(searchText))
        {
            return [Select Id, Name From Account];
        }
        searchText = '%'+searchText+'%';
        return [Select Id, Name From Account WHERE Name like :searchText];
    }

    @AuraEnabled
    public static List<Contact> getAccountContacts(String accountId){
        return [Select Id, Name From Contact Where accountId =:accountId];
    }
}