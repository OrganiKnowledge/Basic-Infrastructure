variable "firewall_rules" {
  description = "List of firewall rules between VLANs"
  type = list(object({
    name        = string
    source_vlan = string
    dest_vlan   = string
    protocol    = string
    port        = string
    action      = string
  }))
  default = []
}

locals {
  default_firewall_rules = [
    {
      name        = "dmz-to-business"
      source_vlan = "dmz"
      dest_vlan   = "business"
      protocol    = "tcp"
      port        = "443,8080"
      action      = "allow"
    },
    {
      name        = "business-to-database"
      source_vlan = "business"
      dest_vlan   = "database"
      protocol    = "tcp"
      port        = "5432,3306,27017"
      action      = "allow"
    },
    {
      name        = "business-to-fileservice"
      source_vlan = "business"
      dest_vlan   = "fileservice"
      protocol    = "tcp"
      port        = "445,2049"
      action      = "allow"
    },
    {
      name        = "monitoring-to-all"
      source_vlan = "monitoring"
      dest_vlan   = "*"
      protocol    = "tcp"
      port        = "9090,9100,9093,3000"
      action      = "allow"
    },
    {
      name        = "all-to-monitoring"
      source_vlan = "*"
      dest_vlan   = "monitoring"
      protocol    = "tcp"
      port        = "9090,9100"
      action      = "allow"
    },
    {
      name        = "deny-dmz-to-database"
      source_vlan = "dmz"
      dest_vlan   = "database"
      protocol    = "*"
      port        = "*"
      action      = "deny"
    },
    {
      name        = "deny-dmz-to-fileservice"
      source_vlan = "dmz"
      dest_vlan   = "fileservice"
      protocol    = "*"
      port        = "*"
      action      = "deny"
    }
  ]

  effective_firewall_rules = length(var.firewall_rules) > 0 ? var.firewall_rules : local.default_firewall_rules
}

output "firewall_rules" {
  description = "Active firewall rules"
  value       = local.effective_firewall_rules
}
