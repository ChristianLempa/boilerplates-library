---
boilerplates:
  slug: ollama
  name: Ollama
  description: Local model serving with CPU or GPU acceleration, persistent models and optional authenticated Traefik routing.
  tags: [docker, ollama, ai, gpu, traefik]
  icon: simple-icons:ollama
  color: default
  draft: true
---
# Ollama

The [Compose service](docker/compose.yaml) starts a local inference server, not a chat UI. [Ollama does not authenticate its local API](https://docs.ollama.com/api/authentication). Even an OpenAI client that requires an API key cannot secure this endpoint by sending one. Cloud features are off by default; this does not block model downloads.

## Choose one access path

- **Host only (default):** use `http://127.0.0.1:11434` or the selected host port. Use `/v1` for [OpenAI-compatible clients](https://docs.ollama.com/api/openai-compatibility).
- **Trusted containers:** select an existing private network, for example `ai`, instead of publishing a port. Attach LiteLLM or another trusted client to it and use `http://ollama:11434` with the default service name. Anyone on that network can also pull and delete models.
- **Traefik:** use an existing, dedicated network shared **only** by this service and Traefik. Configure DNS, a TLS entrypoint, a certificate or resolver, and an existing [authentication middleware](https://doc.traefik.io/traefik/reference/routing-configuration/http/middlewares/forwardauth/) suitable for API clients. A middleware name alone does not establish authentication. Confirm an anonymous request to `/api/tags` is denied, then verify an authenticated request. The router allows specific inference and discovery paths, not model management. Direct network access bypasses these checks. CORS is not authentication.

## Start and load a model

Choose a [Docker backend](https://docs.ollama.com/docker) supported by the host. NVIDIA requires its Container Toolkit; ROCm requires compatible AMD hardware on Linux with `/dev/kfd` and `/dev/dri`. Vulkan uses `/dev/dri`. Use CPU for Docker Desktop on macOS. Leave space for model weights and protect the data directory, which also holds local identity files.

From `docker/`, run the following with the default service name. Replace the example model with one that fits your hardware. The health check lists available models; it does not download one or test inference.

```sh
docker compose up -d
docker compose exec ollama ollama pull llama3.2:1b
docker compose exec ollama ollama run llama3.2:1b 'What is a container?'
docker compose exec ollama ollama ps
```

Check the processor column for GPU use. Increasing the [context length or parallelism](https://docs.ollama.com/faq) increases memory use. If you also serve embeddings, consider raising the loaded model limit to avoid swapping models between requests.
