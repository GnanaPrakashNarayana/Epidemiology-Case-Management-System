public with sharing class ContactTracingController {

    @AuraEnabled(cacheable=true)
    public static List<Patient_Contact__c> getContacts(Id caseId) {
        return [
            SELECT Id, Full_Name__c, Relationship__c, Exposure_Date__c,
                   Notified__c, Phone__c
            FROM Patient_Contact__c
            WHERE Case__c = :caseId
            ORDER BY Exposure_Date__c DESC NULLS LAST
        ];
    }

    @AuraEnabled(cacheable=false)
    public static Patient_Contact__c addContact(
        Id caseId,
        String fullName,
        String relationship,
        Date exposureDate,
        String phone
    ) {
        Patient_Contact__c contact = new Patient_Contact__c(
            Case__c = caseId,
            Full_Name__c = fullName,
            Relationship__c = relationship,
            Exposure_Date__c = exposureDate,
            Phone__c = phone,
            Notified__c = false
        );
        insert contact;
        return contact;
    }

    @AuraEnabled(cacheable=false)
    public static Patient_Contact__c markNotified(Id contactId) {
        Patient_Contact__c contact = [
            SELECT Id, Notified__c
            FROM Patient_Contact__c
            WHERE Id = :contactId
            LIMIT 1
        ];
        contact.Notified__c = true;
        update contact;
        return contact;
    }
}
