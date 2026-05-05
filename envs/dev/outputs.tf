output "resource_group_name" {
  description = "Resource group created for the dev environment."
  value       = azurerm_resource_group.dev.name
}

output "vnet_id" {
  description = "ID of the deployed virtual network."
  value       = module.vnet.vnet_id
}

output "subnet_ids" {
  description = "Map of subnet names to subnet IDs."
  value       = module.vnet.subnet_ids
}

output "vm_id" {
  description = "ID of the dev VM."
  value       = try(azurerm_linux_virtual_machine.dev_vm[0].id, null)
}

output "vm_public_ip" {
  description = "Public IP address assigned to the dev VM."
  value       = try(azurerm_public_ip.vm_ip[0].ip_address, null)
}

output "storage_account_name" {
  description = "Name of the storage account created for dev resources."
  value       = azurerm_storage_account.dev.name
}

output "vm_admin_password" {
  description = "Admin password for the dev VM. This output is sensitive."
  value       = local.vm_password
  sensitive   = true
}
