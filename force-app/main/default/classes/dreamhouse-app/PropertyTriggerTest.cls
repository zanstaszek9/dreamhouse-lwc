@IsTest
private class PropertyTriggerTest {
    @TestSetup
    static void setupTestData() {
        Broker__c broker = new Broker__c(
            Name = 'Michael Jones',
            Email__c = 'michael@dreamhouse.com',
            Phone__c = '617-555-0100'
        );
        insert broker;
    }

    @IsTest
    static void testInsertAvailableSetsDateListed() {
        Property__c prop = new Property__c(
            Name = '100 Main St',
            Price__c = 450000,
            Status__c = 'Available'
        );

        Test.startTest();
        insert prop;
        Test.stopTest();

        Property__c insertedProp = [
            SELECT Date_Listed__c
            FROM Property__c
            WHERE Id = :prop.Id
        ];
        Assert.areEqual(
            Date.today(),
            insertedProp.Date_Listed__c,
            'Date Listed should be set to today'
        );
    }

    @IsTest
    static void testStatusClosedWithoutBrokerFails() {
        Property__c prop = new Property__c(
            Name = '200 Elm St',
            Price__c = 500000,
            Status__c = 'Pre Market'
        );
        insert prop;

        Test.startTest();
        prop.Status__c = 'Closed';
        try {
            update prop;
            Assert.fail('Expected validation error when closing without broker');
        } catch (DmlException e) {
            Assert.isTrue(
                e.getMessage().contains('Cannot close a property without an assigned Broker'),
                'Expected broker validation message'
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testInvalidPriceValidation() {
        Property__c prop = new Property__c(
            Name = '300 Oak St',
            Price__c = -100,
            Status__c = 'Available'
        );

        Test.startTest();
        try {
            insert prop;
            Assert.fail('Expected validation error for non-positive price');
        } catch (DmlException e) {
            Assert.isTrue(
                e.getMessage().contains('Property price must be greater than zero'),
                'Expected positive price validation message'
            );
        }
        Test.stopTest();
    }

    @IsTest
    static void testPriceReductionAndClosedSettlementTask() {
        Broker__c broker = [SELECT Id FROM Broker__c LIMIT 1];
        Property__c prop = new Property__c(
            Name = '400 Pine St',
            Price__c = 1000000,
            Status__c = 'Available',
            Broker__c = broker.Id
        );
        insert prop;

        Test.startTest();
        // Price drop from 1,000,000 to 800,000 (20% reduction) and close
        prop.Price__c = 800000;
        prop.Status__c = 'Closed';
        update prop;
        Test.stopTest();

        Property__c updatedProp = [
            SELECT Date_Closed__c, Price_Sold__c, Tags__c, Description__c
            FROM Property__c
            WHERE Id = :prop.Id
        ];
        System.debug('DEBUG_DESC: ' + updatedProp.Description__c);
        Assert.areEqual(Date.today(), updatedProp.Date_Closed__c);
        Assert.areEqual(800000, updatedProp.Price_Sold__c);
        Assert.isTrue(
            updatedProp.Tags__c.contains('Price Drop'),
            'Tags should include Price Drop'
        );
        Assert.isTrue(
            updatedProp.Description__c.contains('Price reduced from'),
            'Description should include audit note: ' + updatedProp.Description__c
        );

        List<Task> closingTasks = [
            SELECT Id, Subject, WhatId
            FROM Task
            WHERE WhatId = :prop.Id
        ];
        Assert.areEqual(1, closingTasks.size(), 'Closing task should be created');
        Assert.isTrue(closingTasks[0].Subject.contains('Finalize Closing Documents: 400 Pine St'));
    }

    @IsTest
    static void testBulkProperties() {
        Broker__c broker = [SELECT Id FROM Broker__c LIMIT 1];
        List<Property__c> properties = new List<Property__c>();
        for (Integer i = 0; i < 200; i++) {
            properties.add(
                new Property__c(
                    Name = 'Bulk Prop ' + i,
                    Price__c = 300000 + i,
                    Status__c = 'Available',
                    Broker__c = broker.Id
                )
            );
        }

        Test.startTest();
        insert properties;

        for (Property__c p : properties) {
            p.Status__c = 'Closed';
        }
        update properties;
        Test.stopTest();

        List<Task> tasks = [
            SELECT Id
            FROM Task
            WHERE WhatId IN :properties
        ];
        Assert.areEqual(200, tasks.size(), 'Should create 200 closing tasks in bulk');
    }
}
