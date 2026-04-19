@IsTest
private class CaseAssignmentServiceTest {

    @IsTest
    static void findInvestigator_matchesOnPrefixAndSeverity() {
        User investigator = createTestUser();

        CaseAssignmentService.regionOverride = new List<Investigator_Region__mdt>{
            mockRegion('946', 'Low', investigator.Username),
            mockRegion('946', 'High', investigator.Username),
            mockRegion('947', 'High', 'other_user@example.invalid')
        };

        Id result = CaseAssignmentService.findInvestigator('94612', 'High');

        System.assertEquals(investigator.Id, result);
    }

    @IsTest
    static void findInvestigator_returnsNullWhenNoRegionMatches() {
        CaseAssignmentService.regionOverride = new List<Investigator_Region__mdt>{
            mockRegion('100', 'Critical', 'someone@example.invalid')
        };

        Id result = CaseAssignmentService.findInvestigator('94612', 'High');

        System.assertEquals(null, result);
    }

    @IsTest
    static void findInvestigator_returnsNullWhenUsernameUnresolvable() {
        CaseAssignmentService.regionOverride = new List<Investigator_Region__mdt>{
            mockRegion('946', 'High', 'ghost_user_does_not_exist@example.invalid')
        };

        Id result = CaseAssignmentService.findInvestigator('94612', 'High');

        System.assertEquals(null, result);
    }

    @IsTest
    static void findInvestigator_returnsNullOnBlankInputs() {
        System.assertEquals(null, CaseAssignmentService.findInvestigator(null, 'High'));
        System.assertEquals(null, CaseAssignmentService.findInvestigator('', 'High'));
        System.assertEquals(null, CaseAssignmentService.findInvestigator('94612', null));
        System.assertEquals(null, CaseAssignmentService.findInvestigator('94612', ''));
    }

    @IsTest
    static void findInvestigator_handlesShortZip() {
        User investigator = createTestUser();

        CaseAssignmentService.regionOverride = new List<Investigator_Region__mdt>{
            mockRegion('94', 'High', investigator.Username)
        };

        Id result = CaseAssignmentService.findInvestigator('94', 'High');

        System.assertEquals(investigator.Id, result,
            'Zip shorter than 3 chars should still match the equivalent prefix');
    }

    @IsTest
    static void assignInvestigators_singleRequest_returnsMatchingId() {
        User investigator = createTestUser();

        CaseAssignmentService.regionOverride = new List<Investigator_Region__mdt>{
            mockRegion('282', 'High', investigator.Username)
        };

        CaseAssignmentService.AssignmentRequest req = new CaseAssignmentService.AssignmentRequest();
        req.zip = '28202';
        req.severity = 'High';

        List<Id> results = CaseAssignmentService.assignInvestigators(
            new List<CaseAssignmentService.AssignmentRequest>{ req }
        );

        System.assertEquals(1, results.size());
        System.assertEquals(investigator.Id, results[0]);
    }

    @IsTest
    static void assignInvestigators_bulkRequests_alignPositionally() {
        User investigator = createTestUser();

        CaseAssignmentService.regionOverride = new List<Investigator_Region__mdt>{
            mockRegion('282', 'High', investigator.Username),
            mockRegion('282', 'Low', investigator.Username)
        };

        List<CaseAssignmentService.AssignmentRequest> reqs =
            new List<CaseAssignmentService.AssignmentRequest>();

        CaseAssignmentService.AssignmentRequest hit = new CaseAssignmentService.AssignmentRequest();
        hit.zip = '28299'; hit.severity = 'High';
        reqs.add(hit);

        CaseAssignmentService.AssignmentRequest miss = new CaseAssignmentService.AssignmentRequest();
        miss.zip = '99999'; miss.severity = 'Critical';
        reqs.add(miss);

        CaseAssignmentService.AssignmentRequest hit2 = new CaseAssignmentService.AssignmentRequest();
        hit2.zip = '28201'; hit2.severity = 'Low';
        reqs.add(hit2);

        List<Id> results = CaseAssignmentService.assignInvestigators(reqs);

        System.assertEquals(3, results.size(),
            'Result list must be same size as input list');
        System.assertEquals(investigator.Id, results[0]);
        System.assertEquals(null, results[1],
            'Unmatched request should produce null at the same index');
        System.assertEquals(investigator.Id, results[2]);
    }

    private static Investigator_Region__mdt mockRegion(
        String prefix, String severity, String username
    ) {
        return new Investigator_Region__mdt(
            Zip_Prefix__c = prefix,
            Severity_Threshold__c = severity,
            Investigator_Username__c = username
        );
    }

    private static User createTestUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String suffix = String.valueOf(DateTime.now().getTime())
            + String.valueOf(Math.mod(Math.abs(Crypto.getRandomInteger()), 100000));
        User u = new User(
            FirstName = 'Test',
            LastName = 'Investigator',
            Email = 'test@ecms.invalid',
            Username = 'inv' + suffix + '@ecms.invalid.test',
            Alias = 'tinv',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert u;
        return u;
    }
}
