public with sharing class PropertyTriggerHandler extends TriggerHandler {
    override protected void beforeInsert(List<SObject> newRecords) {
        PropertyService.validateProperties((List<Property__c>) newRecords);
        PropertyService.handleDatesAndPricingOnInsert(
            (List<Property__c>) newRecords
        );
    }

    override protected void beforeUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
        PropertyService.validateProperties(
            (List<Property__c>) updatedRecordsMap.values()
        );
        PropertyService.handleStatusTransitions(
            (Map<Id, Property__c>) updatedRecordsMap,
            (Map<Id, Property__c>) oldRecordsMap
        );
        PropertyService.handlePriceReductions(
            (Map<Id, Property__c>) updatedRecordsMap,
            (Map<Id, Property__c>) oldRecordsMap
        );
    }

    override protected void afterUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
        PropertyService.createClosingTasks(
            (Map<Id, Property__c>) updatedRecordsMap,
            (Map<Id, Property__c>) oldRecordsMap
        );
    }
}
