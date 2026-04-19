@IsTest
private class ContactTracingControllerTest {

    @TestSetup
    static void setup() {
        Disease__c disease = new Disease__c(
            Name = 'Measles',
            Incubation_Days__c = 14,
            Reportable__c = true
        );
        insert disease;

        Case__c c = new Case__c(
            Name = 'Case-001',
            Status__c = 'Contact Tracing',
            Disease__c = disease.Id
        );
        insert c;

        insert new List<Patient_Contact__c>{
            new Patient_Contact__c(
                Case__c = c.Id,
                Full_Name__c = 'Alice Anderson',
                Relationship__c = 'Family',
                Exposure_Date__c = Date.today().addDays(-3),
                Phone__c = '555-0101'
            ),
            new Patient_Contact__c(
                Case__c = c.Id,
                Full_Name__c = 'Bob Baker',
                Relationship__c = 'Coworker',
                Exposure_Date__c = Date.today().addDays(-1),
                Phone__c = '555-0102'
            ),
            new Patient_Contact__c(
                Case__c = c.Id,
                Full_Name__c = 'Carol Chen',
                Relationship__c = 'Healthcare',
                Exposure_Date__c = Date.today().addDays(-7),
                Phone__c = '555-0103'
            )
        };
    }

    @IsTest
    static void getContacts_returnsSortedByExposureDateDesc() {
        Case__c c = [SELECT Id FROM Case__c LIMIT 1];

        List<Patient_Contact__c> result = ContactTracingController.getContacts(c.Id);

        System.assertEquals(3, result.size(), 'Expected 3 seeded contacts');
        System.assertEquals('Bob Baker', result[0].Full_Name__c,
            'Most recent exposure (-1d) should sort first');
        System.assertEquals('Alice Anderson', result[1].Full_Name__c);
        System.assertEquals('Carol Chen', result[2].Full_Name__c,
            'Oldest exposure (-7d) should sort last');
    }

    @IsTest
    static void addContact_createsRecordWithNotifiedFalse() {
        Case__c c = [SELECT Id FROM Case__c LIMIT 1];

        Patient_Contact__c created = ContactTracingController.addContact(
            c.Id,
            'Diana Davis',
            'Other',
            Date.today(),
            '555-0199'
        );

        System.assertNotEquals(null, created.Id);

        Patient_Contact__c reloaded = [
            SELECT Full_Name__c, Relationship__c, Exposure_Date__c,
                   Phone__c, Notified__c, Case__c
            FROM Patient_Contact__c WHERE Id = :created.Id
        ];
        System.assertEquals('Diana Davis', reloaded.Full_Name__c);
        System.assertEquals('Other', reloaded.Relationship__c);
        System.assertEquals(Date.today(), reloaded.Exposure_Date__c);
        System.assertEquals('555-0199', reloaded.Phone__c);
        System.assertEquals(false, reloaded.Notified__c,
            'New contacts should default to Notified=false');
        System.assertEquals(c.Id, reloaded.Case__c);
    }

    @IsTest
    static void markNotified_flipsToTrue() {
        Patient_Contact__c target = [
            SELECT Id, Notified__c FROM Patient_Contact__c
            WHERE Full_Name__c = 'Alice Anderson' LIMIT 1
        ];
        System.assertEquals(false, target.Notified__c,
            'Precondition: seeded contact should not be notified yet');

        Patient_Contact__c returned = ContactTracingController.markNotified(target.Id);

        System.assertEquals(true, returned.Notified__c);

        Patient_Contact__c reloaded = [
            SELECT Notified__c FROM Patient_Contact__c WHERE Id = :target.Id
        ];
        System.assertEquals(true, reloaded.Notified__c,
            'Notified flag should persist after update');
    }
}
