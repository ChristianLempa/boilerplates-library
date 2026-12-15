---
boilerplates: 2
slug: core-deployment-kubernetes
name: Kubernetes Resources
description: Independent examples for Kubernetes workloads, networking, storage, and access.
tags: []
icon: simple-icons:kubernetes
color: blue
draft: false
---
# Kubernetes Resources

Independent Kubernetes examples grouped under `kubernetes/access/`, `kubernetes/networking/`, `kubernetes/storage/`, and `kubernetes/workloads/`. Use only the manifests you need; do not apply the package as one stack.

Review names, namespaces, selectors, and storage references before applying. The ExternalSecret example requires External Secrets Operator and an existing ClusterSecretStore.

## Use one example

1. Choose a manifest and supply the image references and routing details for the package. The Deployment and StatefulSet share a container image; the CronJob and DaemonSet use separate images. Set CronJob commands and arguments as lists, with one entry per argument.
2. Check `kubectl config current-context` and the target namespace. For example, preview a rendered Deployment with `kubectl apply --dry-run=server -f kubernetes/workloads/deployment.yaml` and inspect the changes with `kubectl diff -f kubernetes/workloads/deployment.yaml`.
3. Apply only the reviewed file, for example `kubectl apply -f kubernetes/workloads/deployment.yaml`.

## Before combining examples

- The Service selects `app.kubernetes.io/name`, while the workload examples label Pods with `app`. Match the label key and value before routing traffic. Point the Ingress at the Service name and port, and use an installed ingress controller.
- Create a headless Service for the StatefulSet's network identity. Check the cluster's storage class and supported access modes. The `hostPath` volume refers to a directory on one node, not shared storage.
- The example ClusterRoleBinding grants **cluster-admin** by default. Replace it with a least-privilege ClusterRole and verify the subject before applying. A namespaced Role needs a RoleBinding instead.
- Create any referenced Secrets separately in the workload namespace. Give the ExternalSecret a remote key **path**, never the secret value. Use literal environment variables only for non-sensitive settings.
