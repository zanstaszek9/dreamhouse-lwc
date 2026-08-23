public with sharing class LeadService {

    public static void setDefaultLeadSourceAndSanitize(List<Lead> leads) {
        PersonDataService.setDefaultLeadSourceAndSanitize(leads);
    }

    public static void tagVipProfiles(List<Lead> leads) {
        PersonDataService.tagVipProfiles(leads);
    }
}


