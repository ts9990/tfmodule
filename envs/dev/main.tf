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
  resource_prefix      = "${var.environment}-${var.location}"
  common_tags          = merge({ environment = var.environment, region = var.location }, var.tags)
  storage_account_name = substr(replace(lower("${local.resource_prefix}devsa"), "/[^a-z0-9]/", ""), 0, 24)
  vm_password          = var.vm_admin_password != "" ? var.vm_admin_password : random_password.vm_password.result
}

resource "azurerm_resource_group" "dev" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

resource "random_password" "vm_password" {
  length           = 20
  special          = true
  override_special = "@#$%&*()-_=+[]{}<>?"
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
  count                           = var.create_vm ? 1 : 0
  name                            = "${local.resource_prefix}-vm"
  resource_group_name             = azurerm_resource_group.dev.name
  location                        = azurerm_resource_group.dev.location
  network_interface_ids           = [azurerm_network_interface.vm_nic[0].id]
  size                            = var.vm_size
  admin_username                  = var.vm_admin_username
  admin_password                  = local.vm_password
  disable_password_authentication = false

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
  name                          = local.storage_account_name
  resource_group_name           = azurerm_resource_group.dev.name
  location                      = azurerm_resource_group.dev.location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  account_kind                  = "StorageV2"
  https_traffic_only_enabled    = true
  public_network_access_enabled = false
  tags                          = local.common_tags
}

resource "azurerm_private_endpoint" "storage" {
  name                = "${local.resource_prefix}-storage-pe"
  location            = azurerm_resource_group.dev.location
  resource_group_name = azurerm_resource_group.dev.name
  subnet_id           = module.vnet.subnet_ids["app-subnet"]

  private_service_connection {
    name                           = "${local.resource_prefix}-storage-psc"
    private_connection_resource_id = azurerm_storage_account.dev.id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

  tags = local.common_tags
}

resource "azurerm_private_dns_zone" "storage" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.dev.name
  tags                = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "storage" {
  name                  = "${local.resource_prefix}-storage-dns-link"
  resource_group_name   = azurerm_resource_group.dev.name
  private_dns_zone_name = azurerm_private_dns_zone.storage.name
  virtual_network_id    = module.vnet.vnet_id
  tags                  = local.common_tags
}
