terraform {
  required_version = ">= 1.5.0"

  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "~> 3.0"
    }
  }

  backend "local" {
    path = "terraform.tfstate"
  }
}

provider "proxmox" {
  pm_api_url          = var.proxmox_api_url
  pm_api_token_id     = var.proxmox_api_token_id
  pm_api_token_secret = var.proxmox_api_token_secret
  pm_tls_insecure     = var.proxmox_tls_insecure
  pm_parallel         = 2
}

module "networking" {
  source      = "../../modules/networking"
  environment = var.environment
  vlans       = var.vlans
  dns_servers = var.dns_servers
}

module "compute" {
  source         = "../../modules/compute"
  environment    = var.environment
  vlan_config    = module.networking.vlans
  vm_definitions = var.vm_definitions
}

module "security" {
  source              = "../../modules/security"
  environment         = var.environment
  ssh_public_keys     = var.ssh_public_keys
  admin_users         = var.admin_users
  allowed_ssh_sources = var.allowed_ssh_sources
}

resource "proxmox_vm_qemu" "vms" {
  for_each = module.compute.vm_inventory

  name        = each.value.hostname
  desc        = each.value.description
  target_node = var.proxmox_target_node
  clone       = each.value.template
  agent       = 1
  os_type     = "cloud-init"
  cores       = each.value.cores
  memory      = each.value.memory_mb
  scsihw      = "virtio-scsi-single"
  bootdisk    = "scsi0"
  tags        = join(";", each.value.tags)

  disks {
    scsi {
      scsi0 {
        disk {
          size    = each.value.disk_gb
          storage = var.proxmox_storage
        }
      }
    }
  }

  network {
    model  = "virtio"
    bridge = var.proxmox_bridge
    tag    = module.networking.vlan_ids[each.value.vlan]
  }

  ipconfig0 = "ip=${each.value.ip_address}/24,gw=${module.networking.vlan_gateways[each.value.vlan]}"

  ciuser     = var.cloud_init_user
  cipassword = var.cloud_init_password
  sshkeys    = join("\n", values(var.ssh_public_keys))

  lifecycle {
    ignore_changes = [
      network,
      desc,
      tags
    ]
  }
}

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/../../shared/inventory.tftpl", {
    vms_by_role = module.compute.vms_by_role
    environment = var.environment
  })
  filename = "${path.module}/../../../ansible/inventory/proxmox/hosts.ini"
}
