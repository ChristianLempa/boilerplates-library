---
boilerplates:
  slug: mem0
  name: Mem0
  description: Self-host the Mem0 REST API with authenticated access, PostgreSQL and OpenAI-compatible models.
  tags: [docker, ai, postgres, traefik]
  icon: lucide:brain-circuit
  color: violet
  draft: true
---
# Mem0

Run the [Mem0 OSS server](https://github.com/mem0ai/mem0/tree/v2.2.1/server), not the hosted Platform API. Keep the rendered `docker/` files together and run the commands below from that directory. You need Docker Compose v2, Git and access to a chat model and an embedding model.

## Build the local images

The [published API image](https://hub.docker.com/r/mem0/mem0-api-server/tags) has no matching release tag. Build from the pinned upstream source on the Docker host. Compose uses only these local Mem0 images. The extra pins select the matching Python SDK and HTTP client for the first-run registration check.

```sh
(
  set -e
  src=$(mktemp -d)
  git clone --depth 1 --branch v2.2.1 https://github.com/mem0ai/mem0.git "$src"
  test "$(git -C "$src" rev-parse HEAD)" = 94c3fe9f238f3dbf29c9ce98643bd71eb13077cd
  printf '\nmem0ai==2.2.1\nhttpx==0.28.1\n' | tee -a "$src/server/requirements.txt"
  docker build -t mem0-api-server:2.2.1 "$src/server"
<%- if dashboard.enabled %>
  docker build -t mem0-dashboard:2.2.1 "$src/server/dashboard"
<%- endif %>
)
```

## Prepare the deployment

- Supply `JWT_SECRET` (a long random signing key), `MEM0_DATABASE_PASSWORD` and `OPENAI_API_KEY` through the Compose environment. Use a URL-safe application database password, such as a random hex string: the [server](https://github.com/mem0ai/mem0/blob/v2.2.1/server/db.py) inserts it directly into a connection URL.
- Both models receive data via the configured OpenAI-compatible base URL, which defaults to OpenAI. For LiteLLM, point it at the proxy's `/v1`, select the two model aliases and supply a [virtual key](https://docs.litellm.ai/docs/proxy/virtual_keys) scoped to those models, not the master key. For [local Ollama](https://docs.ollama.com/api/openai-compatibility), use a reachable `/v1` endpoint and installed models. The client still needs a nonempty key; local Ollama ignores it. Never send a real cloud key there.
<%- if database.external %>
- Prepare two databases on the same PostgreSQL server. Install the `vector` extension in the vector database and give the configured role permission to create tables and indexes there and run migrations in the application database. By default both connections [verify the hostname](https://www.postgresql.org/docs/17/libpq-ssl.html) against the system CAs. `require` encrypts without checking the hostname; use `disable` only on a trusted link.
<%- else %>
- Supply a separate `POSTGRES_PASSWORD` for the PostgreSQL administrator. On empty storage, `init-db.sql` creates a non-superuser application role, enables pgvector in `mem0` and creates `mem0_app` for users, API keys, settings and request logs. Changing the environment later does not rotate passwords.
<%- endif %>
<%- if traefik.enabled %>
- Connect Traefik to the external network, configure DNS and a trusted certificate for `<< traefik.hostname >>`, and restrict access to trusted clients. The API has no published host port. `/docs` and setup status remain public to clients that can reach the router.
<%- endif %>

## Claim the first account and start

For a new installation, export `MEM0_ADMIN_EMAIL` and `MEM0_ADMIN_PASSWORD` in your shell for the one-off command only. Use a valid email address and a strong password of at least eight characters. `serve.py` runs migrations and calls [first-admin registration](https://github.com/mem0ai/mem0/blob/v2.2.1/server/routers/auth.py) without listening on a socket. The normal server refuses to listen until registration is closed. Skip bootstrap for an existing account.

```sh
docker compose run --rm -e MEM0_ADMIN_EMAIL -e MEM0_ADMIN_PASSWORD << service_name >> bootstrap
unset MEM0_ADMIN_EMAIL MEM0_ADMIN_PASSWORD
docker compose up -d --wait
<%- if traefik.enabled %>
api=https://<< traefik.hostname >>
<%- else %>
api=http://127.0.0.1:<< network.http_port >>
<%- endif %>
curl -fsS "$api/auth/setup-status"
```

Wait for `needsSetup` to be `false`. A request to `/memories` without credentials should return `401`.
<%- if dashboard.enabled %>

Open `http://127.0.0.1:<< dashboard.http_port >>` on the Docker host, sign in and create a key under **API Keys**. The dashboard stays on loopback; the browser must also reach the API. For remote use, forward the loopback ports over SSH without changing their numbers.
<%- else %>

Open `/docs` at the API address. Call `POST /auth/login` with your email and password, authorize with the returned access token as a bearer token, then call `POST /api-keys` with `{"label":"assistant"}`.
<%- endif %>

Save the returned key immediately. It is shown only once. Use it as `X-API-Key`, not as a provider key. The [OSS endpoints](https://docs.mem0.ai/open-source/features/rest-api) have no `/v1` prefix.

Check the embedding size **before listing or writing memories**, including through the dashboard. [pgvector defaults to 1536 dimensions](https://github.com/mem0ai/mem0/blob/v2.2.1/mem0/configs/vector_stores/pgvector.py). For a 768-dimensional model, for example, sign in through `/docs` and use the authenticated `POST /configure` endpoint with `{"vector_store":{"config":{"embedding_model_dims":768}}}` before the collection exists. Settings persist and override defaults. Changing embedding models later requires re-embedding the data.

To test both models, supply the new key as `MEM0_API_KEY` in your shell and submit a sample memory:

```sh
printf 'X-API-Key: %s\n' "$MEM0_API_KEY" | curl -fsS -H @- -H 'Content-Type: application/json' \
  -d '{"user_id":"demo","messages":[{"role":"user","content":"I prefer tea to coffee."}]}' "$api/memories"
```

Back up both PostgreSQL databases and the SQLite history under `/app/history`. Keep admin keys private: a `user_id` is a memory filter, not an access boundary.
