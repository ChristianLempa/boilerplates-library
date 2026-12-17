---
boilerplates:
  slug: longhorn
  name: Longhorn
  description: Helm release values for Longhorn, a distributed block storage system for Kubernetes with built-in backup, snapshots, and disaster recovery.
  tags: []
  icon: selfhst:rancher-longhorn
  color: fuchsia
  draft: false
---
# Longhorn

Helm release values for Longhorn, a distributed block storage system for Kubernetes with built-in backup, snapshots, and disaster recovery.

Outputs: [`helm-release/`](helm-release/).

Check the [Longhorn installation requirements](https://longhorn.io/docs/latest/deploy/install/) on each storage node, including iSCSI support and a running `iscsid`. Install the NFS client utilities when using shared volumes or an NFS backup target.

Use [the rendered values](helm-release/values.yaml) with Helm, not `kubectl apply`. Register the repository listed in the file header as `longhorn`, update the local chart index, then preview the pinned chart before installation:

```sh
helm template longhorn longhorn/longhorn --namespace longhorn-system \
  --version 1.11.2 --values helm-release/values.yaml
```

Leave **Backup Target** blank to omit it from the generated Helm values, not to clear an existing target in the cluster. If the old **Backup** switch was off, clear any saved **Backup Target** before regenerating to keep it omitted.

If the backup store needs credentials, reference an existing Kubernetes Secret through the Longhorn UI or the chart's `defaultBackupStore.backupTargetCredentialSecret` setting. Setting a target does not schedule backups; configure a recurring backup job separately.
