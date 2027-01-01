public with sharing class EventSpeakerController {
    
    @AuraEnabled
    public static List<EventSpeakers__c> getSpeakers(String eventId){
        try {
            return [Select Id, Speaker__c, Name, Speaker__r.Name,Speaker__r.Email__c,Speaker__r.Company__c,Speaker__r.Phone__c from EventSpeakers__c Where Event__c =:eventId];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Event__c getLocationDetails(String eventId){
        try {
            Event__c eventRec = [Select Id, Name__c,Location__r.Name, Location__r.City__c, Location__r.Street__c, Location__r.State__c, Location__r.Country__c, Location__r.Land_Mark__c, Location__r.Postal_Code__c from Event__c WHERE Id =:eventId];
            
            return eventRec;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<Event_Attendee__c> getAttendees(String eventId){
        try {
            List<Event_Attendee__c> eventAtt = [Select Id, Name, Attendee__c,Attendee__r.Name,Attendee__r.Email__c,Attendee__r.Company_Name__c,Attendee__r.Location__c,Attendee__r.Location__r.Name from Event_Attendee__c Where Event__c =: eventId];
            
            return eventAtt;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}