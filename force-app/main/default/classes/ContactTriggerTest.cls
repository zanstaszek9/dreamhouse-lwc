@IsTest
private class ContactTriggerTest {
    @IsTest
    static void testBeforeInsertLeadSourceAndSanitization() {
        Contact con = new Contact(
            FirstName = '  John  ',
            LastName = '  Doe  ',
            Phone = ' 123   456   7890 '
        );

        Test.startTest();
        insert con;
        Test.stopTest();

        Contact insertedCon = [
            SELECT FirstName, LastName, Phone, LeadSource, Description
            FROM Contact
            WHERE Id = :con.Id
        ];

        Assert.areEqual('John', insertedCon.FirstName);
        Assert.areEqual('Doe', insertedCon.LastName);
        Assert.areEqual('123 456 7890', insertedCon.Phone);
        Assert.areEqual('Dreamhouse App', insertedCon.LeadSource);
    }

    @IsTest
    static void testVipProfileTagging() {
        Contact con = new Contact(
            FirstName = 'Alice',
            LastName = 'Smith',
            Phone = '555-0199',
            Email = 'alice@example.com',
            MailingCity = 'Boston',
            Description = 'Existing note'
        );

        Test.startTest();
        insert con;
        Test.stopTest();

        Contact insertedCon = [
            SELECT Description
            FROM Contact
            WHERE Id = :con.Id
        ];

        Assert.isTrue(
            insertedCon.Description.contains('[VIP Client - Complete Profile]'),
            'Expected VIP tag in description'
        );
    }

    @IsTest
    static void testVipProfileTaggingFromManager() {
        Contact manager = new Contact(
          FirstName = 'Alice',
          LastName = 'Smith',
          Phone = '555-0199',
          Email = 'alice@example.com',
          MailingCity = 'Boston',
          Description = 'Existing note'
        );
        insert manager;

        Contact reportee = new Contact(
          FirstName = 'Bob',
          LastName = 'Crusher',
          ReportsToId = manager.Id
        );


        Test.startTest();
        insert reportee;
        Test.stopTest();

        Contact insertedCon = [
          SELECT Description
          FROM Contact
          WHERE Id = :reportee.Id
        ];

        Assert.isTrue(
          insertedCon.Description.contains('[VIP Client - Complete Profile]'),
          'Expected VIP tag in description'
        );
    }

    @IsTest
    static void testAfterUpdateCreatesVerificationTask() {
        Contact con = new Contact(
            FirstName = 'Bob',
            LastName = 'Taylor',
            Phone = '555-1111',
            Email = 'bob@example.com'
        );
        insert con;

        Test.startTest();
        con.Phone = '555-2222';
        update con;
        Test.stopTest();

        List<Task> tasks = [
            SELECT Id, Subject, WhoId
            FROM Task
            WHERE WhoId = :con.Id AND Subject LIKE 'Verify Updated Contact Details%'
        ];
        Assert.areEqual(1, tasks.size(), 'Should create one verification task');
        Assert.isTrue(
            tasks[0].Subject.contains('Verify Updated Contact Details: Taylor')
        );
    }

}
