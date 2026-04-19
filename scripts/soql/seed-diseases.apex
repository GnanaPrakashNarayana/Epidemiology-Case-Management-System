List<Disease__c> diseases = new List<Disease__c>{
    new Disease__c(Name = 'Measles',      Incubation_Days__c = 14, Reportable__c = true),
    new Disease__c(Name = 'Tuberculosis', Incubation_Days__c = 60, Reportable__c = true),
    new Disease__c(Name = 'COVID-19',     Incubation_Days__c = 5,  Reportable__c = true),
    new Disease__c(Name = 'Influenza A',  Incubation_Days__c = 3,  Reportable__c = true),
    new Disease__c(Name = 'Pertussis',    Incubation_Days__c = 10, Reportable__c = true)
};

insert diseases;

System.debug('Inserted ' + diseases.size() + ' Disease__c records');
for (Disease__c d : diseases) {
    System.debug(d.Name + ' (' + d.Id + ') - ' + d.Incubation_Days__c + ' days');
}
