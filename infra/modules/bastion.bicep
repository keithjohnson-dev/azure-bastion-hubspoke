targetScope = 'resourceGroup'

param bastionName string
param location string

@description('Name of the hub VNet that contains AzureBastionSubnet.')
param hubVnetName string

@description('Resource ID of the Standard/Static public IP for Bastion.')
param publicIpId string

resource hubVnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  name: hubVnetName
}

resource bastion 'Microsoft.Network/bastionHosts@2023-11-01' = {
  name: bastionName
  location: location
  sku: {
    name: 'Basic'
  }
  properties: {
    ipConfigurations: [
      {
        name: 'bastion-ipconfig'
        properties: {
          subnet: {
            // Bastion requires this subnet name EXACTLY
            id: '${hubVnet.id}/subnets/AzureBastionSubnet'
          }
          publicIPAddress: {
            id: publicIpId
          }
        }
      }
    ]
  }
}

output bastionId string = bastion.id
