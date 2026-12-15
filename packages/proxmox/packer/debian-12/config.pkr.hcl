packer {
  required_plugins {
    proxmox = {
      version = ">= 1.1.3"
      source  = "github.com/hashicorp/proxmox"
    }
  }
}

<## Packer endpoint shared by all image builds. Include the /api2/json suffix.
@label Packer API URL
##>
<% input url(packer.api_url) | default("https://proxmox.example.com:8006/api2/json") %>
variable "proxmox_api_url" {
  type    = string
  default = "<< packer.api_url >>"
}

<## Public identifier only. Supply the matching secret through Packer.
@label Packer API token ID
##>
variable "proxmox_api_token_id" {
  type    = string
  default = "<< packer.api_token_id | default('packer@pve!token') >>"
}

variable "proxmox_api_token_secret" {
  type      = string
  sensitive = true
}

variable "ssh_username" {
  type    = string
  default = "<< debian_12.admin_username | default('admin') >>"
}

variable "ssh_password" {
  type      = string
  sensitive = true
}

<## Interface on the Packer host serving installer files. Leave blank for automatic selection on Ubuntu 24.04 or en0 on other builds.
@label Packer HTTP interface
@example en0
##>
<% input network.packer_http_interface | default("") %>
variable "http_interface" {
  type    = string
  default = "<< network.packer_http_interface if network.packer_http_interface != '' else 'en0' >>"
}
