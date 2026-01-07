targetScope = 'resourceGroup'

@description('Name of the peering resource (e.g., hub-to-spoke).')
param peeringName string

@description('The local VNet name where this peering is created.')
param localVnetName string

@description('The resource ID of the remote VNet to peer to.')
param remoteVnetId string

resource peering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: '${localVnetName}/${peeringName}'
  properties: {
    remoteVirtualNetwork: {
      id: remoteVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}
