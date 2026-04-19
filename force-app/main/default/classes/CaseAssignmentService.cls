public with sharing class CaseAssignmentService {

    @TestVisible
    private static List<Investigator_Region__mdt> regionOverride;

    public static Id findInvestigator(String zip, String severity) {
        if (String.isBlank(zip) || String.isBlank(severity)) {
            return null;
        }
        String prefix = zip.length() >= 3 ? zip.substring(0, 3) : zip;

        for (Investigator_Region__mdt r : getRegions()) {
            if (r.Zip_Prefix__c == prefix && r.Severity_Threshold__c == severity) {
                return lookupUserId(r.Investigator_Username__c);
            }
        }
        return null;
    }

    public class AssignmentRequest {
        @InvocableVariable(label='Zip' description='Case zip code')
        public String zip;

        @InvocableVariable(label='Severity' description='Case severity level')
        public String severity;
    }

    @InvocableMethod(
        label='Assign Investigator'
        description='Finds the right investigator for a case based on zip and severity.'
    )
    public static List<Id> assignInvestigators(List<AssignmentRequest> requests) {
        List<Id> results = new List<Id>();
        for (AssignmentRequest req : requests) {
            results.add(findInvestigator(req.zip, req.severity));
        }
        return results;
    }

    private static List<Investigator_Region__mdt> getRegions() {
        if (regionOverride != null) {
            return regionOverride;
        }
        return [
            SELECT Zip_Prefix__c, Severity_Threshold__c, Investigator_Username__c
            FROM Investigator_Region__mdt
        ];
    }

    private static Id lookupUserId(String username) {
        if (String.isBlank(username)) {
            return null;
        }
        List<User> users = [SELECT Id FROM User WHERE Username = :username LIMIT 1];
        return users.isEmpty() ? null : users[0].Id;
    }
}
