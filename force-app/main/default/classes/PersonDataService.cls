public with sharing class PersonDataService {
    public static final String DEFAULT_LEAD_SOURCE = 'Dreamhouse App';
    public static final String VIP_TAG = '[VIP Client - Complete Profile]';

    public static void setDefaultLeadSourceAndSanitize(List<SObject> records) {
        if (records == null || records.isEmpty()) {
            return;
        }

        for (SObject record : records) {
            if (record == null) {
                continue;
            }

            // Universal sanitization for common person fields
            sanitizeField(record, 'FirstName');
            sanitizeField(record, 'LastName');

            // Polymorphic / type-specific sanitization and default assignment
            switch on record {
                when Lead leadRecord {
                    sanitizeField(leadRecord, Lead.Company);
                    sanitizePhone(leadRecord, Lead.Phone);
                    setDefaultLeadSource(leadRecord, Lead.LeadSource);
                }
                when Contact contactRecord {
                    sanitizePhone(contactRecord, Contact.Phone);
                    setDefaultLeadSource(contactRecord, Contact.LeadSource);
                }
                when else {
                    sanitizePhone(record, 'Phone');
                    setDefaultLeadSource(record, 'LeadSource');
                }
            }
        }
    }

    public static void tagVipProfiles(List<SObject> records) {
        if (records == null || records.isEmpty()) {
            return;
        }

        for (SObject record : records) {
            if (record == null) {
                continue;
            }

            Boolean hasPhone = false;
            Boolean hasEmail = false;
            Boolean hasCity = false;

            switch on record {
                when Lead leadRecord {
                    hasPhone = String.isNotBlank((String) leadRecord.get(Lead.Phone));
                    hasEmail = String.isNotBlank((String) leadRecord.get(Lead.Email));
                    hasCity = String.isNotBlank((String) leadRecord.get(Lead.City));
                }
                when Contact contactRecord {
                    hasPhone = String.isNotBlank((String) contactRecord.get(Contact.Phone));
                    hasEmail = String.isNotBlank((String) contactRecord.get(Contact.Email));
                    hasCity = String.isNotBlank((String) contactRecord.get(Contact.MailingCity));
                }
                when else {
                    hasPhone = String.isNotBlank((String) getFieldValueSafely(record, 'Phone'));
                    hasEmail = String.isNotBlank((String) getFieldValueSafely(record, 'Email'));
                    hasCity = String.isNotBlank((String) getFieldValueSafely(record, 'City')) ||
                              String.isNotBlank((String) getFieldValueSafely(record, 'MailingCity'));
                }
            }

            if (hasPhone && hasEmail && hasCity) {
                setVipDescription(record);
            }
        }
    }

    public static void setVipDescription(SObject record) {
        if (record == null) {
            return;
        }

        String description = (String) getFieldValueSafely(record, 'Description');
        if (description == null) {
            putFieldValueSafely(record, 'Description', VIP_TAG);
        } else if (!description.contains(VIP_TAG)) {
            putFieldValueSafely(record, 'Description', VIP_TAG + ' ' + description);
        }
    }

    public static void setVipDescription(SObject record, SObject recordToCheckIfVip) {
        if (record == null || recordToCheckIfVip == null) {
            return;
        }

        String description = (String) getFieldValueSafely(recordToCheckIfVip, 'Description');
        if (description.contains(VIP_TAG)) {
            setVipDescription(record);
        }
    }

    private static void sanitizeField(SObject record, SObjectField field) {
        String val = (String) record.get(field);
        if (val != null) {
            record.put(field, val.trim());
        }
    }

    private static void sanitizeField(SObject record, String fieldName) {
        if (hasField(record, fieldName)) {
            String val = (String) record.get(fieldName);
            if (val != null) {
                record.put(fieldName, val.trim());
            }
        }
    }

    private static void sanitizePhone(SObject record, SObjectField field) {
        String phone = (String) record.get(field);
        if (phone != null) {
            record.put(field, phone.replaceAll('\\s+', ' ').trim());
        }
    }

    private static void sanitizePhone(SObject record, String fieldName) {
        if (hasField(record, fieldName)) {
            String phone = (String) record.get(fieldName);
            if (phone != null) {
                record.put(fieldName, phone.replaceAll('\\s+', ' ').trim());
            }
        }
    }

    private static void setDefaultLeadSource(SObject record, SObjectField field) {
        String leadSource = (String) record.get(field);
        if (String.isBlank(leadSource)) {
            record.put(field, DEFAULT_LEAD_SOURCE);
        }
    }

    private static void setDefaultLeadSource(SObject record, String fieldName) {
        if (hasField(record, fieldName)) {
            String leadSource = (String) record.get(fieldName);
            if (String.isBlank(leadSource)) {
                record.put(fieldName, DEFAULT_LEAD_SOURCE);
            }
        }
    }

    private static Boolean hasField(SObject record, String fieldName) {
        return record.getSObjectType().getDescribe().fields.getMap().containsKey(fieldName);
    }

    private static Object getFieldValueSafely(SObject record, String fieldName) {
        if (hasField(record, fieldName)) {
            return record.get(fieldName);
        }
        return null;
    }

    private static void putFieldValueSafely(SObject record, String fieldName, Object value) {
        if (hasField(record, fieldName)) {
            record.put(fieldName, value);
        }
    }
}
