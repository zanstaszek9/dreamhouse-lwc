public with sharing class AutomationControl {

  public static RunAutomations__c setting {
    get {
      if (setting == null) {
        setting = RunAutomations__c.getInstance(UserInfo.getUserId());
        if (setting.Id == null) {
          setting = RunAutomations__c.getOrgDefaults();
        }
      }
      return setting;
    }
    private set;
  }

  private final static AutomationControl current = new AutomationControl();
  private AutomationControl() {}

  public static AutomationControl current() {
    return current;
  }

  public static void resetCache() {
    setting = null;
  }

  // Flows
  public AutomationControl disableFlows() {return setFlag(RunAutomations__c.Flows_Disabled__c, true);}
  public AutomationControl enableFlows() {return setFlag(RunAutomations__c.Flows_Disabled__c, false);}

  // Triggers
  public AutomationControl disableAllTriggers() {return setFlag(RunAutomations__c.Triggers_All_Disabled__c, true);}
  public AutomationControl enableAllTriggers() {return setFlag(RunAutomations__c.Triggers_All_Disabled__c, false);}

  public AutomationControl disableContactTriggers() {return setFlag(RunAutomations__c.Triggers_Contact_Disabled__c, true);}
  public AutomationControl enableContactTriggers() {return setFlag(RunAutomations__c.Triggers_Contact_Disabled__c, false);}

  public AutomationControl disableLeadTriggers() {return setFlag(RunAutomations__c.Triggers_Lead_Disabled__c, true);}
  public AutomationControl enableLeadTriggers() {return setFlag(RunAutomations__c.Triggers_Lead_Disabled__c, false);}

  // Rules
  public AutomationControl disableValidationRules() {return setFlag(RunAutomations__c.Validation_Rules_Disabled__c, true);}
  public AutomationControl enableValidationRules() {return setFlag(RunAutomations__c.Validation_Rules_Disabled__c, false);}

  public AutomationControl disableWorkflows() {return setFlag(RunAutomations__c.Workflow_Rules_Disabled__c, true);}
  public AutomationControl enableWorkflows() {return setFlag(RunAutomations__c.Workflow_Rules_Disabled__c, false);}

  public AutomationControl disableAll() {
    return disableFlows()
      .disableAllTriggers()
      .disableValidationRules()
      .disableWorkflows();
  }

  public AutomationControl enableAll() {
    return enableFlows()
      .enableAllTriggers()
      .enableValidationRules()
      .enableWorkflows();
  }

  public void updateInDatabase() {
    update as system setting;
  }

  public void upsertInDatabase() {
    upsert as system setting;
  }

  private AutomationControl setFlag(final Schema.SObjectField field, final Boolean isDisabled) {
    setting.put(field, isDisabled);
    return this;
  }

  public AutomationControl setMany(final List<Schema.SObjectField> fields, final Boolean isDisabled) {
    for (SObjectField sObjectField : fields) {
      setting.put(sObjectField, isDisabled);
    }
    return this;
  }
}