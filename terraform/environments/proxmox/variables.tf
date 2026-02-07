variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "proxmox_api_url" {
  description = "Proxmox API URL (e.g., https://proxmox.example.com:8006/api2/json)"
  type        = string
}

variable "proxmox_api_token_id" {
  description = "Proxmox API token ID"
  type        = string
  sensitive   = true
}

variable "proxmox_api_token_secret" {
  description = "Proxmox API token secret"
  type        = string
  sensitive   = true
}

variable "proxmox_tls_insecure" {
  description = "Skip TLS verification for Proxmox API"
  type        = bool
  default     = false
}

variable "proxmox_target_node" {
  description = "Proxmox node to deploy VMs on"
  type        = string
  default     = "pve"
}

variable "proxmox_storage" {
  description = "Proxmox storage pool for VM disks"
  type        = string
  default     = "local-lvm"
}

variable "proxmox_bridge" {
  description = "Proxmox network bridge"
  type        = string
  default     = "vmbr0"
}

variable "cloud_init_user" {
  description = "Cloud-init default user"
  type        = string
  default     = "deploy"
}

variable "cloud_init_password" {
  description = "Cloud-init default password"
  type        = string
  sensitive   = true
  default     = ""
}

variable "vlans" {
  description = "VLAN configuration overrides"
  type = map(object({
    vlan_id     = number
    cidr        = string
    gateway     = string
    description = string
    dhcp        = bool
  }))
  default = {}
}

variable "dns_servers" {
  description = "DNS servers"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

variable "vm_definitions" {
  description = "VM definition overrides"
  type = map(object({
    hostname    = string
    vlan        = string
    role        = string
    cores       = number
    memory_mb   = number
    disk_gb     = number
    ip_address  = string
    template    = string
    description = string
    tags        = list(string)
  }))
  default = {}
}

variable "ssh_public_keys" {
  description = "SSH public keys for VM access"
  type        = map(string)
  default     = {}
}

variable "admin_users" {
  description = "Admin users with sudo access"
  type        = list(string)
  default     = ["admin"]
}

variable "allowed_ssh_sources" {
  description = "CIDR blocks allowed for SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
