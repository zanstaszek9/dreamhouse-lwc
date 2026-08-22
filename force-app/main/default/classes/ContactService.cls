public with sharing class ContactService {
    private static final String DEFAULT_LEAD_SOURCE = 'Dreamhouse App';
    private static final String VIP_TAG = '[VIP Client - Complete Profile]';

    public static void setDefaultLeadSourceAndSanitize(List<Contact> contacts) {
        if (contacts == null) {
            return;
        }
        for (Contact con : contacts) {
            if (String.isBlank(con.LeadSource)) {
                con.LeadSource = DEFAULT_LEAD_SOURCE;
            }
            if (con.FirstName != null) {
                con.FirstName = con.FirstName.trim();
            }
            if (con.LastName != null) {
                con.LastName = con.LastName.trim();
            }
            if (con.Phone != null) {
                con.Phone = con.Phone.replaceAll('\\s+', ' ').trim();
            }
        }
    }

    public static void tagVipProfiles(List<Contact> contacts) {
        if (contacts == null) {
            return;
        }
        for (Contact con : contacts) {
            Boolean hasPhone = String.isNotBlank(con.Phone);
            Boolean hasEmail = String.isNotBlank(con.Email);
            Boolean hasAddress = String.isNotBlank(con.MailingCity);

            if (hasPhone && hasEmail && hasAddress) {
                setVipValues(con);
            }
        }
    }

    private static void setVipValues(Contact con) {
        if (con.Description == null) {
            con.Description = VIP_TAG;
        } else if (!con.Description.contains(VIP_TAG)) {
            con.Description = VIP_TAG + ' ' + con.Description;
        }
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
            if (manager != null && String.isNotBlank(manager.Description) && manager.Description.contains(VIP_TAG)) {
                setVipValues(contact);
            }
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
}
