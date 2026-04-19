// ECMS demo data seed.
// Prereq: scripts/soql/seed-diseases.apex must have been run.

Map<String, Id> diseaseByName = new Map<String, Id>();
for (Disease__c d : [
    SELECT Id, Name FROM Disease__c
    WHERE Name IN ('Measles', 'Tuberculosis', 'COVID-19')
]) {
    diseaseByName.put(d.Name, d.Id);
}

for (String needed : new List<String>{ 'Measles', 'Tuberculosis', 'COVID-19' }) {
    if (!diseaseByName.containsKey(needed)) {
        throw new System.IllegalArgumentException(
            'Missing Disease__c: ' + needed
            + '. Run scripts/soql/seed-diseases.apex first.'
        );
    }
}

Case__c measles = new Case__c(
    Name = 'Measles - Charlotte 28202',
    Disease__c = diseaseByName.get('Measles'),
    Status__c = 'Investigation',
    Severity__c = 'High',
    Zip_Code__c = '28202',
    Open_Date__c = Date.today().addDays(-3),
    Notes__c = 'Suspected contact event at Oak Street Diner. '
             + 'Index case confirmed positive via serology.'
);

Case__c tb = new Case__c(
    Name = 'Tuberculosis - Washington DC 20001',
    Disease__c = diseaseByName.get('Tuberculosis'),
    Status__c = 'Closed',
    Severity__c = 'Medium',
    Zip_Code__c = '20001',
    Open_Date__c = Date.today().addDays(-60),
    Closure_Date__c = Date.today().addDays(-5),
    Notes__c = 'Treated and cleared. Contact tracing complete.'
);

Case__c covid = new Case__c(
    Name = 'COVID-19 - NYC 10001',
    Disease__c = diseaseByName.get('COVID-19'),
    Status__c = 'Intake',
    Severity__c = 'Low',
    Zip_Code__c = '10001',
    Open_Date__c = Date.today(),
    Notes__c = 'Self-reported. Awaiting investigator assignment.'
);

insert new List<Case__c>{ measles, tb, covid };

insert new List<Patient_Contact__c>{
    new Patient_Contact__c(
        Case__c = measles.Id,
        Full_Name__c = 'Sarah Thompson',
        Relationship__c = 'Family',
        Exposure_Date__c = Date.today().addDays(-5),
        Phone__c = '704-555-0101',
        Notified__c = true
    ),
    new Patient_Contact__c(
        Case__c = measles.Id,
        Full_Name__c = 'Marcus Johnson',
        Relationship__c = 'Coworker',
        Exposure_Date__c = Date.today().addDays(-4),
        Phone__c = '704-555-0102',
        Notified__c = true
    ),
    new Patient_Contact__c(
        Case__c = measles.Id,
        Full_Name__c = 'Dr. Elena Reyes',
        Relationship__c = 'Healthcare',
        Exposure_Date__c = Date.today().addDays(-3),
        Phone__c = '704-555-0103',
        Notified__c = false
    ),
    new Patient_Contact__c(
        Case__c = measles.Id,
        Full_Name__c = 'Robert Thompson',
        Relationship__c = 'Family',
        Exposure_Date__c = Date.today().addDays(-5),
        Phone__c = '704-555-0104',
        Notified__c = false
    ),
    new Patient_Contact__c(
        Case__c = measles.Id,
        Full_Name__c = 'Lisa Park',
        Relationship__c = 'Other',
        Exposure_Date__c = Date.today().addDays(-2),
        Phone__c = '704-555-0105',
        Notified__c = false
    )
};

insert new List<Exposure_Site__c>{
    new Exposure_Site__c(
        Case__c = measles.Id,
        Name = 'Oak Street Diner',
        Site_Name__c = 'Oak Street Diner',
        Address__c = '123 Oak Street, Charlotte, NC 28202',
        Exposure_Start__c = DateTime.newInstance(
            Date.today().addDays(-5), Time.newInstance(12, 0, 0, 0)),
        Exposure_End__c = DateTime.newInstance(
            Date.today().addDays(-5), Time.newInstance(13, 30, 0, 0))
    ),
    new Exposure_Site__c(
        Case__c = measles.Id,
        Name = 'Bright Futures Daycare',
        Site_Name__c = 'Bright Futures Daycare',
        Address__c = '456 Elm Avenue, Charlotte, NC 28202',
        Exposure_Start__c = DateTime.newInstance(
            Date.today().addDays(-4), Time.newInstance(8, 0, 0, 0)),
        Exposure_End__c = DateTime.newInstance(
            Date.today().addDays(-4), Time.newInstance(17, 0, 0, 0))
    )
};

System.debug('Demo seed complete:');
System.debug('  Measles (Charlotte, High): ' + measles.Id);
System.debug('  Tuberculosis (Closed):     ' + tb.Id);
System.debug('  COVID-19 (Intake):         ' + covid.Id);
System.debug('  5 Patient Contacts + 2 Exposure Sites linked to Measles');
