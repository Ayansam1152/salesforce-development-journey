public with sharing class ContactClass {
    
    @AuraEnabled(cacheable = true)
    public static List<Contact> getContacts(String contactName){
        contactName = '%'+contactName+'%';
        return [Select Id, Name, Email, Phone From Contact Where Name like :contactName];
    }
}