# NetBird

Self-hosted NetBird deployment and Terraform resources for networks, groups, policy, and reverse proxy.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

Use the Terraform resources independently of the self-hosted deployment. Configure the NetBird provider separately. Lookups refer to objects that already exist; wire Terraform references yourself when creating related resources in one plan.
