variable "name" {
  type        = string
  description = "Name of the virtual network."
}

variable "location" {
  type        = string
  description = "Azure region for resources."
}

variable "resource_group_name" {
  type        = string
  description = "Name of the existing Azure resource group."
}

variable "address_space" {
  type        = list(string)
  default     = ["10.0.0.0/16"]
  description = "Address space for the virtual network."
}

variable "dns_servers" {
  type        = list(string)
  default     = []
  description = "Optional custom DNS servers for the virtual network."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags to apply to created resources."
}

variable "enable_nsg" {
  type        = bool
  default     = true
  description = "Create a shared Network Security Group attached to all subnets by default."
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
  default     = []
  description = "Optional custom security rules for the module-created NSG."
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
  default     = []
  description = "Subnet definitions belonging to the virtual network."
}

variable "enable_ddos_protection" {
  type        = bool
  default     = false
  description = "Enable DDoS protection on the virtual network when a DDoS protection plan is provided."
}

variable "ddos_protection_plan_id" {
  type        = string
  default     = ""
  description = "Optional DDoS protection plan resource ID for the virtual network."
}

variable "enable_vm_protection" {
  type        = bool
  default     = false
  description = "Enable VM protection for resources deployed in the VNet."
}
