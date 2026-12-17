---
boilerplates:
  slug: litellm
  name: LiteLLM
  description: Serve local Ollama and hosted models through one OpenAI-compatible API, with optional PostgreSQL-backed virtual keys and an Admin UI.
  tags: [ai, docker, traefik, database]
  icon: selfhst:litellm-light
  color: blue
  draft: true
---
# LiteLLM

Use [Docker Compose](docker/compose.yaml) with [config.yaml](docker/config.yaml) beside it. The [LiteLLM image](https://docs.litellm.ai/docs/proxy/docker_quick_start) runs as UID/GID `65532:65532`; let it read the config, not write it. The proxy does not run or download models.

## Choose upstream models

- **`provider=ollama` (default):** Use an existing private Docker network `ai`. In the Ollama package set `network.external=true`, `network.name=ai` and `service_name=ollama`. Pull `llama3.2:3b` on that server first. Only attach trusted services: anyone on this network can reach [Ollama](https://docs.litellm.ai/docs/providers/ollama) directly at `http://ollama:11434`, bypassing gateway authentication. For a separate server, clear `ollama.network` and set `ollama.api_base` to a reachable server root. For host access use `http://host.docker.internal:11434`; on Linux the host service must accept traffic from Docker, not just loopback.
- **`provider=openai`:** Set `openai.api_base` to the trusted [OpenAI-compatible](https://docs.litellm.ai/docs/providers/openai_compatible) HTTPS API root, usually ending in `/v1`, and `openai.chat_model` to the provider's model ID. By default this sends prompts to OpenAI's `gpt-5.4-mini` and can incur charges.
- **`provider=both`:** Clients select `local-chat` or `hosted-chat` by default. Give every route a distinct alias: [LiteLLM can load-balance identical names](https://docs.litellm.ai/docs/proxy/configs), including models added in the UI. Reusing an alias could send local prompts to a hosted model.

For `/v1/embeddings`, set `ollama.embedding_model` (for example `nomic-embed-text`, pulled first) or `openai.embedding_model` (for example `text-embedding-3-small`). The default aliases are `local-embed` and `hosted-embed`. Match the output dimension to your vector store.

## Supply secrets at deployment

Inject these through the Compose environment, not template inputs. Use independent random values, protect Docker access and avoid printing the resolved configuration.

| When | Required environment variables |
| --- | --- |
| Always | `LITELLM_MASTER_KEY`: stable, high-entropy `sk-` key with full administrative access. |
| Hosted models | `LITELLM_PROVIDER_API_KEY`: upstream provider credential, never a gateway client key. |
| Either PostgreSQL mode | `LITELLM_SALT_KEY`: stable encryption key. Back it up separately; [changing it without migration](https://docs.litellm.ai/docs/proxy/master_key_rotations) breaks access to stored credentials. |
| `database.mode=bundled` (default) | `POSTGRES_PASSWORD` for PostgreSQL administration and a different `LITELLM_DATABASE_PASSWORD` for the application. |
| `database.mode=external` | `LITELLM_DATABASE_URL`: full PostgreSQL connection URI with encoded credentials and appropriate TLS settings. Use a dedicated database and a role allowed to migrate its schema. |
| Database and `auth.bootstrap_enabled=true` (default) | `LITELLM_UI_PASSWORD`: temporary password for the `admin` login, independent of the master key. |
| `auth.oidc_enabled=true` | `LITELLM_OIDC_CLIENT_SECRET`: secret for your confidential OIDC app. |

Bundled [PostgreSQL](https://hub.docker.com/_/postgres) runs on an internal network. Keep [init.sql](docker/init.sql) readable by PostgreSQL: it creates a non-superuser database owner **only on first initialization**. Changing environment values later does not rotate passwords. Keep the Compose project name stable to reuse the named volume, or use `storage.mode=bind` with an empty, writable `storage.data_path` for a new cluster. Back up the database before [schema upgrades](https://docs.litellm.ai/docs/proxy/database_migrations).

Choose `database.mode=none` only for private testing. The UI, virtual keys and spend tracking are unavailable. Requests require the unrestricted master key; do not share it with applications or other users.

## Start and secure the gateway

From the generated package root, run:

```sh
docker compose -f docker/compose.yaml config --quiet
docker compose -f docker/compose.yaml up -d --wait
curl -fsS http://127.0.0.1:4000/health/readiness
```

Adjust the loopback port for `network.http_port`. With `traefik.enabled=true`, use `https://` and your `traefik.hostname` instead. Set up DNS, a certificate or resolver, the TLS entrypoint and the existing Traefik network first. The router exposes **both the API and administration paths** and publishes no host port. Restrict access to trusted clients. Preserve the `Authorization` header and avoid response buffering or short timeouts for streaming. Only trust Traefik's own addresses in `traefik.trusted_proxy_ranges` for sign-in limits.

1. With PostgreSQL, open the [Admin UI](https://docs.litellm.ai/docs/proxy/ui) at `/ui`. Log in as `admin` with `LITELLM_UI_PASSWORD`. Invite a named `proxy_admin` under **Internal Users** and verify their login. Then regenerate with `auth.bootstrap_enabled=false`, remove the bootstrap password and recreate the proxy.
2. For optional [OIDC](https://docs.litellm.ai/docs/proxy/admin_ui_sso), enable Traefik and PostgreSQL. Register `https://<your-host>/sso/callback`, provide the client ID and the provider's HTTPS authorization, token and UserInfo endpoints. Use PKCE and `openid profile email` with stable `sub` and verified email claims. Restrict app assignments and [grant admin roles](https://docs.litellm.ai/docs/proxy/access_management/sso_permissions) deliberately; the UI admits admins and admin viewers only. Keep a tested database admin at `/fallback/login`. OIDC is for UI sign-in, not API authorization. Upstream allows up to five SSO users free; more require an [enterprise license](https://github.com/BerriAI/litellm/blob/v1.113.5/LICENSE).
3. Create a separate [virtual key](https://docs.litellm.ai/docs/proxy/virtual_keys) for each application under **Virtual Keys**. Restrict its models and budget, store it securely and set the client's OpenAI base URL to the gateway origin plus `/v1`.

## Verify inference

[Readiness](https://docs.litellm.ai/docs/proxy/health) checks the gateway and configured database, not the models. For a real streaming request, supply a restricted virtual key as `LITELLM_API_KEY` in your client environment, disable shell tracing, and adjust the origin and alias below. Hosted requests may cost money.

```sh
printf 'Authorization: Bearer %s\n' "${LITELLM_API_KEY:?Set LITELLM_API_KEY}" |
  curl -fsSN -H @- -H 'Content-Type: application/json' \
    http://127.0.0.1:4000/v1/chat/completions \
    -d '{"model":"local-chat","stream":true,"messages":[{"role":"user","content":"Say hello"}]}'
```

Expect incremental `data:` events. After editing the mounted model configuration, recreate the proxy to load the new routes.
