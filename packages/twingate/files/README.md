# Twingate

Lightweight agent that establishes secure zero-trust connections between your private network and the Twingate service, allowing authorized users to access internal resources without a VPN.

Outputs: [`deployment/`](deployment/), [`kubernetes/`](kubernetes/).

Choose Compose, Swarm, or Kubernetes. The Kubernetes resource requires the Twingate Operator and its CRD. Supply connector credentials through the mechanism referenced by your deployment.
