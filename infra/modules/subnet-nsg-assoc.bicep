targetScope = 'resourceGroup'

param vnetName string
param subnetName string
param subnetPrefix string
param nsgId string

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' = {
  name: '${vnetName}/${subnetName}'
  properties: {
    addressPrefix: subnetPrefix
    networkSecurityGroup: {
      id: nsgId
    }
  }
}

