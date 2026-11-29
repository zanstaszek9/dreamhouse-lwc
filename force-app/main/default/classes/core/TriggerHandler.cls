/**
 * @description Lightweight Trigger Handler from James Simone's blog
 * @author {@link [James Simone](https://www.jamessimone.net/)}
 * @see <a href="https://www.jamessimone.net/blog/joys-of-apex/lightweight-trigger-handler/">Blog Post</a>
 */
public virtual class TriggerHandler {
    @TestVisible
    private static TriggerOperation triggerContext;

    protected TriggerHandler() {
        if (!Trigger.isExecuting && !Test.isRunningTest()) {
            throw new TriggerHandlerException(
                'TriggerHandler used outside of triggers / testing'
            );
        }
    }

    public void execute() {
        TriggerOperation context = triggerContext != null
            ? triggerContext
            : Trigger.operationType;
        switch on context {
            when BEFORE_INSERT {
                this.beforeInsert(Trigger.new);
            }
            when BEFORE_UPDATE {
                this.beforeUpdate(Trigger.newMap, Trigger.oldMap);
            }
            when BEFORE_DELETE {
                this.beforeDelete(Trigger.oldMap);
            }
            when AFTER_INSERT {
                this.afterInsert(Trigger.newMap);
            }
            when AFTER_UPDATE {
                this.afterUpdate(Trigger.newMap, Trigger.oldMap);
            }
            when AFTER_DELETE {
                this.afterDelete(Trigger.oldMap);
            }
            when AFTER_UNDELETE {
                this.afterUndelete(Trigger.newMap);
            }
        }
        this.andFinally();
    }

    protected virtual void beforeInsert(List<SObject> newRecords) {
    }
    protected virtual void beforeUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
    }
    protected virtual void beforeDelete(Map<Id, SObject> deletedRecordsMap) {
    }
    protected virtual void afterInsert(Map<Id, SObject> newRecordsMap) {
    }
    protected virtual void afterUpdate(
        Map<Id, SObject> updatedRecordsMap,
        Map<Id, SObject> oldRecordsMap
    ) {
    }
    protected virtual void afterDelete(Map<Id, SObject> deletedRecordsMap) {
    }
    protected virtual void afterUndelete(Map<Id, SObject> undeletedRecordsMap) {
    }
    // runs after every context - can be used to easily implement something like apex-rollup!
    protected virtual void andFinally() {
    }

    public class TriggerHandlerException extends Exception {
    }
}
