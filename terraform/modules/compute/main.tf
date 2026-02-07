variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vlan_config" {
  description = "VLAN configuration from networking module"
  type = map(object({
    vlan_id     = number
    cidr        = string
    gateway     = string
    description = string
    dhcp        = bool
  }))
}

variable "vm_definitions" {
  description = "Map of VM definitions to deploy"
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
}

locals {
  default_vms = {
    # DMZ Zone
    reverse-proxy = {
      hostname    = "rproxy-01"
      vlan        = "dmz"
      role        = "webserver"
      cores       = 2
      memory_mb   = 2048
      disk_gb     = 32
      ip_address  = "10.0.10.10"
      template    = "debian-12-base"
      description = "Reverse proxy / load balancer"
      tags        = ["dmz", "proxy", "nginx"]
    }
    bastion = {
      hostname    = "bastion-01"
      vlan        = "dmz"
      role        = "bastion"
      cores       = 1
      memory_mb   = 1024
      disk_gb     = 16
      ip_address  = "10.0.10.5"
      template    = "debian-12-hardened"
      description = "SSH bastion / jump host"
      tags        = ["dmz", "bastion", "ssh"]
    }

    # Business Zone
    app-server-01 = {
      hostname    = "app-01"
      vlan        = "business"
      role        = "appserver"
      cores       = 4
      memory_mb   = 8192
      disk_gb     = 64
      ip_address  = "10.0.20.10"
      template    = "debian-12-base"
      description = "Application server 1"
      tags        = ["business", "app"]
    }
    app-server-02 = {
      hostname    = "app-02"
      vlan        = "business"
      role        = "appserver"
      cores       = 4
      memory_mb   = 8192
      disk_gb     = 64
      ip_address  = "10.0.20.11"
      template    = "debian-12-base"
      description = "Application server 2"
      tags        = ["business", "app"]
    }

    # Monitoring Zone
    monitoring-server = {
      hostname    = "mon-01"
      vlan        = "monitoring"
      role        = "monitoring"
      cores       = 4
      memory_mb   = 8192
      disk_gb     = 128
      ip_address  = "10.0.30.10"
      template    = "debian-12-base"
      description = "Monitoring stack (Prometheus + Grafana)"
      tags        = ["monitoring", "prometheus", "grafana"]
    }
    log-server = {
      hostname    = "log-01"
      vlan        = "monitoring"
      role        = "monitoring"
      cores       = 2
      memory_mb   = 4096
      disk_gb     = 256
      ip_address  = "10.0.30.11"
      template    = "debian-12-base"
      description = "Centralized logging (Loki / ELK)"
      tags        = ["monitoring", "logging", "loki"]
    }

    # Database Zone
    db-primary = {
      hostname    = "db-01"
      vlan        = "database"
      role        = "dbserver"
      cores       = 4
      memory_mb   = 16384
      disk_gb     = 256
      ip_address  = "10.0.40.10"
      template    = "debian-12-base"
      description = "Primary database server"
      tags        = ["database", "postgresql", "primary"]
    }
    db-replica = {
      hostname    = "db-02"
      vlan        = "database"
      role        = "dbserver"
      cores       = 4
      memory_mb   = 16384
      disk_gb     = 256
      ip_address  = "10.0.40.11"
      template    = "debian-12-base"
      description = "Database replica"
      tags        = ["database", "postgresql", "replica"]
    }

    # FileService Zone
    file-server = {
      hostname    = "fs-01"
      vlan        = "fileservice"
      role        = "fileserver"
      cores       = 2
      memory_mb   = 4096
      disk_gb     = 512
      ip_address  = "10.0.50.10"
      template    = "debian-12-base"
      description = "File server (NFS/SMB)"
      tags        = ["fileservice", "nfs", "smb"]
    }
    backup-server = {
      hostname    = "bkp-01"
      vlan        = "fileservice"
      role        = "fileserver"
      cores       = 2
      memory_mb   = 4096
      disk_gb     = 1024
      ip_address  = "10.0.50.11"
      template    = "debian-12-base"
      description = "Backup server"
      tags        = ["fileservice", "backup"]
    }
  }

  vms = length(var.vm_definitions) > 0 ? var.vm_definitions : local.default_vms
}

output "vm_inventory" {
  description = "Complete VM inventory"
  value       = local.vms
}

output "vms_by_vlan" {
  description = "VMs grouped by VLAN"
  value = {
    for vlan_name in distinct([for vm in values(local.vms) : vm.vlan]) :
    vlan_name => {
      for k, v in local.vms : k => v if v.vlan == vlan_name
    }
  }
}

output "vms_by_role" {
  description = "VMs grouped by role"
  value = {
    for role in distinct([for vm in values(local.vms) : vm.role]) :
    role => {
      for k, v in local.vms : k => v if v.role == role
    }
  }
}
