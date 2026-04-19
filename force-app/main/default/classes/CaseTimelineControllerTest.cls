@IsTest
private class CaseTimelineControllerTest {

    @IsTest
    static void getTimeline_returnsCreatedEventForNewCase() {
        Case__c c = new Case__c(Name = 'CT-1', Status__c = 'Intake');
        insert c;

        List<CaseTimelineController.TimelineEvent> events =
            CaseTimelineController.getTimeline(c.Id);

        Boolean hasCreated = false;
        for (CaseTimelineController.TimelineEvent e : events) {
            if (e.type == 'created') hasCreated = true;
        }
        System.assert(hasCreated, 'Expected a created event');
    }

    @IsTest
    static void getTimeline_includesContactsAndFeedItems() {
        Case__c c = new Case__c(Name = 'CT-2', Status__c = 'Contact Tracing');
        insert c;

        insert new Patient_Contact__c(
            Case__c = c.Id,
            Full_Name__c = 'Sample Contact',
            Relationship__c = 'Family'
        );

        c.Status__c = 'Closed';
        update c;

        List<CaseTimelineController.TimelineEvent> events =
            CaseTimelineController.getTimeline(c.Id);

        Map<String, Integer> counts = new Map<String, Integer>{
            'created' => 0, 'status' => 0, 'contact' => 0
        };
        for (CaseTimelineController.TimelineEvent e : events) {
            if (counts.containsKey(e.type)) {
                counts.put(e.type, counts.get(e.type) + 1);
            }
        }
        System.assertEquals(1, counts.get('created'));
        System.assertEquals(1, counts.get('contact'));
        System.assert(counts.get('status') >= 1,
            'Expected a status/feed event from the close transition');
    }

    @IsTest
    static void getTimeline_sortsDescendingByTimestamp() {
        Case__c c = new Case__c(Name = 'CT-3', Status__c = 'Intake');
        insert c;

        insert new Patient_Contact__c(
            Case__c = c.Id,
            Full_Name__c = 'Recent Contact',
            Relationship__c = 'Family'
        );

        List<CaseTimelineController.TimelineEvent> events =
            CaseTimelineController.getTimeline(c.Id);

        for (Integer i = 1; i < events.size(); i++) {
            System.assert(
                events[i - 1].timestamp >= events[i].timestamp,
                'Events should be sorted descending by timestamp'
            );
        }
    }
}
