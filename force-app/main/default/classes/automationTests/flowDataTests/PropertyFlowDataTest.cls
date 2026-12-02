@IsTest
global class PropertyFlowDataTest {
    /*
        To run Flow Tests from CLI, run >sf flow run test --class-names Property_Before_Save --synchronous
    */

    @TestSetup
    public static void testSetup() {
        List<Property__c> properties = new List<Property__c>{
            new Property__c(
                Name = 'Listed Hot Property',
                Date_Listed__c = Date.today().addDays(-5),
                Rating__c = 'Hot',
                Price__c = 500000
            ),
            new Property__c(
                Name = 'Listed Warm Property',
                Date_Listed__c = Date.today().addDays(-5),
                Rating__c = 'Warm',
                Price__c = 500000
            ),
            new Property__c(
                Name = 'Listed Cold Property',
                Date_Listed__c = Date.today().addDays(-5),
                Rating__c = 'Cold',
                Price__c = 500000
            ),
            new Property__c(
                Name = 'Listed Default Rating Property',
                Date_Listed__c = Date.today().addDays(-5),
                Rating__c = null,
                Price__c = 500000
            ),
            new Property__c(
                Name = 'Unlisted Hot Property',
                Date_Listed__c = Date.today().addDays(5),
                Rating__c = 'Hot',
                Price__c = 500000
            )
        };

        insert as system properties;
    }

    @IsTest
    static void checkIfSetupCreated() {
        List<Property__c> properties = [
            SELECT Id, Name
            FROM Property__c
            WITH SYSTEM_MODE
        ];
        Assert.isTrue(properties.size()>0, 'Should create Properties for Flow Tests');
    }
}
