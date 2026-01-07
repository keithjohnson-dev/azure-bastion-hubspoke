# Azure Hub-and-Spoke + Bastion (Bicep IaC)

Secure administrative access to a private Linux VM in a spoke network using Azure Bastion in a hub VNet. The architecture was first validated in the Azure Portal and then implemented as repeatable Infrastructure as Code using Bicep.

## Objectives

- Design and implement a hub-and-spoke VNet topology with deliberate CIDR planning
- Deploy Azure Bastion using the required AzureBastionSubnet
- Enable private connectivity using hub ↔ spoke VNet peering
- Provision a private Linux VM with no public IP and SSH key authentication
- Enforce least-privilege inbound access using Network Security Groups

## Architecture

This solution uses a hub-and-spoke network topology to centralize secure administrative access while keeping workload resources private.

- **Hub VNet** (`vnet-hub`): `10.0.0.0/16`
  - `AzureBastionSubnet`: `10.0.0.0/26`
  - `snet-shared`: `10.0.1.0/24` (reserved for future shared services)
- **Spoke VNet** (`vnet-spoke`): `10.1.0.0/16`
  - `snet-workload`: `10.1.1.0/24`
- **Peering:** Hub ↔ Spoke
- **Access:** Azure Bastion (Hub) → private VM (Spoke)
- **Workload VM:** no public IP (private only)

See `docs/architecture.md` for the diagram and traffic flow.

## Project Structure

    azure-bastion-hubspoke/
    ├── README.md                          # Project overview and deployment guidance
    ├── infra/                             # Azure Bicep infrastructure as code
    │   ├── main.bicep                     # Subscription-scope deployment entry point
    │   ├── main.parameters.json           # Deployment parameters
    │   └── modules/                       # Reusable Bicep modules
    │       ├── rg.bicep
    │       ├── vnet-hub.bicep
    │       ├── vnet-spoke.bicep
    │       ├── vnet-peering.bicep
    │       ├── public-ip.bicep
    │       ├── bastion.bicep
    │       ├── nsg-workload.bicep
    │       ├── subnet-nsg-assoc.bicep
    │       └── vm-linux-private.bicep
    └── docs/                              # Supporting design notes and troubleshooting
        ├── architecture.md
        └── troubleshooting.md



## Prerequisites

- Azure subscription
- Azure CLI
- Bicep installed (via Azure CLI)
- SSH public key on your machine (macOS: `~/.ssh/id_ed25519.pub`)

## Deploy

1. Set your SSH public key in `infra/main.parameters.json`:
   - `workloadAdminUsername`
   - `workloadSshPublicKey` (public key only)

2. Deploy at subscription scope:

```bash
az deployment sub create \
  --name hubspoke \
  --location eastus \
  --template-file infra/main.bicep \
  --parameters infra/main.parameters.json
```

## Validation

- The workload VM has **no public IP**
- SSH access works **only via Azure Bastion**
- Direct internet access to the VM is not possible
- `nsg-workload` allows inbound SSH **only from** the Bastion subnet (`10.0.0.0/26`)

## Cost Management

This project is designed as a lab environment. To stop all costs, delete the resource groups:

```bash
az group delete -n rg-hub-network --yes --no-wait
az group delete -n rg-spoke-workload --yes --no-wait
```

## Notes

- Azure Bastion deployments may fail in some regions due to temporary capacity constraints; redeploying in another region resolves the issue.
- The Bastion Basic tier is used for the MVP. Bastion Standard (native client support) was intentionally excluded.

## License

MIT
