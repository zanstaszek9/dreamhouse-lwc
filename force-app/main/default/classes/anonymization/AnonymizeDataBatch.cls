public with sharing class AnonymizeDataBatch implements Database.Batchable<SObject>, Schedulable {

  @TestVisible
  private Integer monthsAgo = 24;
  private final Iterator<SObjectType> remainingSObjectTypes;
  private final SObjectType currentSObjectType;

  public static void runBatch() {
    Database.executeBatch(
      new AnonymizeDataBatch(
        new Set<SObjectType>{
          Contact.SObjectType,
          Lead.SObjectType
        }.iterator()
      )
    );
  }

  public AnonymizeDataBatch(final SObjectType sObjectType) {
    this(new Set<SObjectType>{ sObjectType }.iterator());
  }

  public AnonymizeDataBatch(final Iterator<SObjectType> sObjectTypes) {
    this.remainingSObjectTypes =  sObjectTypes;
    this.currentSObjectType = this.remainingSObjectTypes.hasNext() ? this.remainingSObjectTypes.next() : null;
  }

  public Database.QueryLocator start(Database.BatchableContext context) {
    if (this.currentSObjectType == null) {
      return null;
    }

    switch on this.currentSObjectType.newSObject() {
      when Lead leadRecord {
        return Database.getQueryLocator([
          SELECT Id,
            (SELECT Id FROM Tasks WHERE LastModifiedDate >= :Date.today().addMonths(-monthsAgo) LIMIT 1)
          FROM Lead
          WHERE LastModifiedDate <= :Date.today().addMonths(-monthsAgo)
        ]);
      }
      when Contact contactRecord {
        return Database.getQueryLocator([
          SELECT Id,
          (SELECT Id FROM Tasks WHERE LastModifiedDate >= :Date.today().addMonths(-monthsAgo) LIMIT 1)
          FROM Contact
          WHERE LastModifiedDate <= :Date.today().addMonths(-monthsAgo)
        ]);
      }
      when else {
        throw new SObjectException('Unsupported SObject for clearing fields data.');
      }
    }
  }

  public void execute(Database.BatchableContext context, List<SObject> records) {
    clearPersonalDataFields(records);
  }

  public void finish(Database.BatchableContext context) {
    if (this.remainingSObjectTypes.hasNext()) {
      Database.executeBatch(new AnonymizeDataBatch(this.remainingSObjectTypes));
    }
  }

  public void execute(SchedulableContext context) {
    runBatch();
  }

  @TestVisible
  private void clearPersonalDataFields(List<SObject> records) {
    Map<Id, SObject> recordsToUpdate = new Map<Id, SObject>();
    for (SObject record : records) {
      if (!shouldRecordDataBeCleared(record)) {
        continue;
      }

      final SObject recordToUpdate = record.getSObjectType().newSObject(record.Id);
      final Set<SObjectField> fieldsToClear = sobjectToFieldsToClear.get(record.getSObjectType());
      for (SObjectField field : fieldsToClear) {
        recordToUpdate.put(field, fieldToClearingValue.get(field.toString()));
        recordsToUpdate.put(recordToUpdate.Id, recordToUpdate);
      }
    }

    update recordsToUpdate.values();
  }

  private Boolean shouldRecordDataBeCleared(SObject record) {
    return record.getSObjects('Tasks') == null;
  }

  private static Map<SObjectType, Set<SObjectField>> sobjectToFieldsToClear = new Map<SObjectType, Set<SObjectField>>{
    Contact.SObjectType => new Set<SObjectField>{Contact.FirstName, Contact.LastName, Contact.Phone, Contact.Email, Contact.MailingCity, Contact.OtherCity},
    Lead.SObjectType => new Set<SObjectField>{Lead.FirstName, Lead.LastName, Lead.Phone, Lead.Email, Lead.City}
  };

  private static Map<String, String> fieldToClearingValue = new Map<String, String>{
    'FirstName' => 'Adam',
    'LastName' => 'Smasher',
    'Phone' => '000000000',
    'Email' => 'adam.smasher@invalid.com',
    'City' => 'Nightcity',
    'MailingCity' => 'Nightcity'
  };
}