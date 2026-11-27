# Builds a Truobox 1-Click image on Proxmox VE by cloning a cloud-init base template.
#
#   packer init packer/
#   packer build -var app=n8n packer/
#
# Connection settings come from PKR_VAR_* environment variables; nothing about the
# infrastructure is stored in this repository. See DEVELOPER-GUIDE.md.

packer {
  required_plugins {
    proxmox = {
      version = ">= 1.2.0"
      source  = "github.com/hashicorp/proxmox"
    }
  }
}

variable "app" {
  type        = string
  description = "Folder under apps/ to build (n8n, wordpress, ...)."
}

variable "lang" {
  type        = string
  default     = "en"
  description = "Language of the messages and MOTD on the server: en or es."
  validation {
    condition     = contains(["en", "es"], var.lang)
    error_message = "The lang variable must be en or es."
  }
}

variable "proxmox_url" {
  type        = string
  description = "API URL, e.g. https://pve.example.com:8006/api2/json"
}

variable "proxmox_token_id" {
  type        = string
  description = "API token id, e.g. packer@pve!build"
}

variable "proxmox_token_secret" {
  type      = string
  sensitive = true
}

variable "proxmox_node" {
  type = string
}

variable "proxmox_insecure_tls" {
  type    = bool
  default = false
}

variable "base_template" {
  type        = string
  description = "Name of the cloud-init base template to clone (Ubuntu 24.04 or Debian 12)."
}

variable "storage_pool" {
  type    = string
  default = "local-zfs"
}

variable "bridge" {
  type    = string
  default = "vmbr0"
}

variable "ssh_private_key_file" {
  type        = string
  description = "Key whose public part the base template accepts for root."
}

locals {
  repo        = abspath("${path.root}/..")
  app         = jsondecode(file("${local.repo}/apps/${var.app}/app.json"))
  app_root    = "${local.repo}/apps/${var.app}"
  common      = "${local.repo}/common"
  timestamp   = formatdate("YYYYMMDD-hhmm", timestamp())
  app_scripts = [for s in sort(fileset("${local.app_root}/scripts", "*.sh")) : "${local.app_root}/scripts/${s}"]
  # Build at least at the app's minimum size so heavy apps (Supabase, Coolify) can pull their images.
  build_memory = max(2048, local.app.minRamMB)
}

source "proxmox-clone" "app" {
  proxmox_url              = var.proxmox_url
  username                 = var.proxmox_token_id
  token                    = var.proxmox_token_secret
  insecure_skip_tls_verify = var.proxmox_insecure_tls
  node                     = var.proxmox_node

  clone_vm             = var.base_template
  full_clone           = true
  vm_name              = "build-${var.app}-${local.timestamp}"
  template_name        = "truobox-${var.app}-${local.timestamp}"
  template_description = "Truobox 1-Click ${local.app.name} (${local.app.version}), built ${local.timestamp}"

  cores           = 2
  memory          = local.build_memory
  os              = "l26"
  qemu_agent      = true
  scsi_controller = "virtio-scsi-single"

  network_adapters {
    model  = "virtio"
    bridge = var.bridge
  }

  cloud_init              = true
  cloud_init_storage_pool = var.storage_pool

  ssh_username         = "root"
  ssh_private_key_file = var.ssh_private_key_file
  ssh_timeout          = "15m"
}

build {
  name    = "truobox-1-click"
  sources = ["source.proxmox-clone.app"]

  provisioner "shell" {
    inline = ["cloud-init status --wait || true", "mkdir -p /var/lib/truobox /etc/truobox", "echo ${var.lang} > /etc/truobox/lang"]
  }

  # Shared library, helper commands and Truobox MOTD header.
  provisioner "file" {
    source      = "${local.common}/files/"
    destination = "/"
  }

  # App files: compose projects, MOTD, first-boot script, systemd units.
  provisioner "file" {
    source      = "${local.app_root}/files/"
    destination = "/"
  }

  provisioner "shell" {
    environment_vars = ["DEBIAN_FRONTEND=noninteractive", "LC_ALL=C.UTF-8"]
    inline = [
      "chmod +x /usr/local/bin/truobox-* /etc/update-motd.d/* /var/lib/cloud/scripts/per-instance/* 2>/dev/null || true",
      "apt-get -qq update",
      "apt-get -qqy -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' full-upgrade",
      "apt-get -qqy install curl ca-certificates openssl git jq ufw",
    ]
  }

  provisioner "shell" {
    environment_vars = [
      "TRUOBOX_MODE=image",
      "TRUOBOX_LANG=${var.lang}",
      "DEBIAN_FRONTEND=noninteractive",
      "LC_ALL=C.UTF-8",
      "application_name=${local.app.name}",
      "application_version=${local.app.version}",
    ]
    scripts = concat(
      [for s in local.app.commonScripts : "${local.common}/scripts/${s}"],
      ["${local.common}/scripts/014-ufw.sh"],
      local.app_scripts,
      [
        "${local.common}/scripts/018-force-ssh-logout.sh",
        "${local.common}/scripts/020-application-tag.sh",
        "${local.common}/scripts/900-cleanup.sh",
      ],
    )
  }
}
