@description('Cosmos DB Account Name')
param accountName string = 'table-${uniqueString(resourceGroup().id)}'

@description('Location for the Cosmos DB Account')
param location string = resourceGroup().location

// @description('The primary region for the Cosmos DB account.')
// param primaryRegion string

// @description('The secondary region for the Cosmos DB account.')
// param secondaryRegion string

@description('The default consistency level of the Cosmos DB account.')
@allowed([
    'Eventual'
    'ConsistentPrefix'
    'Session'
    'BoundedStaleness'
    'Strong'
])
param defaultConsistencyLevel string = 'Session'


@description('Max stale requests. Required for BoundedStaleness. Valid ranges, Single Region: 10 to 2147483647. Multi Region: 100000 to 2147483647.')
@minValue(10)
@maxValue(2147483647)
param maxStatelessnessPrefix int = 100000


@description('Max lag time (seconds). Required for BoundedStaleness. Valid ranges, Single Region: 5 to 84600. Multi Region: 300 to 86400.')
@minValue(5)
@maxValue(86400)
param maxIntervalInSeconds int = 300

// @description('Enable system managed failover for regions')
// param systemManagerFailOver bool = true

@description('The name for the table')
param tableName string = 'visitor-counter'

var consistencyPolicy = {
  Eventual: {
    defaultConsistencyLevel: 'Eventual'
  }
  ConsistentPrefix: {
    defaultConsistencyLevel: 'ConsistentPrefix'
  }
  Session: {
    defaultConsistencyLevel: 'Session'
  }
  BoundedStaleness: {
    defaultConsistencyLevel: 'BoundedStaleness'
    maxStalenessPrefix: maxStatelessnessPrefix
    maxIntervalInSeconds: maxIntervalInSeconds
  }
  Strong: {
    defaultConsistencyLevel: 'Strong'
  }
}


// Create resources
resource cosmosdbAccount 'Microsoft.DocumentDB/databaseAccounts@2022-05-15' = {
    name: toLower(accountName)
    location: location
    kind: 'GlobalDocumentDB'
    properties: {
        capabilities: [
            {
                name: 'EnableTable'
            }
        ]
        databaseAccountOfferType: 'Standard'
        consistencyPolicy: consistencyPolicy[defaultConsistencyLevel]
        locations: [
            {
                locationName: location
                failoverPriority: 0
                isZoneRedundant: false
            }
        ]
    }
}


resource table 'Microsoft.DocumentDB/databaseAccounts/tables@2022-05-15' = {
    parent: cosmosdbAccount
    name: tableName
    properties: {
        resource: {
            id: tableName
        }
    }
}
