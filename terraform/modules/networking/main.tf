variable "environment" {
  description = "Environment name (e.g., production, staging)"
  type        = string
}

variable "vlans" {
  description = "Map of VLAN configurations"
  type = map(object({
    vlan_id     = number
    cidr        = string
    gateway     = string
    description = string
    dhcp        = bool
  }))
}

variable "dns_servers" {
  description = "List of DNS servers"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

locals {
  vlan_defaults = {
    dmz = {
      vlan_id     = 10
      cidr        = "10.0.10.0/24"
      gateway     = "10.0.10.1"
      description = "DMZ - Public-facing services"
      dhcp        = false
    }
    business = {
      vlan_id     = 20
      cidr        = "10.0.20.0/24"
      gateway     = "10.0.20.1"
      description = "Business - Application servers"
      dhcp        = false
    }
    monitoring = {
      vlan_id     = 30
      cidr        = "10.0.30.0/24"
      gateway     = "10.0.30.1"
      description = "Monitoring - Observability stack"
      dhcp        = false
    }
    database = {
      vlan_id     = 40
      cidr        = "10.0.40.0/24"
      gateway     = "10.0.40.1"
      description = "Database - Data stores"
      dhcp        = false
    }
    fileservice = {
      vlan_id     = 50
      cidr        = "10.0.50.0/24"
      gateway     = "10.0.50.1"
      description = "FileService - File storage and shares"
      dhcp        = false
    }
  }

  vlans = length(var.vlans) > 0 ? var.vlans : local.vlan_defaults
}

output "vlans" {
  description = "Configured VLAN details"
  value       = local.vlans
}

output "vlan_ids" {
  description = "Map of VLAN names to their IDs"
  value       = { for k, v in local.vlans : k => v.vlan_id }
}

output "vlan_cidrs" {
  description = "Map of VLAN names to their CIDRs"
  value       = { for k, v in local.vlans : k => v.cidr }
}

output "vlan_gateways" {
  description = "Map of VLAN names to their gateways"
  value       = { for k, v in local.vlans : k => v.gateway }
}
