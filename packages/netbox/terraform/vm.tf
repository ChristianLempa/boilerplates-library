<## Terraform label used by the virtual machine and its companion resources. ##>
<% input resource_name | default("vm") %>
<## Name of the virtual machine to record in NetBox.
@example servername
##>
<% input vm.name %>
data "netbox_cluster" "<< resource_name >>_cluster" {
  <## Existing NetBox cluster to look up by name. ##>
  name = "<< vm.cluster_name | default("clustername") >>"
}
<%- if vm.site_name != "" %>

data "netbox_site" "<< resource_name >>_site" {
  <## Existing site name. Leave blank to skip site assignment. ##>
  name = "<< vm.site_name | default("") >>"
}
<%- endif %>
<#-# Existing device name for host assignment. Leave blank to skip the lookup. ##>
<% input vm.device_name | default("") %>
<%- if vm.device_name != "" %>

data "netbox_devices" "<< resource_name >>_device_lookup" {
  limit = 1

  filter {
    name  = "name"
    value = "<< vm.device_name >>"
  }
}
<%- endif %>

resource "netbox_virtual_machine" "<< resource_name >>" {
  name       = "<< vm.name >>"
  cluster_id = data.netbox_cluster.<< resource_name >>_cluster.id
<%- if vm.site_name != "" %>
  site_id    = data.netbox_site.<< resource_name >>_site.id
<%- endif %>
  <% input vm.status: ["active", "planned", "staged", "offline", "decommissioning"] | default("active") %>
  status     = "<< vm.status >>"
<%- if vm.device_name != "" %>
  device_id  = data.netbox_devices.<< resource_name >>_device_lookup.devices[0].device_id
<%- endif %>
<#-# @resources Record VM capacity in NetBox. ##>
<%- if resources.enabled | default(false) %>
  <## Virtual CPU count.
  @unit vCPU
  ##>
  vcpus      = << int(resources.vcpus) | min(1) | max(24) | step(1) | default(2) >>
  <## Memory assigned to the VM.
  @label Memory
  @unit MB
  ##>
  memory     = << int(resources.memory_mb) | min(512) | max(24576) | step(512) | default(4096) >>
  <## Virtual disk capacity.
  @label Disk size
  @unit GB
  ##>
  disk       = << int(resources.disk_gb) | min(10) | max(1000) | step(10) | default(50) >>
<%- endif %>
<%- if vm.description_enabled | default(false) %>
  <## Notes to store with the VM record.
  @label VM description
  @multiline
  ##>
  comments   = << vm.description | default("") | tojson >>
<%- endif %>

}
<#-# @ipam Create a VM interface and assign its primary IPv4 address. ##>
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
