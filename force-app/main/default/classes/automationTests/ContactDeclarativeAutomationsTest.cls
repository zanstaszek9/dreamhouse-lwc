/**
 * @description Having am Apex Unit Test class just for declarative automations is not a widely common good practice,
 * and for Validation Rules it would be considered a poor practice.
 * Intended as a baseline example and safety check for CLI plugins or extensions that rely on or affects declaratives logic.
 * */
@IsTest
private class ContactDeclarativeAutomationsTest {
    @IsTest
    static void testValidationRuleEnabled() {   //Example VR: CantCreateAdamSmasherInArasaka
        Contact con = new Contact(FirstName = 'Adam', LastName = 'Smasher', Department='Arasaka');

        Test.startTest();
        try {
            insert as system con;
            Assert.fail('Validation Rule should prevent Contact creation.');
        }
        catch (final DmlException dmlException) {
            Assert.isTrue(
                dmlException.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION'),
                'Should throw Validation Rule exception.'
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testValidationRuleDisabled() {  //Example VR: CantCreateAdamSmasherInArasaka
        AutomationControl.current().disableValidationRules().upsertInDatabase();
        Contact con = new Contact(FirstName = 'Adam', LastName = 'Smasher', Department='Arasaka');

        Test.startTest();
        insert as system con;
        Test.stopTest();

        Assert.isNotNull(con.Id, 'Record should be created when Validation Rules are disabled.');
    }

    @IsTest
    static void testWorkflowRuleEnabled() { //Example WR: Contact.workflow.Contact_Digital_Inbound_Classification
        Contact con = new Contact(LastName = 'Test Client', Department = null);

        Test.startTest();
        insert as system con;
        Test.stopTest();

        Contact createdContact = [SELECT Department FROM Contact WHERE Id = :con.Id WITH SYSTEM_MODE];
        Assert.areEqual('Digital Inbound Client', createdContact.Department, 'Workflow should set Department to Digital Inbound Client.');
    }

    @IsTest
    static void testWorkflowRuleDisabled() { //Example WR: Contact.workflow.Contact_Digital_Inbound_Classification
        AutomationControl.current().disableWorkflows().upsertInDatabase();
        Contact con = new Contact(LastName = 'Test Client', Department = null);

        Test.startTest();
        insert as system con;
        Test.stopTest();

        Contact createdContact = [SELECT Department FROM Contact WHERE Id = :con.Id WITH SYSTEM_MODE];
        Assert.isTrue(String.isBlank(createdContact.Department), 'Department should not be filled on disabled Workflow Rules.');
    }

}
