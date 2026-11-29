public with sharing class ContactTriggerHandler extends TriggerHandler {
    override protected void beforeInsert(List<SObject> newRecords) {
        ContactService.setDefaultLeadSourceAndSanitize(newRecords);
        ContactService.tagVipProfiles(newRecords);
        ContactService.tagVipProfilesFromReporterContact(newRecords);
    }

    override protected void beforeUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
        ContactService.setDefaultLeadSourceAndSanitize(updatedRecordsMap.values());
        ContactService.tagVipProfiles(updatedRecordsMap.values());
        ContactService.tagVipProfilesFromReporterContact(updatedRecordsMap.values());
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
