output "vnet_id" {
  description = "ID of the Azure virtual network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Azure virtual network."
  value       = azurerm_virtual_network.this.name
}

output "vnet_address_space" {
  description = "Address space configured for the virtual network."
  value       = azurerm_virtual_network.this.address_space
}

output "subnet_ids" {
  description = "Map of subnet names to subnet IDs."
  value       = { for k, s in azurerm_subnet.this : k => s.id }
}

output "subnets" {
  description = "List of subnet objects with runtime metadata."
  value = [
    for k, s in azurerm_subnet.this : {
      name                      = s.name
      id                        = s.id
      prefix                    = s.address_prefixes[0]
      network_security_group_id = null
      route_table_id            = null
    }
  ]
}

output "nsg_id" {
  description = "ID of the module-created Network Security Group, if enabled."
  value       = try(azurerm_network_security_group.this[0].id, null)
}
