<## Shared Terraform label for the Access application, DNS record and tunnel configuration. Leave blank for individual labels. ##>
<% input resource_name | default("") %>
<% input service_token.enabled | default(false) %>
<% input ip_policy.enabled | default(false) %>
resource "cloudflare_zero_trust_access_application" "<< resource_name if resource_name != '' else 'ztna_app' >>" {
  zone_id          = data.cloudflare_zone.main.zone_id
  name             = "<< access.app_name | default("application") >>"
  <## Public hostname protected by Access.
  @example app.home.arpa
  ##>
  domain           = "<< access.domain >>"
  type             = "self_hosted"
  <## Duration of an Access session, such as 15m, 1h or 24h. ##>
  session_duration = "<< access.session_duration | default("15m") >>"
  policies         = [
<%- if service_token.enabled %>
    {
      id = cloudflare_zero_trust_access_policy.<< resource_name if resource_name != '' else 'ztna_app' >>_service_token.id
    },
<%- endif %>
<%- if ip_policy.enabled %>
    {
      id = cloudflare_zero_trust_access_policy.<< resource_name if resource_name != '' else 'ztna_app' >>_ip.id
    },
<%- endif %>
  ]
}
