@IsTest
global class ContactFlowDataTest {
    /*
        To run Flow Test from CLI, run >sf flow run test --class-names Contact_After_Save_Followup --synchronous
    */

    @TestSetup
    public static void testSetup() {
        FlowDataTestsAutomation.disable();
        final String taskSubject = Label.TaskSubjectContactNewClient;

        List<Account> accounts = new List<Account>();
        accounts.add(new Account(Name = 'Inactive without Task', Active__c = 'No'));
        accounts.add(new Account(Name = 'Inactive with Task', Active__c = 'No'));
        accounts.add(new Account(Name = 'Active', Active__c = 'Yes'));
        accounts.add(new Account(Name = 'Active Hot', Active__c = 'Yes', Rating = 'Hot'));
        insert as system accounts;

        List<Contact> contacts = new List<Contact>();
        contacts.add(new Contact(FirstName = 'No Task', LastName = 'Inactive Acc without Task', AccountId = accounts[0].Id));
        contacts.add(new Contact(FirstName = 'One Task', LastName = 'Inactive Acc with Task', AccountId = accounts[1].Id));
        contacts.add(new Contact(FirstName = 'No Task', LastName = 'Active Account', AccountId = accounts[2].Id));
        contacts.add(new Contact(FirstName = 'Missing Address', LastName = 'Active Hot Incomplete Address', AccountId = accounts[3].Id, Birthdate = Date.newInstance(1990, 1, 1)));
        contacts.add(
            new Contact(
                FirstName = 'Complete Address',
                LastName = 'Active Hot Complete Address',
                AccountId = accounts[3].Id,
                Birthdate = Date.newInstance(1990, 1, 1),
                MailingStreet = '123 Main St',
                MailingCity = 'San Francisco',
                MailingState = 'CA',
                MailingPostalCode = '94105'
            )
        );

        Task task = new Task(WhatId = accounts[1].Id, Subject = taskSubject);

        List<SObject> recordsToInsert = new List<SObject>();
        recordsToInsert.add(task);
        recordsToInsert.addAll(contacts);

        insert as system recordsToInsert;

        FlowDataTestsAutomation.enable();
    }

    @IsTest
    static void checkIfSetupCreated() { //Compilation and sanity check to validate on every deployment
        List<Account> accounts = [SELECT Id, Name, Active__c FROM Account WITH SYSTEM_MODE];
        Assert.isTrue(accounts.size() > 0, 'Should create Accounts for Tests');
    }
}
