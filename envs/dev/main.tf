terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

locals {
  resource_prefix    = "${var.environment}-${var.location}"
  common_tags        = merge({ environment = var.environment, region = var.location }, var.tags)
  storage_account_name = substr(replace(lower("${local.resource_prefix}devsa"), "/[^a-z0-9]/", ""), 0, 24)
  vm_password        = var.vm_admin_password != "" ? var.vm_admin_password : random_password.vm_password.result
}

resource "azurerm_resource_group" "dev" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

resource "random_password" "vm_password" {
  length            = 20
  special           = true
  override_special  = "@#$%&*()-_=+[]{}<>?"
}

module "vnet" {
  source              = "../../azure-vnet-module"
  name                = "${local.resource_prefix}-vnet"
  location            = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name
  address_space       = var.address_space
  dns_servers         = var.dns_servers
  tags                = local.common_tags
  enable_nsg          = var.enable_nsg
  nsg_rules           = var.nsg_rules
  subnets             = var.subnets
}

resource "azurerm_public_ip" "vm_ip" {
  count               = var.create_vm ? 1 : 0
  name                = "${local.resource_prefix}-pip"
  location            = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_network_interface" "vm_nic" {
  count               = var.create_vm ? 1 : 0
  name                = "${local.resource_prefix}-nic"
  location            = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = module.vnet.subnet_ids[var.vm_subnet_name]
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_ip[0].id
  }

  tags = local.common_tags
}

resource "azurerm_linux_virtual_machine" "dev_vm" {
  count               = var.create_vm ? 1 : 0
  name                = "${local.resource_prefix}-vm"
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location
  network_interface_ids = [azurerm_network_interface.vm_nic[0].id]
  size                = var.vm_size
  admin_username      = var.vm_admin_username
  admin_password      = local.vm_password

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = local.common_tags
}

resource "azurerm_storage_account" "dev" {
  name                     = local.storage_account_name
  resource_group_name      = azurerm_resource_group.dev.name
  location                 = azurerm_resource_group.dev.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  https_traffic_only_enabled = true
  public_network_access_enabled = false
  tags                     = local.common_tags
}
