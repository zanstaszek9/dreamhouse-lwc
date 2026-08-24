@IsTest
private class AnonymizeDataBatchTest {
    @IsTest
    static void testAnonymizeContactsBatch() {
        Contact con = new Contact(
            FirstName = 'Bruce',
            LastName = 'Wayne',
            Phone = '555-0100',
            Email = 'bruce@wayne.com',
            MailingCity = 'Gotham'
        );
        insert con;

        AnonymizeDataBatch batch = new AnonymizeDataBatch(Contact.SObjectType);
        batch.monthsAgo = -1;

        Test.startTest();
        Database.executeBatch(batch);
        Test.stopTest();

        Contact updatedCon = [
            SELECT FirstName, LastName, Phone, Email, MailingCity
            FROM Contact
            WHERE Id = :con.Id
        ];

        Assert.areEqual('Adam', updatedCon.FirstName);
        Assert.areEqual('Smasher', updatedCon.LastName);
        Assert.areEqual('000000000', updatedCon.Phone);
        Assert.areEqual('adam.smasher@invalid.com', updatedCon.Email);
        Assert.areEqual('Nightcity', updatedCon.MailingCity);
    }

    @IsTest
    static void testAnonymizeLeadsBatch() {
        Lead testLead = new Lead(
            FirstName = 'Clark',
            LastName = 'Kent',
            Company = 'Daily Planet',
            Phone = '555-0200',
            Email = 'clark@dailyplanet.com',
            City = 'Metropolis'
        );
        insert testLead;

        AnonymizeDataBatch batch = new AnonymizeDataBatch(Lead.SObjectType);
        batch.monthsAgo = -1;

        Test.startTest();
        Database.executeBatch(batch);
        Test.stopTest();

        Lead updatedLead = [
            SELECT FirstName, LastName, Phone, Email, City
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        Assert.areEqual('Adam', updatedLead.FirstName);
        Assert.areEqual('Smasher', updatedLead.LastName);
        Assert.areEqual('000000000', updatedLead.Phone);
        Assert.areEqual('adam.smasher@invalid.com', updatedLead.Email);
        Assert.areEqual('Nightcity', updatedLead.City);
    }

    @IsTest
    static void testContactWithRecentTaskNotAnonymized() {
        Contact con = new Contact(
            FirstName = 'Diana',
            LastName = 'Prince',
            Phone = '555-0300',
            Email = 'diana@themyscira.com',
            MailingCity = 'Gateway City'
        );
        insert con;

        Task recentTask = new Task(
            Subject = 'Recent Interaction',
            WhoId = con.Id,
            ActivityDate = Date.today(),
            Status = 'Completed'
        );
        insert recentTask;

        AnonymizeDataBatch batch = new AnonymizeDataBatch(Contact.SObjectType);
        batch.monthsAgo = 0;

        Test.startTest();
        Database.executeBatch(batch);
        Test.stopTest();

        Contact queriedCon = [
            SELECT FirstName, LastName, Phone, Email, MailingCity
            FROM Contact
            WHERE Id = :con.Id
        ];

        Assert.areEqual('Diana', queriedCon.FirstName, 'Contact with recent tasks should not be anonymized');
        Assert.areEqual('Prince', queriedCon.LastName);
        Assert.areEqual('555-0300', queriedCon.Phone);
    }


    @IsTest
    static void testSchedulableExecution() {
        Test.startTest();
        String cronExp = '0 0 0 15 3 ? 2030';
        String jobId = System.schedule(
            'Test AnonymizeDataBatch Schedulable',
            cronExp,
            new AnonymizeDataBatch(Contact.SObjectType)
        );
        Test.stopTest();

        Assert.isNotNull(jobId, 'Scheduled job ID should not be null');
    }

    @IsTest
    static void testUnsupportedSObjectTypeThrowsException() {
        AnonymizeDataBatch batch = new AnonymizeDataBatch(Account.SObjectType);

        try {
            Test.startTest();
            batch.start(null);
            Test.stopTest();
            Assert.fail('Expected SObjectException for unsupported SObject type');
        } catch (SObjectException ex) {
            Assert.isTrue(
                ex.getMessage().contains('Unsupported SObject'),
                'Exception message should indicate unsupported SObject'
            );
        }
    }

/*
//Commenting due to AER bug
    @IsTest
    static void testMultipleSObjectTypesInList() {
        Contact con = new Contact(
            FirstName = 'Bruce',
            LastName = 'Wayne',
            Phone = '555-0100',
            Email = 'bruce@wayne.com',
            MailingCity = 'Gotham'
        );
        insert con;

        Lead testLead = new Lead(
            FirstName = 'Clark',
            LastName = 'Kent',
            Company = 'Daily Planet',
            Phone = '555-0200',
            Email = 'clark@dailyplanet.com',
            City = 'Metropolis'
        );
        insert testLead;

        AnonymizeDataBatch batch = new AnonymizeDataBatch(new List<SObjectType>{
            Contact.SObjectType,
            Lead.SObjectType
        }.iterator());
        batch.monthsAgo = -1;

        Test.startTest();
        Database.executeBatch(batch);
        Test.stopTest();

        Contact updatedCon = [
            SELECT FirstName, LastName, Phone, Email, MailingCity
            FROM Contact
            WHERE Id = :con.Id
        ];
        Assert.areEqual('Adam', updatedCon.FirstName);
    }
    */

}
