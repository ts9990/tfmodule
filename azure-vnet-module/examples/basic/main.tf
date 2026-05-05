terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0"
    }
  }
}

provider "azurerm" {
  features = {}
}

resource "azurerm_resource_group" "example" {
  name     = "rg-example-vnet"
  location = "East US"
}

module "vnet" {
  source              = "../../"
  name                = "example-vnet"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.20.0.0/16"]
  tags = {
    environment = "dev"
    owner       = "network-team"
  }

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
      name                       = "allow-vnet-inbound"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "VirtualNetwork"
      description                = "Allow internal VNet traffic"
    },
  ]
}
