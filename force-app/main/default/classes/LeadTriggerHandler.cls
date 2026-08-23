public with sharing class LeadTriggerHandler extends TriggerHandler {

    override protected void beforeInsert(List<SObject> newRecords) {
        LeadService.setDefaultLeadSourceAndSanitize((List<Lead>) newRecords);
        LeadService.tagVipProfiles((List<Lead>) newRecords);
    }

    override protected void beforeUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
        LeadService.setDefaultLeadSourceAndSanitize((List<Lead>) updatedRecordsMap.values());
        LeadService.tagVipProfiles((List<Lead>) updatedRecordsMap.values());
    }
}
