<## Terraform label used by the virtual machine and its companion resources. ##>
<% input resource_name | default("vm") %>
<## Name of the virtual machine to record in NetBox.
@example servername
##>
<% input vm_name %>
data "netbox_cluster" "<< resource_name >>_cluster" {
  <## Existing NetBox cluster to look up by name. ##>
  name = "<< cluster_name | default("clustername") >>"
}

<%- if site_name != "" %>
data "netbox_site" "<< resource_name >>_site" {
  <## Existing site name. Leave blank to skip site assignment. ##>
  name = "<< site_name | default("") >>"
}
<%- endif %>

<## Existing device name for host assignment. Leave blank to skip the lookup. ##>
<% input device_name | default("") %>
<%- if device_name != "" %>
data "netbox_devices" "<< resource_name >>_device_lookup" {
  limit = 1

  filter {
    name  = "name"
    value = "<< device_name >>"
  }
}
<%- endif %>

resource "netbox_virtual_machine" "<< resource_name >>" {
  name       = "<< vm_name >>"
  cluster_id = data.netbox_cluster.<< resource_name >>_cluster.id
<%- if site_name != "" %>
  site_id    = data.netbox_site.<< resource_name >>_site.id
<%- endif %>
  <% input status: ["active", "planned", "staged", "offline", "decommissioning"] | default("active") %>
  status     = "<< status >>"
<%- if device_name != "" %>
  device_id  = data.netbox_devices.<< resource_name >>_device_lookup.devices[0].device_id
<%- endif %>
<## @resources Record VM capacity in NetBox. ##>
<%- if resources.enabled | default(false) %>
  <## Virtual CPU count.
  @label vCPUs
  @unit vCPU
  ##>
  vcpus      = << resources.vcpus: range(1, 24, 1) | default(2) >>
  <## Memory assigned to the VM.
  @label Memory
  @unit MB
  ##>
  memory     = << resources.memory_mb: range(512, 24576, 512) | default(4096) >>
  <## Virtual disk capacity.
  @label Disk size
  @unit GB
  ##>
  disk       = << resources.disk_gb: range(10, 1000, 10) | default(50) >>
<%- endif %>
<%- if description_enabled | default(false) %>
  <## Notes to store with the VM record.
  @label VM description
  @multiline
  ##>
  comments   = << description_text | default("") | tojson >>
<%- endif %>

}

<## @ipam Create a VM interface and assign its primary IPv4 address. ##>
<%- if ipam.enabled | default(false) %>
resource "netbox_interface" "<< resource_name >>_interface" {
  name               = "<< ipam.interface_name | default("eth0") >>"
  virtual_machine_id = netbox_virtual_machine.<< resource_name >>.id
}

resource "netbox_ip_address" "<< resource_name >>_ip" {
  <## Primary IPv4 address with a CIDR prefix.
  @example 192.0.2.10/24
  ##>
  ip_address   = "<< ipam.primary_ip4 >>"
  status       = "active"
  <%- if ipam.dns_name != "" %>
  <## DNS name to associate with this IP address. Leave blank to omit it. ##>
  dns_name     = "<< ipam.dns_name | default("") >>"
  <%- endif %>
  interface_id = netbox_interface.<< resource_name >>_interface.id
  object_type  = "virtualization.vminterface"
}

resource "netbox_primary_ip" "<< resource_name >>_primary_ip" {
  ip_address_id      = netbox_ip_address.<< resource_name >>_ip.id
  virtual_machine_id = netbox_virtual_machine.<< resource_name >>.id
}
<%- endif %>
