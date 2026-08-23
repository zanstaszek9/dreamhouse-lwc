@IsTest
private class PersonDataServiceTest {
    @IsTest
    static void testSanitizeAndDefaultLeadSourceForContact() {
        Contact con = new Contact(
            FirstName = '  Jane  ',
            LastName = '  Doe  ',
            Phone = ' 123   456   7890 '
        );

        Test.startTest();
        PersonDataService.setDefaultLeadSourceAndSanitize(new List<Contact>{ con });
        Test.stopTest();

        Assert.areEqual('Jane', con.FirstName);
        Assert.areEqual('Doe', con.LastName);
        Assert.areEqual('123 456 7890', con.Phone);
        Assert.areEqual(PersonDataService.DEFAULT_LEAD_SOURCE, con.LeadSource);
    }

    @IsTest
    static void testSanitizeAndDefaultLeadSourceForLead() {
        Lead leadRecord = new Lead(
            FirstName = '  John  ',
            LastName = '  Smith  ',
            Company = '  Dreamhouse LLC  ',
            Phone = ' 987   654   3210 '
        );

        Test.startTest();
        PersonDataService.setDefaultLeadSourceAndSanitize(new List<Lead>{ leadRecord });
        Test.stopTest();

        Assert.areEqual('John', leadRecord.FirstName);
        Assert.areEqual('Smith', leadRecord.LastName);
        Assert.areEqual('Dreamhouse LLC', leadRecord.Company);
        Assert.areEqual('987 654 3210', leadRecord.Phone);
        Assert.areEqual(PersonDataService.DEFAULT_LEAD_SOURCE, leadRecord.LeadSource);
    }

    @IsTest
    static void testTagVipProfilesForContact() {
        Contact con = new Contact(
            Phone = '555-0100',
            Email = 'test@example.com',
            MailingCity = 'Boston',
            Description = 'Existing note'
        );

        Test.startTest();
        PersonDataService.tagVipProfiles(new List<Contact>{ con });
        Test.stopTest();

        Assert.isTrue(
            con.Description.contains(PersonDataService.VIP_TAG),
            'Description should include VIP tag'
        );
        Assert.isTrue(
            con.Description.contains('Existing note'),
            'Description should preserve existing note'
        );
    }

    @IsTest
    static void testTagVipProfilesForLead() {
        Lead leadRecord = new Lead(
            Phone = '555-0200',
            Email = 'lead@example.com',
            City = 'New York'
        );

        Test.startTest();
        PersonDataService.tagVipProfiles(new List<Lead>{ leadRecord });
        Test.stopTest();

        Assert.areEqual(
            PersonDataService.VIP_TAG,
            leadRecord.Description,
            'Description should equal VIP tag when previously null'
        );
    }

    @IsTest
    static void testTagVipProfilesDoesNotDuplicateTag() {
        Contact con = new Contact(
            Phone = '555-0100',
            Email = 'test@example.com',
            MailingCity = 'Boston',
            Description = PersonDataService.VIP_TAG + ' Note'
        );

        Test.startTest();
        PersonDataService.tagVipProfiles(new List<Contact>{ con });
        Test.stopTest();

        Assert.areEqual(
            PersonDataService.VIP_TAG + ' Note',
            con.Description,
            'Tag should not be duplicated if already present'
        );
    }

    @IsTest
    static void testDefensiveNullAndEmptyHandling() {
        Test.startTest();
        PersonDataService.setDefaultLeadSourceAndSanitize(null);
        PersonDataService.setDefaultLeadSourceAndSanitize(new List<SObject>());
        PersonDataService.setDefaultLeadSourceAndSanitize(new List<SObject>{ null });
        PersonDataService.tagVipProfiles(null);
        PersonDataService.tagVipProfiles(new List<SObject>());
        PersonDataService.tagVipProfiles(new List<SObject>{ null });
        PersonDataService.setVipDescription(null);
        Test.stopTest();

        Assert.isTrue(true, 'Defensive checks should handle null values safely');
    }
}
