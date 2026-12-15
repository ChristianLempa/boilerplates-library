<## @service_token Allow requests authenticated by an existing Cloudflare Access service token. ##>
<%- if service_token.enabled %>
resource "cloudflare_zero_trust_access_policy" "<< resource_name if resource_name != '' else 'ztna_app' >>_service_token" {
  account_id       = data.cloudflare_account.main.account_id
  name             = "<< service_token.policy_name | default("service_token_policy") >>"
  decision         = "non_identity"
  include          = [{
    service_token = {
      <## Reference the existing service token by its public ID, not its secret.
      @label Service token ID
      ##>
      token_id = "<< service_token.id | default("") >>"
    }
  }]
  session_duration = "<< access.session_duration >>"
}
<%- endif %>
<## @ip_policy Allow requests from the specified IP ranges. ##>
<%- if ip_policy.enabled %>
resource "cloudflare_zero_trust_access_policy" "<< resource_name if resource_name != '' else 'ztna_app' >>_ip" {
  account_id       = data.cloudflare_account.main.account_id
  name             = "<< ip_policy.name | default("ip_policy") >>"
  decision         = "non_identity"
  include          = [
    <## Replace IP_RANGE with comma-separated CIDR blocks.
    @example 192.0.2.0/24,198.51.100.0/24
    ##>
    for ip_range in split(",", "<< ip_policy.ranges | default("IP_RANGE") >>") : {
      ip = {
        ip = trimspace(ip_range)
      }
    }
  ]
  session_duration = "<< access.session_duration >>"
}
<%- endif %>
