public with sharing class CaseTimelineController {

    public class TimelineEvent implements Comparable {
        @AuraEnabled public String id;
        @AuraEnabled public String type;
        @AuraEnabled public String title;
        @AuraEnabled public String description;
        @AuraEnabled public DateTime timestamp;
        @AuraEnabled public String iconName;

        public Integer compareTo(Object o) {
            TimelineEvent other = (TimelineEvent) o;
            if (this.timestamp == other.timestamp) return 0;
            return this.timestamp < other.timestamp ? 1 : -1;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<TimelineEvent> getTimeline(Id caseId) {
        List<TimelineEvent> events = new List<TimelineEvent>();

        for (Case__c c : [
            SELECT Name, Open_Date__c FROM Case__c
            WHERE Id = :caseId LIMIT 1
        ]) {
            if (c.Open_Date__c != null) {
                TimelineEvent ev = new TimelineEvent();
                ev.id = 'created-' + caseId;
                ev.type = 'created';
                ev.title = 'Case Opened';
                ev.description = 'Case ' + c.Name + ' was opened';
                ev.timestamp = DateTime.newInstance(
                    c.Open_Date__c.year(), c.Open_Date__c.month(), c.Open_Date__c.day()
                );
                ev.iconName = 'standard:case';
                events.add(ev);
            }
        }

        for (FeedItem fi : [
            SELECT Id, Body, CreatedDate FROM FeedItem
            WHERE ParentId = :caseId ORDER BY CreatedDate DESC
        ]) {
            TimelineEvent ev = new TimelineEvent();
            ev.id = 'feed-' + fi.Id;
            ev.type = 'status';
            ev.title = 'Status Update';
            ev.description = fi.Body;
            ev.timestamp = fi.CreatedDate;
            ev.iconName = 'standard:feed';
            events.add(ev);
        }

        for (Patient_Contact__c pc : [
            SELECT Id, Full_Name__c, CreatedDate FROM Patient_Contact__c
            WHERE Case__c = :caseId ORDER BY CreatedDate DESC
        ]) {
            TimelineEvent ev = new TimelineEvent();
            ev.id = 'contact-' + pc.Id;
            ev.type = 'contact';
            ev.title = 'Contact Added';
            ev.description = pc.Full_Name__c + ' added to contact tracing';
            ev.timestamp = pc.CreatedDate;
            ev.iconName = 'standard:contact';
            events.add(ev);
        }

        events.sort();
        return events;
    }
}
