terraform {
  required_version = ">= 1.5.0"

  required_providers {
    vsphere = {
      source  = "hashicorp/vsphere"
      version = "~> 2.6"
    }
  }

  backend "local" {
    path = "terraform.tfstate"
  }
}

provider "vsphere" {
  user                 = var.vsphere_user
  password             = var.vsphere_password
  vsphere_server       = var.vsphere_server
  allow_unverified_ssl = var.vsphere_allow_unverified_ssl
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

data "vsphere_datacenter" "dc" {
  name = var.vsphere_datacenter
}

data "vsphere_compute_cluster" "cluster" {
  name          = var.vsphere_cluster
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_datastore" "datastore" {
  name          = var.vsphere_datastore
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_network" "networks" {
  for_each      = module.networking.vlans
  name          = "VLAN-${each.value.vlan_id}-${each.key}"
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_virtual_machine" "templates" {
  for_each      = toset(distinct([for vm in values(module.compute.vm_inventory) : vm.template]))
  name          = each.value
  datacenter_id = data.vsphere_datacenter.dc.id
}

resource "vsphere_virtual_machine" "vms" {
  for_each = module.compute.vm_inventory

  name             = each.value.hostname
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vsphere_folder

  num_cpus = each.value.cores
  memory   = each.value.memory_mb
  guest_id = data.vsphere_virtual_machine.templates[each.value.template].guest_id

  network_interface {
    network_id   = data.vsphere_network.networks[each.value.vlan].id
    adapter_type = "vmxnet3"
  }

  disk {
    label            = "disk0"
    size             = each.value.disk_gb
    thin_provisioned = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.templates[each.value.template].id

    customize {
      linux_options {
        host_name = each.value.hostname
        domain    = var.domain
      }

      network_interface {
        ipv4_address = each.value.ip_address
        ipv4_netmask = 24
      }

      ipv4_gateway    = module.networking.vlan_gateways[each.value.vlan]
      dns_server_list = var.dns_servers
    }
  }

  tags = [for tag in each.value.tags : vsphere_tag.vm_tags[tag].id]

  lifecycle {
    ignore_changes = [
      annotation,
      clone
    ]
  }
}

resource "vsphere_tag_category" "category" {
  name        = "infrastructure-${var.environment}"
  cardinality = "MULTIPLE"
  associable_types = [
    "VirtualMachine"
  ]
}

resource "vsphere_tag" "vm_tags" {
  for_each    = toset(flatten([for vm in values(module.compute.vm_inventory) : vm.tags]))
  name        = each.value
  category_id = vsphere_tag_category.category.id
}

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/../../shared/inventory.tftpl", {
    vms_by_role = module.compute.vms_by_role
    environment = var.environment
  })
  filename = "${path.module}/../../../ansible/inventory/vsphere/hosts.ini"
}
