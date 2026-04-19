@IsTest
private class CaseTriggerHandlerTest {

    @IsTest
    static void beforeInsert_setsDefaultsWhenNull() {
        Case__c c = new Case__c(Name = 'BI-1', Status__c = null, Open_Date__c = null);

        CaseTriggerHandler.beforeInsert(new List<Case__c>{ c });

        System.assertEquals('Intake', c.Status__c);
        System.assertEquals(Date.today(), c.Open_Date__c);
    }

    @IsTest
    static void beforeInsert_preservesExplicitValues() {
        Case__c c = new Case__c(
            Name = 'BI-2',
            Status__c = 'Investigation',
            Open_Date__c = Date.today().addDays(-5)
        );

        CaseTriggerHandler.beforeInsert(new List<Case__c>{ c });

        System.assertEquals('Investigation', c.Status__c);
        System.assertEquals(Date.today().addDays(-5), c.Open_Date__c);
    }

    @IsTest
    static void beforeUpdate_blocksReopeningClosedCase() {
        Case__c c = new Case__c(Name = 'BU-1', Status__c = 'Contact Tracing');
        insert c;

        c.Status__c = 'Closed';
        update c;

        c.Status__c = 'Investigation';
        DmlException caught = null;
        try {
            update c;
        } catch (DmlException e) {
            caught = e;
        }

        System.assertNotEquals(null, caught, 'Reopening a Closed case should fail');
        System.assert(
            caught.getMessage().contains('Closed cases cannot be reopened'),
            'Expected reopening error, got: ' + caught.getMessage()
        );
    }

    @IsTest
    static void afterUpdate_postsChatterOnClose() {
        Case__c c = new Case__c(Name = 'AU-1', Status__c = 'Contact Tracing');
        insert c;

        Test.startTest();
        c.Status__c = 'Closed';
        update c;
        Test.stopTest();

        List<FeedItem> posts = [
            SELECT Id, Body FROM FeedItem WHERE ParentId = :c.Id
        ];
        System.assertEquals(1, posts.size(), 'Expected one FeedItem on close');
        System.assert(
            posts[0].Body.contains('Case closed on'),
            'Body should announce the close date, got: ' + posts[0].Body
        );
    }
}
