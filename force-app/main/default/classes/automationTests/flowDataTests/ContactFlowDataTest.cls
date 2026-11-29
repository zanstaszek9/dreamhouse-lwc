@IsTest
global class ContactFlowDataTest {
    /*
        To run Flow Test from CLI, run >sf flow run test --class-names Contact_After_Save_Followup --synchronous
    */

    @TestSetup
    public static void testSetup() {
        final String taskSubject = 'Initial Consultation with Client';

        List<Account> accounts = new List<Account>();
        accounts.add(new Account(Name = 'Inactive without Task', Active__c = 'No'));
        accounts.add(new Account(Name = 'Inactive with Task', Active__c = 'No'));
        accounts.add(new Account(Name = 'Active', Active__c = 'Yes'));
        insert as system accounts;

        List<Contact> contacts = new List<Contact>();
        contacts.add(new Contact(FirstName = 'No Task', LastName = 'Inactive Acc without Task', AccountId = accounts[0].Id));
        contacts.add(new Contact(FirstName = 'One Task', LastName = 'Inactive Acc with Task', AccountId = accounts[1].Id));
        contacts.add(new Contact(FirstName = 'No Task', LastName = 'Active Account', AccountId = accounts[2].Id));

        Task task = new Task(WhatId = accounts[1].Id, Subject = taskSubject);

        List<SObject> recordsToInsert = new List<SObject>();
        recordsToInsert.add(task);
        recordsToInsert.addAll(contacts);


        insert as system recordsToInsert;

        // During TestSetup, tested Flow is Active and creates Task, breaking the path we want to test.
        // Deactivating with Custom Settings does not work properly (AutomationControl.current().disableFlows().upsertInDatabase()), it break the tests for some reason:
        // When Custom Setting is set and FlowTest run alone, it passes, but Fails when run with other tests at once.
        // Therefore, deletion of Task must run, to prepare the records.
        delete as system [SELECT Id FROM Task WHERE Subject = :taskSubject AND Id != :task.Id WITH SYSTEM_MODE];
    }

    @IsTest
    static void checkIfSetupCreated() { //Compilation and sanity check to validate on every deployment
        List<Account> accounts = [SELECT Id, Name, Active__c FROM Account WITH SYSTEM_MODE];
        Assert.areEqual(3, accounts.size(), 'Should create Accounts for Tests');
    }
}
