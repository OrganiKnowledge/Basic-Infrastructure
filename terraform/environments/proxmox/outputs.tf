output "vm_ips" {
  description = "Map of VM names to IP addresses"
  value = {
    for k, vm in proxmox_vm_qemu.vms : k => vm.default_ipv4_address
  }
}

output "network_summary" {
  description = "Network configuration"
  value       = module.networking.network_summary
}

output "vm_inventory" {
  description = "Full VM inventory"
  value       = module.compute.vm_inventory
}

output "security_config" {
  description = "Security configuration"
  value       = module.security.security_config
  sensitive   = true
}

output "vms_by_vlan" {
  description = "VMs organized by VLAN zone"
  value       = module.compute.vms_by_vlan
}
