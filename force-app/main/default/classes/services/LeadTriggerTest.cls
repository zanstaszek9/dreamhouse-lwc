@IsTest
private class LeadTriggerTest {
    @IsTest
    static void testBeforeInsertLeadSourceAndSanitization() {
        Lead testLead = new Lead(
            FirstName = '  John  ',
            LastName = '  Doe  ',
            Company = '  Dreamhouse Corp  ',
            Phone = ' 123   456   7890 '
        );

        Test.startTest();
        insert testLead;
        Test.stopTest();

        Lead insertedLead = [
            SELECT FirstName, LastName, Company, Phone, LeadSource
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        Assert.areEqual('John', insertedLead.FirstName);
        Assert.areEqual('Doe', insertedLead.LastName);
        Assert.areEqual('Dreamhouse Corp', insertedLead.Company);
        Assert.areEqual('123 456 7890', insertedLead.Phone);
        Assert.areEqual('Dreamhouse App', insertedLead.LeadSource);
    }

    @IsTest
    static void testBeforeInsertVipProfileTagging() {
        Lead testLead = new Lead(
            FirstName = 'Alice',
            LastName = 'Smith',
            Company = 'Dreamhouse Corp',
            Phone = '555-0199',
            Email = 'alice@example.com',
            City = 'Boston',
            Description = 'Existing note'
        );

        Test.startTest();
        insert testLead;
        Test.stopTest();

        Lead insertedLead = [
            SELECT Description
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        Assert.isTrue(
            insertedLead.Description.contains(
                '[VIP Client - Complete Profile]'
            ),
            'Expected VIP tag in description'
        );
    }

    @IsTest
    static void testBeforeUpdateVipProfileTagging() {
        Lead testLead = new Lead(
            FirstName = 'Bob',
            LastName = 'Taylor',
            Company = 'Dreamhouse Corp',
            Phone = '555-1111'
        );
        insert testLead;

        Test.startTest();
        testLead.Email = 'bob@example.com';
        testLead.City = 'Cambridge';
        update testLead;
        Test.stopTest();

        Lead updatedLead = [
            SELECT Description
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        Assert.isTrue(
            updatedLead.Description.contains(
                '[VIP Client - Complete Profile]'
            ),
            'Expected VIP tag in description after update'
        );
    }

    @IsTest
    static void testLeadConversionPreservesData() {
        Lead testLead = new Lead(
            FirstName = '  Charlie  ',
            LastName = '  Brown  ',
            Company = 'Dreamhouse Corp',
            Phone = ' 555   222   3333 ',
            Email = 'charlie@example.com',
            City = 'Boston'
        );
        insert testLead;

        LeadStatus convertStatus = [
            SELECT Id, MasterLabel
            FROM LeadStatus
            WHERE IsConverted = true
            LIMIT 1
        ];

        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(testLead.Id);
        lc.setConvertedStatus(convertStatus.MasterLabel);

        Test.startTest();
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        Test.stopTest();

        Assert.isTrue(lcr.isSuccess(), 'Lead conversion should succeed');
        Id contactId = lcr.getContactId();

        Contact convertedContact = [
            SELECT FirstName, LastName, Phone, Email, LeadSource, Description
            FROM Contact
            WHERE Id = :contactId
        ];

        Assert.areEqual('Charlie', convertedContact.FirstName);
        Assert.areEqual('Brown', convertedContact.LastName);
        Assert.areEqual('555 222 3333', convertedContact.Phone);
        Assert.areEqual('Dreamhouse App', convertedContact.LeadSource);
        Assert.isTrue(
            convertedContact.Description.contains(
                '[VIP Client - Complete Profile]'
            ),
            'Contact description should inherit VIP tag upon conversion'
        );
    }

}
