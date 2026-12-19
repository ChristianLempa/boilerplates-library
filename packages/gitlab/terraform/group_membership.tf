resource "gitlab_group_membership" "<< resource_name if resource_name != "" else "membership" >>" {
<## Numeric GitLab group ID. ##>
  group_id    = << int(groups.group_id) | default(123456) >>
<## Numeric GitLab user ID. ##>
  user_id     = << int(groups.user_id) | default(42) >>
<% input groups.access_level: ["guest", "reporter", "developer", "maintainer", "owner"] | default("developer") %>
  access_level = "<< groups.access_level >>"
<#-# Optional expiration date in YYYY-MM-DD format.
@example 2026-12-31
##>
<% input groups.expires_at | default("") %>
<%- if groups.expires_at != "" %>
  expires_at   = "<< groups.expires_at >>"
<%- endif %>

  skip_subresources_on_destroy = << bool(groups.skip_subresources_on_destroy) | default(false) >>
  unassign_issuables_on_destroy = << bool(groups.unassign_issuables_on_destroy) | default(false) >>
}
