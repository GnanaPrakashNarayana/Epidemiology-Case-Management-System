public with sharing class CaseTriggerHandler {

    private static final String STATUS_INTAKE = 'Intake';
    private static final String STATUS_CLOSED = 'Closed';

    public static void beforeInsert(List<Case__c> newCases) {
        for (Case__c c : newCases) {
            if (c.Status__c == null) {
                c.Status__c = STATUS_INTAKE;
            }
            if (c.Open_Date__c == null) {
                c.Open_Date__c = Date.today();
            }
        }
    }

    public static void beforeUpdate(List<Case__c> newCases, Map<Id, Case__c> oldMap) {
        for (Case__c c : newCases) {
            Case__c old = oldMap.get(c.Id);
            if (old.Status__c == STATUS_CLOSED && c.Status__c != STATUS_CLOSED) {
                c.Status__c.addError('Closed cases cannot be reopened');
            }
        }
    }

    public static void afterUpdate(Map<Id, Case__c> newMap, Map<Id, Case__c> oldMap) {
        List<FeedItem> posts = new List<FeedItem>();
        for (Case__c c : newMap.values()) {
            Case__c old = oldMap.get(c.Id);
            if (c.Status__c == STATUS_CLOSED && old.Status__c != STATUS_CLOSED) {
                posts.add(new FeedItem(
                    ParentId = c.Id,
                    Body = 'Case closed on ' + String.valueOf(Date.today())
                ));
            }
        }
        if (!posts.isEmpty()) {
            insert posts;
        }
    }
}
