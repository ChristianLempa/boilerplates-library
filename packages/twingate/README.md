---
boilerplates: 2
slug: twingate-connector-compose
name: Twingate
description: Lightweight agent that establishes secure zero-trust connections between your private network and the Twingate service, allowing authorized users to access internal resources without a VPN.
tags: []
icon: selfhst:twingate
color: cyan
draft: true
---
# Twingate

Lightweight agent that establishes secure zero-trust connections between your private network and the Twingate service, allowing authorized users to access internal resources without a VPN.

Outputs: [`deployment/`](deployment/), [`kubernetes/`](kubernetes/).

Choose Compose, Swarm, or Kubernetes. The Kubernetes resource requires the Twingate Operator and its CRD. Supply connector credentials through the mechanism referenced by your deployment.

## Docker Compose or Swarm

Create a connector for your Remote Network in the Twingate Admin Console. Choose a host that can resolve and reach the private resources you want to expose. Provide `TWINGATE_ACCESS_TOKEN` and `TWINGATE_REFRESH_TOKEN` in the environment of the Docker command, not in the template. Use a separate token pair for each connector.

From the rendered package root, choose one command:

- Compose: `docker compose -f deployment/compose.yaml up -d`
- Swarm: run `docker stack deploy -c deployment/swarm.compose.yaml twingate` on a manager. Keep one replica per token pair; scaling a service repeats its environment across tasks.

## Kubernetes

Configure the operator for your Twingate network and select a namespace it watches. Apply `kubectl apply -f kubernetes/twingate-connector.yaml` in that namespace. The operator manages the connector credentials.

Check that the connector comes online in the Admin Console before testing access to a resource.
