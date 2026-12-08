@isTest
private class EventSpeakerTriggerTest {
    @isTest
    static void preventsDuplicateSpeakerAssignmentsAtSameTime() {
        Event_Organizer__c organizer = new Event_Organizer__c(
            Email__c = 'organizer@example.com',
            Phone__c = '4155550100'
        );
        insert organizer;

        Speaker__c speaker = new Speaker__c(
            Email__c = 'speaker@example.com',
            Phone__c = '4155550101'
        );
        insert speaker;

        DateTime firstStart = System.now().addDays(10);
        Event__c firstEvent = createEvent(organizer.Id, firstStart);
        Event__c laterEvent = createEvent(organizer.Id, firstStart.addHours(1));
        Event__c duplicateTimeEvent = createEvent(organizer.Id, firstStart);

        EventSpeakers__c firstAssignment = new EventSpeakers__c(
            Event__c = firstEvent.Id,
            Speaker__c = speaker.Id
        );
        insert firstAssignment;

        Test.startTest();
        update new EventSpeakers__c(Id = firstAssignment.Id);

        EventSpeakers__c laterAssignment = new EventSpeakers__c(
            Event__c = laterEvent.Id,
            Speaker__c = speaker.Id
        );
        insert laterAssignment;

        EventSpeakers__c duplicateAssignment = new EventSpeakers__c(
            Event__c = duplicateTimeEvent.Id,
            Speaker__c = speaker.Id
        );
        Database.SaveResult duplicateResult = Database.insert(duplicateAssignment, false);
        Test.stopTest();

        System.assertEquals(
            false,
            duplicateResult.isSuccess(),
            'A speaker cannot be assigned to two events at the same time.'
        );
        System.assert(
            duplicateResult.getErrors()[0].getMessage().contains(
                'Speaker is already assigned to another event at the same time.'
            )
        );
    }

    private static Event__c createEvent(Id organizerId, DateTime startDateTime) {
        Event__c eventRecord = new Event__c(
            Event_Organizer__c = organizerId,
            Event_Type__c = 'Virtual',
            Live__c = true,
            Max_Seats__c = 5,
            Name__c = 'Speaker overlap test event',
            Start_DateTime__c = startDateTime
        );
        insert eventRecord;
        return eventRecord;
    }
}
