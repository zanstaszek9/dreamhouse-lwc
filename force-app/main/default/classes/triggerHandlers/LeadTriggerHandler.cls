public with sharing class LeadTriggerHandler extends TriggerHandler {

    override protected void beforeInsert(List<SObject> newRecords) {
        LeadService.setDefaultLeadSourceAndSanitize(newRecords);
        LeadService.tagVipProfiles(newRecords);
    }

    override protected void beforeUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
        LeadService.setDefaultLeadSourceAndSanitize(updatedRecordsMap.values());
        LeadService.tagVipProfiles(updatedRecordsMap.values());
    }
}
