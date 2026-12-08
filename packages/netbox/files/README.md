# NetBox

NetBox deployment and Terraform configuration for recording a virtual machine in NetBox.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

Choose Compose or Helm. The Terraform file records a VM in an existing NetBox instance; it does not provision a hypervisor guest. Configure the NetBox provider separately.
