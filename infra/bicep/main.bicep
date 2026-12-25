param location string = resourceGroup().location
param prefix string = 'devsecops'
param nodeCount int = 1
param vmSize string = 'Standard_D2s_v5'

@minLength(1)
param authorizedIpRanges array

resource vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
    name: 'vnet-${prefix}'
    location: location
    properties: {
        addressSpace: {
            addressPrefixes: ['10.0.0.0/16']
        }
        subnets: [
            {
                name: 'snet-aks'
                properties: {
                    addressPrefix: '10.0.1.0/24'
                }
            }
            {
                name: 'snet-appgw'
                properties: {
                    addressPrefix: '10.0.2.0/24'
                }
            }
        ]
    }
}

resource acr 'Microsoft.ContainerRegistry/registries@2023-07-01' = {
    name: 'acr${prefix}bicep01'
    location: location
    sku: {
        name: 'Basic'
    }
    properties: {
        adminUserEnabled: false
    }
}

resource aks 'Microsoft.ContainerService/managedClusters@2024-02-01' = {
    name: 'aks-${prefix}-bicep'
    location: location
    identity: {
        type: 'SystemAssigned'
    }
    properties: {
        dnsPrefix: '${prefix}bicep'
        enableRBAC: true
        apiServerAccessProfile: {
            authorizedIPRanges: authorizedIpRanges
        }
        agentPoolProfiles: [
            {
                name: 'default'
                count: nodeCount
                vmSize: vmSize
                mode: 'System'
                vnetSubnetID: vnet.properties.subnets[0].id
            }
        ]
        networkProfile: {
            networkPlugin: 'azure'
            networkPolicy: 'azure'
            serviceCidr: '172.16.0.0/16'
            dnsServiceIP: '172.16.0.10'
        }
    }
}

output aksClusterName string = aks.name
output acrLoginServer string = acr.properties.loginServer
