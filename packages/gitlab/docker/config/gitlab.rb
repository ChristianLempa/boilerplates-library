# GitLab Configuration
<## Public GitLab URL, including any nonstandard port, without a trailing slash. ##>
external_url '<< url(public_url) | default("http://localhost") >>'

# Initial root user configuration (only used on first initialization)
gitlab_rails['initial_root_password'] = ENV.fetch('GITLAB_ROOT_PASSWORD')
<## Email address for the initial GitLab administrator.
@example admin@home.arpa
##>
gitlab_rails['initial_root_email'] = '<< email(admin_email) >>'

# GitLab Shell SSH settings
gitlab_rails['gitlab_shell_ssh_port'] = << network.ssh_port >>

# Let's Encrypt and built-in TLS settings are currently not supported by the template
# as we are using Traefik as a reverse proxy
letsencrypt['enable'] = false
nginx['listen_port']  = 80
nginx['listen_https'] = false
<%- if traefik.enabled and traefik.tls_enabled %>

# Traefik settings, to redirect http to https
nginx['redirect_http_to_https'] = true
<%- endif %>
<#-# @registry Host the GitLab Container Registry on this instance. ##>
<%- if registry.enabled | default(false) %>

# Container Registry settings
<## Registry URL used by container clients, including the published port if needed. ##>
registry_external_url '<< url(registry.external_url) | default("http://localhost:5000") >>'
gitlab_rails['registry_enabled']  = true
registry_nginx['listen_https']    = false
registry_nginx['listen_port']     = 5000
<%- endif %>
<#-# @auth
@label Authentication
##>
<## @auth.oidc_enabled Sign in to GitLab through an Authentik OpenID Connect provider. ##>
<%- if auth.oidc_enabled | default(false) %>

<## Base URL of the Authentik instance without a trailing slash. ##>
<% input url(auth.oidc_provider_url) | default("https://auth.home.arpa") %>
<## Authentik application slug used in the OpenID issuer URL. ##>
<% input auth.oidc_application_slug | default("gitlab") %>
# Authentik SSO settings
gitlab_rails['omniauth_auto_link_user'] = ['openid_connect']
gitlab_rails['omniauth_providers'] = [
  {
    name: "openid_connect",
    label: "Authentik",
    icon: "https://avatars.githubusercontent.com/u/82976448?s=200&v=4",
    args: {
      name: "openid_connect",
      scope: ["openid","profile","email"],
      response_type: "code",
      issuer: "<< auth.oidc_provider_url >>/application/o/<< auth.oidc_application_slug >>/",
      discovery: true,
      client_auth_method: "query",
      uid_field: "email",
      send_scope_to_token_endpoint: "false",
      pkce: true,
      client_options: {
        <## Public OAuth client identifier from the Authentik provider. ##>
        identifier: "<< auth.oidc_client_id | default("") >>",
        secret: ENV.fetch('GITLAB_OIDC_CLIENT_SECRET'),
        redirect_uri: "<< public_url >>/users/auth/openid_connect/callback"
      }
    }
  }
]
<%- endif %>
<#-# @email Send outbound GitLab notifications over SMTP. ##>
<%- if email.enabled | default(false) %>

# SMTP settings
gitlab_rails['smtp_enable']           = true
<## SMTP server hostname.
@example smtp.home.arpa
##>
gitlab_rails['smtp_address']          = "<< email.host | default("") >>"
gitlab_rails['smtp_port']             = << int(email.port) | min(1) | max(65535) | default(587) >>
<## Login name used by GitLab to send mail.
@example user@example.com
##>
gitlab_rails['smtp_user_name']        = "<< email.username | default("") >>"
gitlab_rails['smtp_password']         = ENV.fetch('GITLAB_SMTP_PASSWORD')
gitlab_rails['smtp_authentication']   = "login"
<## Use STARTTLS, implicit TLS (tls), or an unencrypted connection (none). ##>
<% input email.encryption: ["none", "starttls", "tls"] | default("starttls") %>
gitlab_rails['smtp_ssl']              = << (email.encryption == 'tls') | lower >>
gitlab_rails['smtp_enable_starttls_auto'] = << (email.encryption == 'starttls') | lower >>
<## Sender and reply-to address for notifications.
@example noreply@example.com
##>
gitlab_rails['gitlab_email_from']     = '<< email.from_address | default("") >>'
gitlab_rails['gitlab_email_reply_to'] = '<< email.from_address >>'
<%- endif %>
<#-# The homelab preset reduces memory and concurrency for lightly used instances. ##>
<% input resources.preset: ["homelab", "default"] | default("homelab") %>
<%- if resources.preset == 'homelab' %>

# Performance optimizations for homelab/low-resource environments
# NOTE: These settings reduce resource usage but may impact performance under high load
postgresql['shared_buffers'] = "256MB"
sidekiq['max_concurrency'] = 4
sidekiq['concurrency'] = 1
puma['worker_timeout'] = 120
puma['worker_processes'] = 1
<%- endif %>

# Prometheus monitoring
prometheus_monitoring['enable'] = << metrics.enabled | default(false) | lower >>

# Default UI settings
<## Default GitLab UI theme ID (2 for dark mode). ##>
gitlab_rails['gitlab_default_theme'] = << ui.default_theme | default(2) >>
<## Default GitLab color mode ID (2 for dark mode). ##>
gitlab_rails['gitlab_default_color_mode'] = << ui.default_color_mode | default(2) >>

# Product usage data
<## Disable product usage metrics uploads to GitLab. ##>
<% input telemetry.disable_usage_data | default(true) %>
gitlab_rails['initial_gitlab_product_usage_data'] = << (not telemetry.disable_usage_data) | lower >>
