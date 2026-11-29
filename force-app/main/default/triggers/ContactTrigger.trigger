trigger ContactTrigger on Contact (
    before insert,
    before update,
    after insert,
    after update
) {
    if (AutomationControl.setting.Triggers_All_Disabled__c == true
      || AutomationControl.setting.Triggers_Contact_Disabled__c == true) {
        return;
    }
    new ContactTriggerHandler().execute();
}
