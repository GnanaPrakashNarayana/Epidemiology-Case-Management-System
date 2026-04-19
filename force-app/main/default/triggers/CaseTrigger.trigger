trigger CaseTrigger on Case__c (before insert, before update, after update) {
    switch on Trigger.operationType {
        when BEFORE_INSERT {
            CaseTriggerHandler.beforeInsert(Trigger.new);
        }
        when BEFORE_UPDATE {
            CaseTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
        }
        when AFTER_UPDATE {
            CaseTriggerHandler.afterUpdate(Trigger.newMap, Trigger.oldMap);
        }
    }
}
