# Payment Infrastructure

Infrastructure as Code for an e-commerce payment platform, built with **Terraform** on **Microsoft Azure** and deployed through **Azure DevOps CI/CD** pipelines.

This project gives hands-on exposure to Azure DevOps, Terraform, remote state management, and multi-environment deployments.

## Project Overview

The overall e-commerce project is split into three Azure DevOps repositories:

| Repository | Purpose |
|---|---|
| **Infrastructure** (this repo) | Terraform code that provisions the Azure resources |
| **Application** | Backend application code |
| **UI** | Front-end website code |

This repository covers the **Infrastructure** portion.

## Architecture

Terraform provisions the following resources in Azure (region: **Southeast Asia**):

| Resource | Terraform File | Name Pattern |
|---|---|---|
| Resource Group | `resource-group.tf` | `<env>-payment-rg` |
| Virtual Network (`10.0.0.0/16`) | `virtual-network.tf` | `<env>-payment-vnet` |
| Subnet (`10.0.0.0/24`) | `virtual-network.tf` | `<env>-payment-snet` |
| Network Security Group (attached to the subnet) | `network-security-group.tf` | `<env>-payment-nsg` |
| Storage Account with static website hosting | `storage-account.tf` | `<env>paymentstorage` |

`<env>` is set by the `environment` variable (`dev` or `prod`), so the same code builds both environments.

## Repository Structure

```
.
├── azure-pipelines.yml        # CI pipeline: packages and publishes the Terraform files
├── backend.tf                 # Remote state configuration (Azure Storage)
├── providers.tf               # Terraform and AzureRM provider configuration
├── variables.tf               # Input variables (environment, location)
├── resource-group.tf          # Resource group
├── virtual-network.tf         # VNet, subnet, and NSG association
├── network-security-group.tf  # Network security group
├── storage-account.tf         # Storage account + static website
└── README.md
```

## Branching Strategy

| Branch | Environment |
|---|---|
| `dev` | Development |
| `Prod` | Production |

Changes are made and tested on `dev` first, then promoted to `Prod`. A push to either branch triggers the pipeline.

## Remote State

Terraform state is stored remotely in an Azure Storage Account instead of on a local machine, so it is safe, shared, and survives machine loss. The backend is configured in `backend.tf`:

| Setting | Value |
|---|---|
| Resource group | `terraform_state_file` |
| Storage account | `terraformstatefile243` |
| Container | `terraformfile` |
| State file key | `dev_payments.tfstate` |

> **Note:** Each environment needs its own state file. When deploying Production, use a different `key` (for example `prod_payments.tfstate`) so Dev and Prod do not share or overwrite each other's state.

## CI/CD Pipeline

The pipeline is defined in `azure-pipelines.yml`.

- **Triggers:** pushes to `dev` and `Prod`
- **Agent pool:** `Linux-Agent` (a self-hosted Linux agent)
- **Build stage:** copies the Terraform files and publishes them as a build artifact named `drop`
- **Release stage:** takes the `drop` artifact and runs Terraform to deploy the infrastructure to the target environment (Dev or Prod)

## Prerequisites

- An Azure subscription
- An Azure DevOps organization and project
- [Terraform](https://developer.hashicorp.com/terraform/install) installed on the agent (and locally if running manually)
- A self-hosted Linux agent registered in the `Linux-Agent` pool
- A storage account and container for remote state (see [Remote State](#remote-state))
- An Azure DevOps service connection with permission to deploy to the subscription

## Getting Started

### 1. Start the self-hosted agent

On the agent machine, from the agent folder, start it in a bash terminal:

```bash
./run.sh
```

The pipeline cannot run until the agent shows as **Online** in Azure DevOps (Project Settings > Agent pools > `Linux-Agent`).

### 2. Run Terraform manually (optional)

```bash
az login
terraform init
terraform plan -var="environment=dev"
terraform apply -var="environment=dev"
```

To tear everything down:

```bash
terraform destroy -var="environment=dev"
```

### 3. Deploy through the pipeline

1. Push your changes to the `dev` branch.
2. The pipeline builds and publishes the `drop` artifact.
3. The release deploys the Dev infrastructure.
4. After verifying Dev, merge to `Prod` and deploy Production the same way.

## Configuration

| Variable | Description | Default |
|---|---|---|
| `environment` | Deployment environment (`dev`, `prod`) | `dev` |
| `location` | Azure region | `Southeast Asia` |

## What I Learned

- Creating and managing Azure DevOps repositories and branches
- Writing Terraform to create and destroy Azure resources
- Storing Terraform state remotely in an Azure Storage Account
- Deploying infrastructure through Azure DevOps CI/CD
- Running separate Dev and Production environments from one codebase

## Challenges and Solutions

### 1. Terraform did not recognize existing resources

**Problem:** I deleted the Terraform state file and then manually deleted the resources in the Azure portal. Terraform no longer knew about the infrastructure and could not manage it.

**Solution:** I redeployed the resources with Terraform and saved the state file in the cloud (Azure Storage). 

**Lesson:** Never delete the state file, and avoid changing Terraform-managed resources manually in the portal. Remote state with versioning enabled adds protection.

### 2. Pipeline runs failed because the Linux agent was not running

**Problem:** The pipeline failed repeatedly because the self-hosted Linux agent had not been started.

**Solution:** I started the agent from bash and confirmed it showed as Online in the `Linux-Agent` pool before running the pipeline.

### 3. Release failed with exit code 1

**Problem:** The release failed multiple times with exit code 1 because the storage container holding the Terraform state did not have the right access permissions.

**Solution:** I updated the access on the storage container so the pipeline could read and write the state file, and the release then succeeded.

## Future Improvements

- Use a separate state file key per environment
- Move `subscription_id` and `tenant_id` out of `providers.tf` into variables or pipeline settings
- Enable blob versioning on the state storage container
- Re-enable the NSG deny rule and add rules appropriate for the payment workload
- Add a `terraform plan` approval step before `apply` in Production
- Integrate with the Application and UI repositories

## Contributing

1. Create a feature branch from `dev`.
2. Make your changes and run `terraform fmt` and `terraform validate`.
3. Open a pull request into `dev`.
4. After testing in Dev, promote the changes to `Prod`.
