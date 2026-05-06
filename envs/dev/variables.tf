variable "environment" {
  type        = string
  description = "Deployment environment name, e.g. dev, staging, prod."
  default     = "dev"
}

variable "location" {
  type        = string
  description = "Azure region for the environment."
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure resource group for this environment."
  default     = "rg-dev-eastus"
}

variable "address_space" {
  type        = list(string)
  default     = ["10.10.0.0/16"]
  description = "Address space for the VNet."
}

variable "dns_servers" {
  type        = list(string)
  default     = []
  description = "Optional DNS servers for the VNet."
}

variable "tags" {
  type = map(string)
  default = {
    project     = "azure-vnet-demo"
    owner       = "dev-team"
    cost_center = "devops"
  }
  description = "Additional tags to apply to deployed resources."
}

variable "enable_nsg" {
  type        = bool
  default     = true
  description = "Whether the VNET module should create a shared NSG."
}

variable "nsg_rules" {
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    description                = optional(string)
  }))
  default = [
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
  description = "Custom NSG rules for the shared network security group."
}

variable "subnets" {
  type = list(object({
    name                                  = string
    prefix                                = string
    service_endpoints                     = optional(list(string), [])
    private_endpoint_network_policies     = optional(bool, false)
    private_link_service_network_policies = optional(bool, false)
    route_table_id                        = optional(string)
    network_security_group_id             = optional(string)
    delegations = optional(list(object({
      name = string
      service_delegation = object({
        name    = string
        actions = list(string)
      })
    })), [])
  }))
  default = [
    {
      name                              = "app-subnet"
      prefix                            = "10.10.1.0/24"
      service_endpoints                 = ["Microsoft.Storage"]
      private_endpoint_network_policies = true
    },
    {
      name                                  = "db-subnet"
      prefix                                = "10.10.2.0/24"
      private_link_service_network_policies = true
    },
  ]
  description = "Subnet definitions for the environment VNet."
}

variable "create_vm" {
  type        = bool
  default     = true
  description = "Whether to create a dev VM in this environment."
}

variable "vm_subnet_name" {
  type        = string
  default     = "app-subnet"
  description = "Subnet name where the VM will be placed."
}

variable "vm_size" {
  type        = string
  default     = "Standard_B1s"
  description = "Size of the dev virtual machine."
}

variable "vm_admin_username" {
  type        = string
  default     = "azureuser"
  description = "Admin username for the dev VM."
}

variable "vm_admin_password" {
  type        = string
  default     = ""
  description = "Optional admin password for the dev VM. If empty, a random password is generated."
}
