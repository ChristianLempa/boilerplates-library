terraform {
  required_version = "<< terraform.required_version | default('>= 1.6.0') >>"

  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "<< terraform.proxmox_provider_version | default('3.0.2-rc07') >>"
    }
  }
}

provider "proxmox" {
  pm_api_url = var.proxmox_api_url


  pm_tls_insecure = var.proxmox_skip_tls_verify
}
