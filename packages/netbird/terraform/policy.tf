<% input rule.protocol: ["tcp", "udp", "icmp", "all", "netbird-ssh"] | default("tcp") %>
<## Comma-separated names of existing posture checks for source peers.
@example Managed Devices,Minimum Version
@multiline
##>
<% input rule.source_posture_check_names | default("") %>
locals {
  policy_source_group_names = [
    <## Comma-separated existing source groups.
    @example Users,Developers
    @multiline
    ##>
    for name in split(",", << rule.source_group_names | tojson >>) : trimspace(name)
    if trimspace(name) != ""
  ]
  policy_destination_group_names = [
    <## Comma-separated existing destination groups.
    @example Services,Internal Apps
    @multiline
    ##>
    for name in split(",", << rule.destination_group_names | tojson >>) : trimspace(name)
    if trimspace(name) != ""
  ]
<%- if rule.source_posture_check_names != "" %>
  policy_source_posture_check_names = [
    for name in split(",", << rule.source_posture_check_names | tojson >>) : trimspace(name)
    if trimspace(name) != ""
  ]
<%- endif %>
<%- if rule.protocol == "netbird-ssh" %>
<#-# SSH authorization entries in group|user1,user2 format, separated by semicolons.
@example Admins|ubuntu;SRE|root,ec2-user
@multiline
##>
<% input rule.authorized_group_entries | default("") %>
<%- if rule.authorized_group_entries != "" %>
  policy_authorized_group_entries = [
    for entry in split(";", << rule.authorized_group_entries | tojson >>) : trimspace(entry)
    if trimspace(entry) != ""
  ]
  policy_authorized_group_map = {
    for entry in local.policy_authorized_group_entries :
    trimspace(split("|", entry)[0]) => [
      for username in split(",", split("|", entry)[1]) : trimspace(username)
      if trimspace(username) != ""
    ]
  }
<%- endif %>
<%- endif %>
  policy_group_names = distinct(concat(
    local.policy_source_group_names,
    local.policy_destination_group_names,
<%- if rule.protocol == "netbird-ssh" %>
<%- if rule.authorized_group_entries != "" %>
    keys(local.policy_authorized_group_map),
<%- endif %>
<%- endif %>
    []
  ))
}

data "netbird_group" "policy_groups" {
  for_each = toset(local.policy_group_names)
  name     = each.value
}
<%- if rule.source_posture_check_names != "" %>

data "netbird_posture_check" "source_posture_checks" {
  for_each = toset(local.policy_source_posture_check_names)
  name     = each.value
}
<%- endif %>

resource "netbird_policy" "<< resource_name if resource_name != "" else 'policy' >>" {
  name = "<< policy.name >>"
<%- if policy.description != "" %>
  <## Describe what the policy permits or denies.
  @multiline
  ##>
  description = << policy.description | default("") | tojson >>
<%- endif %>
  enabled = << policy.enabled | default(true) | lower >>
<%- if rule.source_posture_check_names != "" %>
  source_posture_checks = [for name in local.policy_source_posture_check_names : data.netbird_posture_check.source_posture_checks[name].id]
<%- endif %>

  rule {
    name          = "<< rule.name >>"
    action        = "<< rule.action: ["accept", "drop"] | default("accept") >>"
    <## Allow traffic in both directions between the selected groups. ##>
    bidirectional = << rule.bidirectional | default(true) | lower >>
    enabled       = << rule.enabled | default(true) | lower >>
    protocol      = "<< rule.protocol >>"
    sources       = [for name in local.policy_source_group_names : data.netbird_group.policy_groups[name].id]
    destinations  = [for name in local.policy_destination_group_names : data.netbird_group.policy_groups[name].id]
<%- if rule.description != "" %>
    <## Explain the traffic matched by this rule.
    @multiline
    ##>
    description   = << rule.description | default("") | tojson >>
<%- endif %>
<#-# Raw HCL port entries, without the enclosing brackets.
@example "443", "8443"
@multiline
##>
<% input rule.ports | default("") %>
<%- if rule.ports != "" %>
    ports         = [<< rule.ports >>]
<%- endif %>
<%- if rule.protocol == "netbird-ssh" %>
<%- if rule.authorized_group_entries != "" %>
    authorized_groups = {
      for group_name, users in local.policy_authorized_group_map :
      data.netbird_group.policy_groups[group_name].id => users
    }
<%- endif %>
<%- endif %>
  }
}
