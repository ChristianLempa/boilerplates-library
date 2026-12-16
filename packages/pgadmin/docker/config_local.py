<% if traefik.enabled and auth.oidc_enabled -%>
import os
from pathlib import Path

<% endif -%>
MAIL_SERVER = None
ALLOW_SAVE_PASSWORD = False
<% if traefik.enabled -%>
ALLOWED_HOSTS = [<< traefik.hostname | tojson >>, "127.0.0.1"]
SESSION_COOKIE_SECURE = True
PROXY_X_FOR_COUNT = 1
PROXY_X_PROTO_COUNT = 1
PROXY_X_PORT_COUNT = 1
<% else -%>
PROXY_X_FOR_COUNT = 0
PROXY_X_PROTO_COUNT = 0
PROXY_X_PORT_COUNT = 0
<% endif -%>
<% if traefik.enabled and auth.oidc_enabled %>
if "PGADMIN_OIDC_CLIENT_SECRET_FILE" in os.environ:
    _secret = Path(os.environ["PGADMIN_OIDC_CLIENT_SECRET_FILE"]).read_text(encoding="utf-8").rstrip("\r\n")
else:
    _secret = os.environ["PGADMIN_OIDC_CLIENT_SECRET"]
if not _secret:
    raise ValueError("An OIDC client secret is required")

AUTHENTICATION_SOURCES = ["oauth2", "internal"]
<## @auth.oidc_auto_create_user Create an account on first login. Only enable if the provider restricts this client to authorized users. ##>
OAUTH2_AUTO_CREATE_USER = <% if auth.oidc_auto_create_user | default(false) %>True<% else %>False<% endif %>
OAUTH2_CONFIG = [{
    "OAUTH2_NAME": "oidc",
    "OAUTH2_DISPLAY_NAME": "OpenID Connect",
    <## @auth.oidc_client_id Public identifier of the confidential web client.
    @example pgadmin
    ##>
    "OAUTH2_CLIENT_ID": << auth.oidc_client_id | tojson >>,
    "OAUTH2_CLIENT_SECRET": _secret,
    <## @auth.oidc_discovery_url Full HTTPS discovery document URL, not just the issuer.
    @example https://login.example.org/.well-known/openid-configuration
    ##>
    "OAUTH2_SERVER_METADATA_URL": << url(auth.oidc_discovery_url) | pattern("^https://") | tojson >>,
    "OAUTH2_SCOPE": "openid email profile",
    "OAUTH2_USERNAME_CLAIM": "sub",
    "OAUTH2_CHALLENGE_METHOD": "S256",
    "OAUTH2_RESPONSE_TYPE": "code",
}]
<% endif -%>
