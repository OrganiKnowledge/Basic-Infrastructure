output "network_summary" {
  description = "Complete network configuration summary"
  value = {
    environment    = var.environment
    vlans          = local.vlans
    firewall_rules = local.effective_firewall_rules
    dns_servers    = var.dns_servers
  }
}
