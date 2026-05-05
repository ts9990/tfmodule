# Azure VNet Module

Reusable Terraform module to provision an Azure Virtual Network with optional subnet-level security configuration.

## What this module creates
- `azurerm_virtual_network`
- optional `azurerm_network_security_group`
- optional `azurerm_network_security_rule`s
- one or more `azurerm_subnet`s

## Features
- Flexible subnet definitions with service endpoints and delegation support
- Optional NSG creation with customizable rules
- Optional DDoS protection plan integration
- Outputs designed for reuse by other modules

## Example usage

```hcl
module "vnet" {
  source              = "../azure-vnet-module"
  name                = "example-vnet"
  location            = "East US"
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.20.0.0/16"]

  subnets = [
    {
      name                              = "app-subnet"
      prefix                            = "10.20.1.0/24"
      service_endpoints                 = ["Microsoft.Storage"]
      private_endpoint_network_policies = true
    },
    {
      name                              = "db-subnet"
      prefix                            = "10.20.2.0/24"
      private_link_service_network_policies = true
    },
  ]

  enable_nsg = true
  nsg_rules = [
    {
      name                        = "allow-vnet-inbound"
      priority                    = 100
      direction                   = "Inbound"
      access                      = "Allow"
      protocol                    = "Tcp"
      source_port_range           = "*"
      destination_port_range      = "*"
      source_address_prefix       = "VirtualNetwork"
      destination_address_prefix  = "VirtualNetwork"
      description                 = "Allow traffic inside the VNet"
    },
  ]
}
```

## Inputs

Refer to the variable definitions in `variables.tf` for all supported inputs.

## Outputs

- `vnet_id`
- `vnet_name`
- `vnet_address_space`
- `subnet_ids`
- `subnets`
- `nsg_id`

## Generating documentation

If you install `terraform-docs`, you can regenerate the README from the module metadata:

```powershell
cd azure-vnet-module
terraform-docs markdown table . > README.md
```

Or use the included helper script:

```powershell
cd azure-vnet-module
./generate-docs.ps1
```
