resource "cloudflare_zero_trust_tunnel_cloudflared_config" "<< tf_zero_trust_tunnel_config_resource_name >>" {
  account_id = "<< tf_zero_trust_tunnel_config_account_id_value >>"
  tunnel_id  = "<< tunnel_id >>"

  config = {
    ingress = [
      {
        hostname = "<< ingress_hostname >>"
        service  = "<< ingress_service >>"
      },
      {
        service = "<< fallback_service >>"
      }
    ]
  }

}
