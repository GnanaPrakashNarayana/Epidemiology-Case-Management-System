@IsTest
private class CaseLifecycleServiceTest {

    @IsTest
    static void happyPath_walksFullFlow() {
        Case__c c = new Case__c(Name = 'HP-1', Status__c = 'Intake');
        insert c;

        Test.startTest();
        CaseLifecycleService.transition(c.Id, 'Investigation');
        CaseLifecycleService.transition(c.Id, 'Contact Tracing');
        CaseLifecycleService.transition(c.Id, 'Closed');
        Test.stopTest();

        Case__c updated = [
            SELECT Status__c, Closure_Date__c FROM Case__c WHERE Id = :c.Id
        ];
        System.assertEquals('Closed', updated.Status__c);
        System.assertEquals(Date.today(), updated.Closure_Date__c,
            'Closure_Date__c should be set when moving to Closed');
    }

    @IsTest
    static void illegalTransition_throws() {
        Case__c c = new Case__c(Name = 'IL-1', Status__c = 'Intake');
        insert c;

        Boolean thrown = false;
        try {
            CaseLifecycleService.transition(c.Id, 'Contact Tracing');
        } catch (CaseLifecycleService.LifecycleException e) {
            thrown = true;
            System.assert(
                e.getMessage().contains('Illegal transition'),
                'Expected Illegal transition message, got: ' + e.getMessage()
            );
        }
        System.assert(thrown, 'Expected LifecycleException');
    }

    @IsTest
    static void closedCase_cannotTransition() {
        Case__c c = new Case__c(Name = 'CL-1', Status__c = 'Intake');
        insert c;
        CaseLifecycleService.transition(c.Id, 'Closed');

        Boolean thrown = false;
        try {
            CaseLifecycleService.transition(c.Id, 'Investigation');
        } catch (CaseLifecycleService.LifecycleException e) {
            thrown = true;
        }
        System.assert(thrown, 'Closed case should reject further transitions');
    }

    @IsTest
    static void earlyClose_setsClosureDate() {
        Case__c c = new Case__c(Name = 'EC-1', Status__c = 'Investigation');
        insert c;

        CaseLifecycleService.transition(c.Id, 'Closed');

        Case__c updated = [
            SELECT Status__c, Closure_Date__c FROM Case__c WHERE Id = :c.Id
        ];
        System.assertEquals('Closed', updated.Status__c);
        System.assertEquals(Date.today(), updated.Closure_Date__c);
    }
}
