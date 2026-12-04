/**
 * @description Disables Flows via RunAutomations__c Custom Setting during Flow Test @TestSetup.
 * Resets AutomationControl's static cache before disabling because Flow Test runner reuses static state across @TestSetup runs after DB rollbacks.
 */
@IsTest
@TestVisible
private with sharing class FlowDataTestsAutomation {
    @TestVisible
    private static void disable() {
        AutomationControl.resetCache(); // Mandatory, Flow Test runner reuses static state across runs after DB rollbacks. Without it, Exception is being thrown.
        AutomationControl.current().disableFlows().upsertInDatabase();
    }

    @TestVisible
    private static void enable() {
        AutomationControl.current().enableFlows().upsertInDatabase();
    }
}