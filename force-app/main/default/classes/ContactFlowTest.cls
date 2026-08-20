@IsTest
private class ContactFlowTest {
    @IsTest
    static void testContactAfterSaveFlowCreatesInitialConsultationTask() {
        Contact con = new Contact(
            FirstName = 'Sarah',
            LastName = 'Connor',
            Phone = '555-4321',
            Email = 'sconnor@example.com'
        );

        Test.startTest();
        insert con;
        Test.stopTest();

        List<Task> flowTasks = [
            SELECT
                Id,
                Subject,
                WhoId,
                ActivityDate,
                Priority,
                Status,
                Description
            FROM Task
            WHERE
                WhoId = :con.Id
                AND Subject = 'Initial Consultation with Client'
        ];

        Assert.areEqual(
            1,
            flowTasks.size(),
            'Flow should create an initial consultation task on contact creation'
        );
        Task consultationTask = flowTasks[0];
        Assert.areEqual(
            Date.today().addDays(2),
            consultationTask.ActivityDate,
            'Due date should be 2 days from today'
        );
        Assert.areEqual('Normal', consultationTask.Priority);
        Assert.areEqual('Not Started', consultationTask.Status);
        Assert.isTrue(
            consultationTask.Description.contains(
                'New client contact registered in DreamHouse'
            )
        );
    }

    @IsTest
    static void testContactWorkflowRuleSetsDepartment() {
        Contact con = new Contact(
            FirstName = 'David',
            LastName = 'Clark',
            Phone = '555-8888',
            Email = 'dclark@example.com'
        );

        Test.startTest();
        insert con;
        Test.stopTest();

        Contact insertedCon = [
            SELECT Id, LeadSource, Department
            FROM Contact
            WHERE Id = :con.Id
        ];

        Assert.areEqual('Dreamhouse App', insertedCon.LeadSource);
        Assert.areEqual(
            'Digital Inbound Client',
            insertedCon.Department,
            'Workflow Rule should set Department to Digital Inbound Client'
        );
    }
}
