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
  default = "<< packer.api_url >>"
}

variable "proxmox_api_token_id" {
  type    = string
  default = "<< packer.api_token_id >>"
}

variable "proxmox_api_token_secret" {
  type      = string
  sensitive = true
}

variable "ssh_username" {
  type    = string
  default = << ubuntu_24_04_lts.admin_username | default('admin') | replace('${', '$${') | replace('%{', '%%{') | tojson >>
}

variable "ssh_password" {
  type      = string
  sensitive = true
}
<%- if network.packer_http_interface != "" %>

variable "http_interface" {
  type    = string
  default = "<< network.packer_http_interface >>"
}
<%- endif %>


variable "admin_password_hash" {
  type      = string
  sensitive = true
}
