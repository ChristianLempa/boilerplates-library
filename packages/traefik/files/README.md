# Traefik

Traefik deployment variants and Kubernetes route and middleware examples.

Outputs: [`deployment/`](deployment/), [`kubernetes/`](kubernetes/).

Choose Compose, Swarm, or Helm to install Traefik. Apply individual Kubernetes examples only after installing the Traefik CRDs. The generic middleware example and dedicated examples are alternatives.

`deployment/whoami.compose.yaml` is a separate smoke-test app. Connect it to the same external Docker network as Traefik and use entrypoint and resolver names that exist on your proxy.
