---
boilerplates: 2
slug: openwebui-compose
name: Open WebUI
description: Web-based interface for managing and interacting with local AI models (Ollama, etc.). Provides chat, model management, and multi-user support.
tags: [traefik, authentik]
icon: selfhst:open-webui
color: default
draft: false
---
# Open WebUI

Web-based interface for managing and interacting with local AI models (Ollama, etc.). Provides chat, model management, and multi-user support.

Outputs: [`deployment/`](deployment/).

1. Start Ollama separately and pull a model. The default `http://ollama:11434` requires an `ollama` host reachable from the WebUI container. Use a reachable server URL if the services do not share a Docker network.
2. Set the public WebUI URL to the address users will open. With Traefik, create the external network, attach the proxy and point the hostname at it. Otherwise the default address is `http://localhost:8080`.
3. For Authentik sign-in, register an OpenID Connect provider with the public URL followed by `/oauth/oidc/callback` as the redirect URI. Use that same URI, the provider's discovery URL and its public client ID in the configuration. Supply `OAUTH_CLIENT_SECRET` in the Compose environment; `OAUTH_CLIENT_ID` can override the configured ID.
4. Run `docker compose up -d` from the rendered `deployment/` directory. Open the public URL and create the first administrator account before allowing other users to register.
