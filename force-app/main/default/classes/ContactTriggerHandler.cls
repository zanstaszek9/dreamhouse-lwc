public with sharing class ContactTriggerHandler extends TriggerHandler {
    override protected void beforeInsert(List<SObject> newRecords) {
        ContactService.setDefaultLeadSourceAndSanitize(
            (List<Contact>) newRecords
        );
        ContactService.tagVipProfiles((List<Contact>) newRecords);
        ContactService.tagVipProfilesFromReporterContact((List<Contact>) newRecords);
    }

    override protected void beforeUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
        ContactService.setDefaultLeadSourceAndSanitize(
            (List<Contact>) updatedRecordsMap.values()
        );
        ContactService.tagVipProfiles(
            (List<Contact>) updatedRecordsMap.values()
        );
        ContactService.tagVipProfilesFromReporterContact(
            (List<Contact>) updatedRecordsMap.values()
        );
    }

    override protected void afterUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
        ContactService.createVerificationTasksOnInfoChange(
            (Map<Id, Contact>) updatedRecordsMap,
            (Map<Id, Contact>) oldRecordsMap
        );
    }
}
