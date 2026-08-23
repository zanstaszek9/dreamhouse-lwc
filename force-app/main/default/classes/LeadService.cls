public with sharing class LeadService {
    private static final String DEFAULT_LEAD_SOURCE = 'Dreamhouse App';
    private static final String VIP_TAG = '[VIP Client - Complete Profile]';

    public static void setDefaultLeadSourceAndSanitize(List<Lead> leads) {
        if (leads == null) {
            return;
        }
        for (Lead lead : leads) {
            if (String.isBlank(lead.LeadSource)) {
                lead.LeadSource = DEFAULT_LEAD_SOURCE;
            }
            if (lead.FirstName != null) {
                lead.FirstName = lead.FirstName.trim();
            }
            if (lead.LastName != null) {
                lead.LastName = lead.LastName.trim();
            }
            if (lead.Company != null) {
                lead.Company = lead.Company.trim();
            }
            if (lead.Phone != null) {
                lead.Phone = lead.Phone.replaceAll('\\s+', ' ').trim();
            }
        }
    }

    public static void tagVipProfiles(List<Lead> leads) {
        if (leads == null) {
            return;
        }
        for (Lead lead : leads) {
            Boolean hasPhone = String.isNotBlank(lead.Phone);
            Boolean hasEmail = String.isNotBlank(lead.Email);
            Boolean hasAddress = String.isNotBlank(lead.City);

            if (hasPhone && hasEmail && hasAddress) {
                setVipValues(lead);
            }
        }
    }

    private static void setVipValues(Lead lead) {
        if (lead.Description == null) {
            lead.Description = VIP_TAG;
        } else if (!lead.Description.contains(VIP_TAG)) {
            lead.Description = VIP_TAG + ' ' + lead.Description;
        }
    }
}

