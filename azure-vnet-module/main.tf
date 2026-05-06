locals {
  ddos_plan_present = trimspace(var.ddos_protection_plan_id) != ""
}

resource "azurerm_virtual_network" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = var.address_space
  dns_servers         = var.dns_servers
  tags                = var.tags

  dynamic "ddos_protection_plan" {
    for_each = var.enable_ddos_protection && local.ddos_plan_present ? [1] : []
    content {
      id     = var.ddos_protection_plan_id
      enable = true
    }
  }
}

resource "azurerm_network_security_group" "this" {
  count               = var.enable_nsg ? 1 : 0
  name                = "${var.name}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "this" {
  count = var.enable_nsg ? length(var.nsg_rules) : 0

  name                        = var.nsg_rules[count.index].name
  priority                    = var.nsg_rules[count.index].priority
  direction                   = var.nsg_rules[count.index].direction
  access                      = var.nsg_rules[count.index].access
  protocol                    = var.nsg_rules[count.index].protocol
  source_port_range           = var.nsg_rules[count.index].source_port_range
  destination_port_range      = var.nsg_rules[count.index].destination_port_range
  source_address_prefix       = var.nsg_rules[count.index].source_address_prefix
  destination_address_prefix  = var.nsg_rules[count.index].destination_address_prefix
  description                 = try(var.nsg_rules[count.index].description, null)
  network_security_group_name = azurerm_network_security_group.this[0].name
  resource_group_name         = var.resource_group_name
}

resource "azurerm_subnet" "this" {
  for_each = { for subnet in var.subnets : subnet.name => subnet }

  name                 = each.value.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [each.value.prefix]
  service_endpoints    = each.value.service_endpoints

  dynamic "delegation" {
    for_each = each.value.delegations != null ? each.value.delegations : []
    content {
      name = delegation.value.name

      service_delegation {
        name    = delegation.value.service_delegation.name
        actions = delegation.value.service_delegation.actions
      }
    }
  }
}

resource "azurerm_subnet_route_table_association" "this" {
  for_each = { for subnet in var.subnets : subnet.name => subnet if try(subnet.route_table_id, null) != null }

  subnet_id      = azurerm_subnet.this[each.key].id
  route_table_id = each.value.route_table_id
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = { for subnet in var.subnets : subnet.name => subnet if try(subnet.network_security_group_id, null) != null || var.enable_nsg }

  subnet_id                 = azurerm_subnet.this[each.key].id
  network_security_group_id = try(each.value.network_security_group_id, null) != null ? each.value.network_security_group_id : azurerm_network_security_group.this[0].id
}
