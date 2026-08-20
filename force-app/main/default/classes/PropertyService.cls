public with sharing class PropertyService {
    private static final String STATUS_AVAILABLE = 'Available';
    private static final String STATUS_CLOSED = 'Closed';
    private static final String TAG_PRICE_DROP = 'Price Drop';

    public static void validateProperties(List<Property__c> properties) {
        if (properties == null) {
            return;
        }
        for (Property__c prop : properties) {
            if (prop.Price__c != null && prop.Price__c <= 0) {
                prop.Price__c.addError(
                    'Property price must be greater than zero.'
                );
            }
            if (prop.Status__c == STATUS_CLOSED && prop.Broker__c == null) {
                prop.addError(
                    'Cannot close a property without an assigned Broker.'
                );
            }
        }
    }

    public static void handleDatesAndPricingOnInsert(
        List<Property__c> properties
    ) {
        if (properties == null) {
            return;
        }
        for (Property__c prop : properties) {
            if (
                prop.Status__c == STATUS_AVAILABLE &&
                (prop.Date_Listed__c == null ||
                prop.Date_Listed__c == Date.today().addDays(-10))
            ) {
                prop.Date_Listed__c = Date.today();
            }
            if (prop.Status__c == STATUS_CLOSED) {
                if (prop.Date_Closed__c == null) {
                    prop.Date_Closed__c = Date.today();
                }
                if (prop.Price_Sold__c == null && prop.Price__c != null) {
                    prop.Price_Sold__c = prop.Price__c;
                }
            }
        }
    }

    public static void handleStatusTransitions(
        Map<Id, Property__c> newPropsMap,
        Map<Id, Property__c> oldPropsMap
    ) {
        if (newPropsMap == null || oldPropsMap == null) {
            return;
        }
        for (Id propId : newPropsMap.keySet()) {
            Property__c newProp = newPropsMap.get(propId);
            Property__c oldProp = oldPropsMap.get(propId);

            if (
                newProp.Status__c == STATUS_AVAILABLE &&
                oldProp.Status__c != STATUS_AVAILABLE
            ) {
                newProp.Date_Listed__c = Date.today();
            }

            if (
                newProp.Status__c == STATUS_CLOSED &&
                oldProp.Status__c != STATUS_CLOSED
            ) {
                if (newProp.Date_Closed__c == null) {
                    newProp.Date_Closed__c = Date.today();
                }
                if (newProp.Price_Sold__c == null && newProp.Price__c != null) {
                    newProp.Price_Sold__c = newProp.Price__c;
                }
            }
        }
    }

    public static void handlePriceReductions(
        Map<Id, Property__c> newPropsMap,
        Map<Id, Property__c> oldPropsMap
    ) {
        if (newPropsMap == null || oldPropsMap == null) {
            return;
        }
        for (Id propId : newPropsMap.keySet()) {
            Property__c newProp = newPropsMap.get(propId);
            Property__c oldProp = oldPropsMap.get(propId);

            if (
                newProp.Price__c != null &&
                oldProp.Price__c != null &&
                newProp.Price__c < oldProp.Price__c
            ) {
                Decimal dropPercent =
                    ((oldProp.Price__c - newProp.Price__c) /
                    oldProp.Price__c) * 100;
                String note = '[Price reduced from $${oldPrice} to $${newPrice} on ${date}]'
                    .template(
                        new Map<String, Object>{
                            'oldPrice' => oldProp.Price__c.setScale(0),
                            'newPrice' => newProp.Price__c.setScale(0),
                            'date' => Date.today().format()
                        }
                    );

                newProp.Description__c = String.isBlank(newProp.Description__c)
                    ? note
                    : note + ' ' + newProp.Description__c;

                if (dropPercent >= 10) {
                    if (String.isBlank(newProp.Tags__c)) {
                        newProp.Tags__c = TAG_PRICE_DROP;
                    } else if (!newProp.Tags__c.contains(TAG_PRICE_DROP)) {
                        newProp.Tags__c += ', ' + TAG_PRICE_DROP;
                    }
                }
            }
        }
    }

    public static void createClosingTasks(
        Map<Id, Property__c> newPropsMap,
        Map<Id, Property__c> oldPropsMap
    ) {
        if (newPropsMap == null || oldPropsMap == null) {
            return;
        }
        List<Task> closingTasks = new List<Task>();

        for (Id propId : newPropsMap.keySet()) {
            Property__c newProp = newPropsMap.get(propId);
            Property__c oldProp = oldPropsMap.get(propId);

            if (
                newProp.Status__c == STATUS_CLOSED &&
                oldProp.Status__c != STATUS_CLOSED
            ) {
                closingTasks.add(
                    new Task(
                        Subject = 'Finalize Closing Documents: ' +
                            (String.isNotBlank(newProp.Name)
                                ? newProp.Name
                                : 'Property Sale'),
                        WhatId = newProp.Id,
                        ActivityDate = Date.today().addDays(3),
                        Priority = 'High',
                        Status = 'Not Started',
                        Description = 'Property marked as Closed. Finalize escrow, commission payout, and closing paperwork.'
                    )
                );
            }
        }

        if (!closingTasks.isEmpty()) {
            insert closingTasks;
        }
    }
}
