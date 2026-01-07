targetScope = 'resourceGroup'

param vnetName string
param location string

@description('Hub VNet address space.')
param addressSpace string = '10.0.0.0/16'

@description('Azure Bastion subnet prefix. Must be /26 or larger.')
param bastionSubnetPrefix string = '10.0.0.0/26'

@description('Shared subnet prefix.')
param sharedSubnetPrefix string = '10.0.1.0/24'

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
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefix: bastionSubnetPrefix
        }
      }
      {
        name: 'snet-shared'
        properties: {
          addressPrefix: sharedSubnetPrefix
        }
      }
    ]
  }
}

output vnetId string = vnet.id
output vnetNameOut string = vnet.name
