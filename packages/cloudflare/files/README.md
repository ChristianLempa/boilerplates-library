# Cloudflare

Cloudflare Tunnel connector deployment and Terraform resources for DNS, tunnels, and Access.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

The Compose file runs the tunnel connector. Select the Terraform resources you need; the Access application, policy, and data lookup files in `terraform/` belong together. Configure the Cloudflare provider and supply credentials outside the package.
