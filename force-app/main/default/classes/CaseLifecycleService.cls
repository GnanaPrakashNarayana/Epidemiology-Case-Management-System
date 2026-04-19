public with sharing class CaseLifecycleService {

    public class LifecycleException extends Exception {}

    private static final String INTAKE = 'Intake';
    private static final String INVESTIGATION = 'Investigation';
    private static final String CONTACT_TRACING = 'Contact Tracing';
    private static final String CLOSED = 'Closed';

    private static final Map<String, String> NORMAL_FLOW = new Map<String, String>{
        INTAKE => INVESTIGATION,
        INVESTIGATION => CONTACT_TRACING,
        CONTACT_TRACING => CLOSED
    };

    public static void transition(Id caseId, String newStatus) {
        Case__c c = [
            SELECT Id, Status__c, Closure_Date__c
            FROM Case__c
            WHERE Id = :caseId
            LIMIT 1
        ];

        String current = c.Status__c;

        if (current == CLOSED) {
            throw new LifecycleException(
                'Cannot transition a Closed case (Id=' + caseId + ')'
            );
        }

        Boolean isNormalStep = newStatus == NORMAL_FLOW.get(current);
        Boolean isEarlyClose = newStatus == CLOSED && current != CONTACT_TRACING;

        if (!isNormalStep && !isEarlyClose) {
            throw new LifecycleException(
                'Illegal transition: ' + current + ' -> ' + newStatus
            );
        }

        if (isEarlyClose) {
            System.debug(LoggingLevel.WARN,
                'Early termination: Case ' + caseId + ' closed from ' + current);
        }

        c.Status__c = newStatus;
        if (newStatus == CLOSED) {
            c.Closure_Date__c = Date.today();
        }

        update c;
    }
}
