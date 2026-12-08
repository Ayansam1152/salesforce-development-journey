trigger EventSpeakerTrigger on EventSpeakers__c (before insert, before update) {
    /*
    event and Speaker
        
    fetch existing speaker events
        list down all the events for that speaker
        
    1. get start and end time of current event
        2. check overlapping for existing events
        
     */
    
    Set<Id> currentSpeakerIds = new Set<Id>();
    Set<Id> currentEventIds = new Set<Id>();
    
    for(EventSpeakers__c es : Trigger.new){
        if(es.Speaker__c != null && es.Event__c != null){
            currentSpeakerIds.add(es.Speaker__c);
            currentEventIds.add(es.Event__c);
        }
    }
    
    Map<Id,DateTime> requestEventStartDateTimeMap = new Map<Id,DateTime>();
    
    List<Event__c> relatedEventList = [Select Id, Start_DateTime__c from Event__c where Id in :currentEventIds];
    
    for(Event__c e : relatedEventList){
        requestEventStartDateTimeMap.put(e.Id, e.Start_DateTime__c);
    }
    
    List<EventSpeakers__c> existingEventSpeakerList = [SELECT Id,Speaker__c,Event__r.Start_DateTime__c FROM EventSpeakers__c Where
    Speaker__c in :currentSpeakerIds ];

    for(EventSpeakers__c es : Trigger.new){

        if(es.Speaker__c != null && es.Event__c != null){
            DateTime currentEventStartDateTime = requestEventStartDateTimeMap.get(es.Event__c);
            
            for(EventSpeakers__c existingES : existingEventSpeakerList){
                if(existingES.Id != es.Id && existingES.Speaker__c == es.Speaker__c && existingES.Event__r.Start_DateTime__c == currentEventStartDateTime){
                    es.addError('Speaker is already assigned to another event at the same time.');
                }
            }
        }
    }
    
}