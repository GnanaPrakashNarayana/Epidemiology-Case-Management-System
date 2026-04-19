public with sharing class MetadataDeployCallback implements Metadata.DeployCallback {

    public void handleResult(
        Metadata.DeployResult result,
        Metadata.DeployCallbackContext context
    ) {
        if (result.status == Metadata.DeployStatus.Succeeded) {
            System.debug(LoggingLevel.INFO,
                'Metadata deploy SUCCEEDED. Components deployed: '
                + result.numberComponentsDeployed
                + ' / ' + result.numberComponentsTotal);
        } else {
            System.debug(LoggingLevel.ERROR,
                'Metadata deploy ' + result.status
                + '. Errors: ' + result.numberComponentErrors);

            if (result.details != null && result.details.componentFailures != null) {
                for (Metadata.DeployMessage m : result.details.componentFailures) {
                    System.debug(LoggingLevel.ERROR,
                        '  - ' + m.fullName + ': ' + m.problem);
                }
            }
        }
    }
}
