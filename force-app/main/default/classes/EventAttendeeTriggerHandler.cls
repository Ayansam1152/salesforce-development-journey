public with sharing class EventAttendeeTriggerHandler {
    
    @TestVisible
    private static boolean forceException = false;
    
    public static void sendConfirmationEmail(List<Event_Attendee__c> newRecordList)
    {   
        Set<Id> attendeesIds = new Set<Id>();
        Set<Id> eventIds = new Set<Id>();
        
        for(Event_Attendee__c ea : newRecordList)
        {
            attendeesIds.add(ea.Attendee__c);
            eventIds.add(ea.Event__c);
        }
        
        Map<Id,Attendee__c> attendeeList = new Map<Id,Attendee__c>([Select Id, Name, Email__c From Attendee__c Where Id in :attendeesIds ]);
        Map<Id,Event__c> eventList = new Map<Id,Event__c>([Select Id, Name,Start_DateTime__c,Location__r.Name,Location__r.City__c,Location__r.State__c,Location__r.Country__c,Location__r.Postal_Code__c, Event_Organizer__r.Name from Event__c Where Id in :eventIds]);
        
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for(Event_Attendee__c ea : newRecordList)
        {
            Attendee__c attendee = attendeeList.get(ea.Attendee__c);
            Event__c event = eventList.get(ea.Event__c);
            
            if(attendee != null && event != null)
            {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[] {attendee.Email__c});
                email.setSubject('Pass for the: ' + event.Name);
                
                String locationName = event.Location__r != null ? event.Location__r.Name : 'N/A';
                String locationCity = event.Location__r != null ? event.Location__r.City__c : 'N/A';
                String locationState = event.Location__r != null ? event.Location__r.State__c : 'N/A';
                String locationCountry = event.Location__r != null ? event.Location__r.Country__c : 'N/A';
                String locationPostalCode = event.Location__r != null ? event.Location__r.Postal_Code__c : 'N/A';
                
                String emailBody = 'Dear ' + attendee.Name + ',\n\n' +
                    'You have successfully registered for the event: ' + event.Name + '.\n' +
                    'Event Details:\n' +
                    'Date & Time: ' + event.Start_DateTime__c.format() + '\n' +
                    'Location: ' + locationName + ', ' + locationCity + ', ' + locationState + ', ' + locationCountry + ', ' + locationPostalCode + '\n\n' +
                    'Find the Google Map Location for the Event Here. (https://www.google.com/maps/place/' + locationName + ')\n\n' +
                    'Thank you for your registration.\n\n' +
                    'Best regards,\n' +
                    event.Event_Organizer__r.Name;
                
                email.setPlainTextBody(emailBody);
                emails.add(email);
                
                System.debug('Email prepared for attendee: ' + attendee.Name + ', Event: ' + event.Name);
            }
        }
        
        try {
            System.debug('Event Attendee records: ' + newRecordList.size());
            System.debug('Attendees retrieved: ' + attendeeList.size());
            System.debug('Events retrieved: ' + eventList.size());
            System.debug('Emails prepared: ' + emails.size());
            
             if(Test.isRunningTest() && forceException)
             {
                 throw new IllegalArgumentException('Simulated email failure');            
             }
            
            if(emails.size() > 0)
            {
                Messaging.SendEmailResult[] results = Messaging.sendEmail(emails, false);
                
                for (Messaging.SendEmailResult result : results) {
                    System.debug('SUCCESS: ' + result.isSuccess());
                    
                    if (!result.isSuccess()) {
                        for (Messaging.SendEmailError err : result.getErrors()) {
                            System.debug('ERROR: ' + err.getMessage());
                            System.debug('STATUS: ' + err.getStatusCode());
                        }
                    }
                }
            }
        } catch (Exception e) {
            new CustomLogger(UserInfo.getUserId())
                .withSource('EventAttendeeTriggerHandler')
                .withLogLevel('ERROR')
                .withPriority('High')
                .withTransactionId(CustomLogger.getTransactionId())
                .withEnvironment(CustomLogger.ENVIRONMENT)
                .withLogMessage('Error occurred while sending confirmation emails for event attendees')
                .withStackTrace(e.getMessage())
                .withMethodName('sendConfirmationEmail')
                .withProcessType(CustomLogger.getProcessType())
                .withRecordId(null)
                .withRecordName(null)
                .withRecordType('Event_Attendee__c')
                .build();
        }
    }
}