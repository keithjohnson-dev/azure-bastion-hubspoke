targetScope = 'resourceGroup'

param vnetName string
param location string

@description('Spoke VNet address space.')
param addressSpace string = '10.1.0.0/16'

@description('Workload subnet prefix.')
param workloadSubnetPrefix string = '10.1.1.0/24'

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        addressSpace
      ]
    }
    subnets: [
      {
        name: 'snet-workload'
        properties: {
          addressPrefix: workloadSubnetPrefix
        }
      }
    ]
  }
}

output vnetId string = vnet.id
output vnetNameOut string = vnet.name
