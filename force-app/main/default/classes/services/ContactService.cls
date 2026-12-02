public with sharing class ContactService {

    public static void setDefaultLeadSourceAndSanitize(List<Contact> contacts) {
        PersonDataService.setDefaultLeadSourceAndSanitize(contacts);
    }

    public static void tagVipProfiles(List<Contact> contacts) {
        PersonDataService.tagVipProfiles(contacts);
    }



    public static void tagVipProfilesFromReporterContact(List<Contact> contacts) {
        Set<Id> managerIds = new Set<Id>();
        List<Contact> reportees = new List<Contact>();
        for (Contact contact : contacts) {
            if (contact.ReportsToId != null) {
                managerIds.add(contact.ReportsToId);
                reportees.add(contact);
            }
        }

        if (managerIds.isEmpty()) {
            return;
        }

        Map<Id, Contact> managers = new Map<Id, Contact>([SELECT Id, Description FROM Contact WHERE Id IN :managerIds]);
        for (Contact contact : reportees) {
            Contact manager = managers.get(contact.ReportsToId);
            PersonDataService.setVipDescription(contact, manager);
        }

    }

    public static void createVerificationTasksOnInfoChange(
        Map<Id, Contact> newContactsMap,
        Map<Id, Contact> oldContactsMap
    ) {
        if (newContactsMap == null || oldContactsMap == null) {
            return;
        }
        List<Task> tasksToCreate = new List<Task>();

        for (Id conId : newContactsMap.keySet()) {
            Contact newCon = newContactsMap.get(conId);
            Contact oldCon = oldContactsMap.get(conId);

            Boolean phoneChanged = newCon.Phone != oldCon.Phone;
            Boolean emailChanged = newCon.Email != oldCon.Email;
            Boolean addressChanged = newCon.MailingCity != oldCon.MailingCity;

            if (phoneChanged || emailChanged || addressChanged) {
                tasksToCreate.add(
                    new Task(
                        Subject = 'Verify Updated Contact Details: ' +
                            newCon.LastName,
                        WhoId = newCon.Id,
                        ActivityDate = Date.today().addDays(1),
                        Priority = 'Normal',
                        Status = 'Not Started',
                        Description = 'Contact phone/email was modified. Please confirm the new information with the client.'
                    )
                );
            }
        }

        if (!tasksToCreate.isEmpty()) {
            insert tasksToCreate;
        }
    }
/*

    public static void assignOpportunity(Opportunity opportunity) {
        if (opportunity.Amount > 50000) {
            opportunity.OwnerId = getCeoId();
        }
        else if (opportunity.Amount > 10000) {
            opportunity.OwnerId = getManagerId();
        }
        else {
            opportunity.OwnerId = UserInfo.getUserId();
        }
    }

    @IsTest
    static void shouldAssignToCEO() {
        Opportunity opportunityToAssign = new Opportunity(Amount = 60000);

        Test.startTest();
            assignOpportunity(opportunityToAssign);
        Test.stopTest();

        Assert.areEqual(getCeoId(), opportunityToAssign.OwnerId);
    }
*/


}
