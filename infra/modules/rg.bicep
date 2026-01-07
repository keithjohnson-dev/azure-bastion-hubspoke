targetScope = 'subscription'

@description('Name of the resource group.')
param rgName string

@description('Azure region for the resource group.')
param location string

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgName
  location: location
}
