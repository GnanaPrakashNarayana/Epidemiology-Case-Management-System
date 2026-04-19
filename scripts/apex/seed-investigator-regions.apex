String USERNAME = 'gnanaprakash2603.f5f4f5c71d14@agentforce.com';

Map<String, Map<String, String>> records = new Map<String, Map<String, String>>{
    'Charlotte_High_Severity' => new Map<String, String>{
        'label' => 'Charlotte High Severity',
        'Zip_Prefix__c' => '282',
        'Severity_Threshold__c' => 'High',
        'Investigator_Username__c' => USERNAME
    },
    'Charlotte_Low_Severity' => new Map<String, String>{
        'label' => 'Charlotte Low Severity',
        'Zip_Prefix__c' => '282',
        'Severity_Threshold__c' => 'Low',
        'Investigator_Username__c' => USERNAME
    }
};

Metadata.DeployContainer container = new Metadata.DeployContainer();

for (String devName : records.keySet()) {
    Map<String, String> fields = new Map<String, String>(records.get(devName));
    String label = fields.remove('label');

    Metadata.CustomMetadata record = new Metadata.CustomMetadata();
    record.fullName = 'Investigator_Region.' + devName;
    record.label = label;

    for (String fieldName : fields.keySet()) {
        Metadata.CustomMetadataValue v = new Metadata.CustomMetadataValue();
        v.field = fieldName;
        v.value = fields.get(fieldName);
        record.values.add(v);
    }

    container.addMetadata(record);
}

Id jobId = Metadata.Operations.enqueueDeployment(
    container,
    new MetadataDeployCallback()
);

System.debug('Enqueued Investigator_Region__mdt deploy. Job Id: ' + jobId);
System.debug('Monitor via: Setup -> Deployment Status, or query AsyncApexJob.');
