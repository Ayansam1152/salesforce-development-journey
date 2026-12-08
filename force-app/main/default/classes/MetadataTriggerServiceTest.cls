@isTest
private class MetadataTriggerServiceTest {
    @isTest
    static void returnsEnabledMetadataHandlersForObject() {
        MetadataTriggerService service = new MetadataTriggerService('Account');

        List<Metadata_Driven_Trigger__mdt> handlers = service.getMetadataTriggers();

        System.assertNotEquals(null, handlers);
    }

    @isTest
    static void throwsWhenSObjectTypeIsRequestedOutsideTriggerContext() {
        Boolean exceptionThrown = false;

        try {
            MetadataTriggerService.getSObjectType();
        } catch (MetadataTriggerService.MetadataTriggerServiceException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('both null'));
        }

        System.assert(exceptionThrown, 'Expected a call outside trigger context to fail.');
    }
}
