packer {
  required_plugins {
    proxmox = {
      version = ">= 1.1.3"
      source  = "github.com/hashicorp/proxmox"
    }
  }
}

variable "proxmox_api_url" {
  type    = string
  default = "<< proxmox_api_url >>"
}

variable "proxmox_api_token_id" {
  type    = string
  default = "<< proxmox_api_token_id >>"
}

variable "proxmox_api_token_secret" {
  type      = string
  sensitive = true
}

variable "ssh_username" {
  type    = string
  default = "<< opensuse_microos_admin_username | default('admin') >>"
}

variable "ssh_password" {
  type      = string
  sensitive = true
}

variable "http_interface" {
  type    = string
  default = "<< packer_http_interface if packer_http_interface != '' else 'en0' >>"
}
