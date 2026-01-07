targetScope = 'subscription'

param location string = 'eastus'

param hubRgName string = 'rg-hub-network'
param spokeRgName string = 'rg-spoke-workload'

param hubVnetName string = 'vnet-hub'
param spokeVnetName string = 'vnet-spoke'

param bastionName string = 'bas-hub-01'
param bastionPipName string = 'pip-bastion-hub'

param workloadNsgName string = 'nsg-workload'
param workloadVmName string = 'vm-workload-01'
param workloadAdminUsername string
@secure()
param workloadSshPublicKey string


module hubRg './modules/rg.bicep' = {
  name: 'hubRg'
  params: {
    rgName: hubRgName
    location: location
  }
}

module spokeRg './modules/rg.bicep' = {
  name: 'spokeRg'
  params: {
    rgName: spokeRgName
    location: location
  }
}

module hubVnet './modules/vnet-hub.bicep' = {
  name: 'hubVnet'
  scope: resourceGroup(hubRgName)
  dependsOn: [hubRg]
  params: {
    vnetName: hubVnetName
    location: location
  }
}

module spokeVnet './modules/vnet-spoke.bicep' = {
  name: 'spokeVnet'
  scope: resourceGroup(spokeRgName)
  dependsOn: [spokeRg]
  params: {
    vnetName: spokeVnetName
    location: location
  }
}

module hubToSpoke './modules/vnet-peering.bicep' = {
  name: 'hubToSpokePeering'
  scope: resourceGroup(hubRgName)
  dependsOn: [
    hubVnet
  ]
  params: {
    peeringName: 'hub-to-spoke'
    localVnetName: hubVnetName
    remoteVnetId: spokeVnet.outputs.vnetId
  }
}

module spokeToHub './modules/vnet-peering.bicep' = {
  name: 'spokeToHubPeering'
  scope: resourceGroup(spokeRgName)
  dependsOn: [
    spokeVnet
  ]
  params: {
    peeringName: 'spoke-to-hub'
    localVnetName: spokeVnetName
    remoteVnetId: hubVnet.outputs.vnetId
  }
}

module bastionPip './modules/public-ip.bicep' = {
  name: 'bastionPip'
  scope: resourceGroup(hubRgName)
  dependsOn: [
    hubRg
  ]
  params: {
    pipName: bastionPipName
    location: location
  }
}

module bastion './modules/bastion.bicep' = {
  name: 'bastion'
  scope: resourceGroup(hubRgName)
  dependsOn: [
    hubVnet
    //bastionPip
  ]
  params: {
    bastionName: bastionName
    location: location
    hubVnetName: hubVnetName
    publicIpId: bastionPip.outputs.pipId
  }
}

module workloadNsg './modules/nsg-workload.bicep' = {
  name: 'workloadNsg'
  scope: resourceGroup(spokeRgName)
  params: {
    nsgName: workloadNsgName
    location: location
    bastionSubnetCidr: '10.0.0.0/26'
  }
}

module workloadSubnetAssoc './modules/subnet-nsg-assoc.bicep' = {
  name: 'workloadSubnetNsgAssoc'
  scope: resourceGroup(spokeRgName)
  params: {
    vnetName: spokeVnetName
    subnetName: 'snet-workload'
    subnetPrefix: '10.1.1.0/24'
    nsgId: workloadNsg.outputs.nsgId
  }
}

module workloadVm './modules/vm-linux-private.bicep' = {
  name: 'workloadVm'
  scope: resourceGroup(spokeRgName)
  dependsOn: [workloadSubnetAssoc]
  params: {
    vmName: workloadVmName
    location: location
    adminUsername: workloadAdminUsername
    sshPublicKey: workloadSshPublicKey
    vnetName: spokeVnetName
    subnetName: 'snet-workload'
  }
}


