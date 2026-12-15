<% input domain_mode: ["free", "custom"] | default("free") %>
<%- if domain_mode == "free" %>
data "netbird_reverse_proxy_domain" "free" {
  type = "free"
}

<%- endif %>
<%- if domain_mode == "custom" %>
data "netbird_reverse_proxy_domain" "custom" {
  <## A custom domain already validated by NetBird.
  @example app.example.com
  ##>
  domain    = "<< custom_domain >>"
  validated = true
}

<%- endif %>
<## Use a peer or infer the target type from an existing network resource's address. ##>
<% input target_type: ["peer", "network_resource"] | default("peer") %>
<%- if target_type == "peer" %>
data "netbird_peer" "target_peer" {
  <## Existing backend peer.
  @example web-app
  ##>
  name = "<< target_peer_name >>"
}

<%- endif %>
<%- if target_type == "network_resource" %>
data "netbird_network" "target_network" {
  <## Existing network that contains the backend resource. ##>
  name = "<< target_network_name >>"
}

data "netbird_network_resource" "target_resource" {
  network_id = data.netbird_network.target_network.id
  name       = "<< target_resource_name >>"
}

locals {
  reverse_proxy_target_resource_address = data.netbird_network_resource.target_resource.address
  reverse_proxy_target_resource_type = (
    can(cidrhost(local.reverse_proxy_target_resource_address, 0)) ? "subnet" :
    length(regexall(":", local.reverse_proxy_target_resource_address)) > 0 ? "host" :
    length(regexall("[A-Za-z*]", local.reverse_proxy_target_resource_address)) > 0 ? "domain" :
    "host"
  )
}

<%- endif %>
<## Authentication for the public service. Supply passwords and PINs through Terraform. ##>
<% input auth_mode: ["link", "none", "password", "pin", "bearer"] | default("link") %>
<%- if auth_mode == "bearer" %>
<## Comma-separated existing groups allowed to use bearer authentication.
@example SRE,Incident Response
@multiline
##>
<% input bearer_distribution_group_names | default("") %>
<%- if bearer_distribution_group_names != "" %>
locals {
  reverse_proxy_bearer_group_names = [
    for name in split(",", << bearer_distribution_group_names | tojson >>) : trimspace(name)
    if trimspace(name) != ""
  ]
}

data "netbird_group" "bearer_distribution_groups" {
  for_each = toset(local.reverse_proxy_bearer_group_names)
  name     = each.value
}

<%- endif %>
<%- endif %>
resource "netbird_reverse_proxy_service" "<< resource_name if resource_name != "" else 'reverse_proxy_service' >>" {
  name = "<< service_name >>"
<%- if domain_mode == "free" %>
  domain = data.netbird_reverse_proxy_domain.free.domain
<%- endif %>
<%- if domain_mode == "custom" %>
  domain = data.netbird_reverse_proxy_domain.custom.domain
<%- endif %>
  enabled           = << service_enabled | default(true) | lower >>
  <## Forward the client's original Host header to the backend. ##>
  pass_host_header  = << pass_host_header | default(false) | lower >>
  <## Rewrite backend redirects to use the public service domain. ##>
  rewrite_redirects = << rewrite_redirects | default(false) | lower >>

  targets = [{
<%- if target_type == "peer" %>
    target_id   = data.netbird_peer.target_peer.id
    target_type = "peer"
<%- endif %>
<%- if target_type == "network_resource" %>
    target_id   = data.netbird_network_resource.target_resource.id
    target_type = local.reverse_proxy_target_resource_type
<%- endif %>
    port        = << target_port | default(8080) >>
    protocol    = "<< target_protocol: ["http", "https"] | default("http") >>"
    enabled     = << target_enabled | default(true) | lower >>
<## Backend IP or domain override. For a subnet, specify a host IP inside the CIDR.
@example 10.20.30.40
##>
<% input target_host | default("") %>
<%- if target_host != "" %>
    host        = "<< target_host >>"
<%- endif %>
<%- if target_host == "" and target_type == "network_resource" %>
    host        = local.reverse_proxy_target_resource_type == "subnet" ? split("/", local.reverse_proxy_target_resource_address)[0] : null
<%- endif %>
<%- if target_path != "" %>
    <## URL path prefix for the backend target. ##>
    path        = "<< target_path | default("") >>"
<%- endif %>
  }]

  auth = {
<%- if auth_mode == "link" %>
    link_auth = {
      enabled = true
    }
<%- endif %>
<%- if auth_mode == "password" %>
    password_auth = {
      enabled  = true
      password = var.auth_password
    }
<%- endif %>
<%- if auth_mode == "pin" %>
    pin_auth = {
      enabled = true
      pin     = var.auth_pin
    }
<%- endif %>
<%- if auth_mode == "bearer" %>
    bearer_auth = {
      enabled = true
<%- if bearer_distribution_group_names != "" %>
      distribution_groups = [for name in local.reverse_proxy_bearer_group_names : data.netbird_group.bearer_distribution_groups[name].id]
<%- endif %>
    }
<%- endif %>
  }
}

<%- if auth_mode == "password" %>
variable "auth_password" {
  type      = string
  sensitive = true
}
<%- endif %>

<%- if auth_mode == "pin" %>
variable "auth_pin" {
  type      = string
  sensitive = true
}
<%- endif %>
