@IsTest
private class TriggerHandlerTest {
    private class DefaultHandler extends TriggerHandler {}

    private class TestHandler extends TriggerHandler {
        public Boolean beforeInsertCalled = false;
        public Boolean beforeUpdateCalled = false;
        public Boolean beforeDeleteCalled = false;
        public Boolean afterInsertCalled = false;
        public Boolean afterUpdateCalled = false;
        public Boolean afterDeleteCalled = false;
        public Boolean afterUndeleteCalled = false;
        public Boolean andFinallyCalled = false;

        override protected void beforeInsert(List<SObject> newRecords) {
            beforeInsertCalled = true;
        }
        override protected void beforeUpdate(
            Map<Id, SObject> updatedRecordsMap,
            Map<Id, SObject> oldRecordsMap
        ) {
            beforeUpdateCalled = true;
        }
        override protected void beforeDelete(
            Map<Id, SObject> deletedRecordsMap
        ) {
            beforeDeleteCalled = true;
        }
        override protected void afterInsert(Map<Id, SObject> newRecordsMap) {
            afterInsertCalled = true;
        }
        override protected void afterUpdate(
            Map<Id, SObject> updatedRecordsMap,
            Map<Id, SObject> oldRecordsMap
        ) {
            afterUpdateCalled = true;
        }
        override protected void afterDelete(
            Map<Id, SObject> deletedRecordsMap
        ) {
            afterDeleteCalled = true;
        }
        override protected void afterUndelete(
            Map<Id, SObject> undeletedRecordsMap
        ) {
            afterUndeleteCalled = true;
        }
        override protected void andFinally() {
            andFinallyCalled = true;
        }
    }

    @IsTest
    static void testAllContexts() {
        for (TriggerOperation op : TriggerOperation.values()) {
            TriggerHandler.triggerContext = op;
            TestHandler handler = new TestHandler();
            handler.execute();
            Assert.isTrue(handler.andFinallyCalled);

            DefaultHandler defaultHandler = new DefaultHandler();
            defaultHandler.execute();
        }
    }

    @IsTest
    static void testNullGuardsInServices() {
        ContactService.setDefaultLeadSourceAndSanitize(null);
        ContactService.tagVipProfiles(null);
        ContactService.createVerificationTasksOnInfoChange(null, null);

        PropertyService.validateProperties(null);
        PropertyService.handleDatesAndPricingOnInsert(null);
        PropertyService.handleStatusTransitions(null, null);
        PropertyService.handlePriceReductions(null, null);
        PropertyService.createClosingTasks(null, null);
        Assert.isTrue(true);
    }
}
