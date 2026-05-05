
## Repository structure

- `azure-vnet-module/` — reusable Terraform module for an Azure Virtual Network, subnets, and optional NSG / DDoS features.
- `envs/dev/` — environment-specific deployment code for the dev environment.
- `.github/workflows/terraform.yml` — GitHub Actions workflow for plan/apply.

## Dev environment design

- A dedicated RG named `rg-dev-eastus`
- A reusable VNET module with tagged subnets
- A dev Linux VM attached to a subnet
- A storage account for dev artifacts or logs

## How this is made flexible

- Environment-specific values are defined in `envs/dev/terraform.tfvars`
- The VNET module is reused from `../azure-vnet-module`
- Common tags are merged at runtime so every resource carries `environment`, `region`, `project`, and `owner`
- The folder pattern allows adding `envs/staging/` or `envs/prod/` later

## Pipeline lifecycle

- Pull requests run `terraform init`, `terraform fmt`, `terraform validate`, and `terraform plan`
- Merges to `main` run `terraform apply` for the dev environment
- This gives a safe release path: review changes first, then deploy from the protected branch

## Using the repo

```powershell
cd envs/dev
terraform init
terraform plan
terraform apply
```

## GitHub Actions setup

Set a secret named `AZURE_CREDENTIALS` with service principal credentials in JSON format.

Example GitHub secret payload:

```json
{
  "clientId": "...",
  "clientSecret": "...",
  "subscriptionId": "...",
  "tenantId": "..."
}
```

## Useful outputs

This repo exposes the VNET ID, subnet IDs, VM ID, public IP, and storage account name. Those outputs are useful for later modules or external systems that need to connect into the dev environment.
