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
  default = "admin"
}

variable "ssh_password" {
  type      = string
  sensitive = true
}
<%- if ubuntu_24_04_lts_http_interface %>

variable "http_interface" {
  type    = string
  default = "<< ubuntu_24_04_lts_http_interface >>"
}
<%- endif %>


variable "admin_password_hash" {
  type      = string
  sensitive = true
}
