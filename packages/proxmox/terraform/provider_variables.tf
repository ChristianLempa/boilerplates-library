variable "proxmox_api_url" {
  description = "Proxmox API URL, including the /api2/json suffix."
  type        = string
  <## Include the /api2/json suffix.
  @label Terraform API URL
  @example https://proxmox.example.com:8006/api2/json
  ##>
  <% input url(terraform.proxmox_api_url) %>
  default     = "<< terraform.proxmox_api_url >>"
}


variable "proxmox_skip_tls_verify" {
  description = "Skip Proxmox TLS certificate verification. Use only for self-signed lab endpoints when a CA bundle is not available."
  type        = bool
  <## Disable Terraform's certificate verification only for self-signed lab endpoints without a CA bundle.
  @label Skip TLS verification
  ##>
  default     = << terraform.proxmox_skip_tls_verify | default(false) | lower >>
}
