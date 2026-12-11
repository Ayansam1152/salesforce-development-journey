trigger LocationTrigger on Location__c (after insert) {
    // call the handler class to process the trigger logic
    for(Location__c loc : Trigger.new) {
        LocationTriggerHandler.verifyAddress(loc.Id);
    }
}