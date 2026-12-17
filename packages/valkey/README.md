---
boilerplates:
  slug: valkey
  name: Valkey
  description: Standalone Valkey with named users, optional mutual TLS, memory limits and configurable persistence.
  tags: [docker, valkey, cache, database, tls]
  icon: selfhst:valkey
  color: blue
  draft: true
---
# Valkey

Keep [compose.yaml](docker/compose.yaml) and [valkey.conf](docker/valkey.conf) together. This runs one instance, not a replicated cluster.

## Set up access

1. Outside the rendered tree, provision a [Valkey ACL file](https://valkey.io/topics/acl/) with your secret manager. Set `VALKEY_ACL_FILE` in the Compose environment to its absolute host path. Include `user default reset off` on its own line. For a minimal cache client, start another line with `user cache reset on ~cache:* +ping +get +set` and append a space, `#` and the 64 lowercase hexadecimal digits of the SHA-256 digest of a strong password. Do not use `nopass`. Grant additional commands, key patterns or channels only as needed. For clients without username support, require a password and restrict permissions on `default` instead of disabling it.
2. For [TLS](https://valkey.io/topics/tls/), set `VALKEY_TLS_CERT_FILE`, `VALKEY_TLS_KEY_FILE` and `VALKEY_TLS_CA_FILE` to PEM file paths. Include the client's target hostname in the server certificate. By default TLS also requires a trusted client certificate. Protect the files and make them readable by the image's `valkey` user (UID 999). Compose mounts files with host permissions.
3. From `docker/`, run `docker compose config --quiet` and `docker compose up -d`. With the defaults, run `valkey-cli -h 127.0.0.1 -p 6380 --user cache --askpass PING` on the host. Expect `PONG`; without `--user` and `--askpass`, expect `NOAUTH`. With TLS, use the certificate hostname and `--tls --cacert` with your CA path, plus `--cert` and `--key` with client file paths for mutual TLS.

The host port binds only to loopback. For container clients, select a trusted external network, disable host publishing and connect to the service name on port `6379`. Do not expose this TCP service through an HTTP router. Without TLS even authenticated traffic is unencrypted. After changing external secret files, recreate the service and verify access again.

## Persistence and memory

The default append-only log syncs every second. Snapshots alone can lose writes since the last save. `none` uses temporary storage and discards data on stop. Back up before changing [persistence modes](https://valkey.io/topics/persistence/); switching a populated snapshot volume to AOF is a migration, not just a restart. Use a dedicated, existing, writable directory for a bind mount.

The memory limit applies to the dataset, not the container. `noeviction` rejects writes that need more memory instead of silently evicting queue or session data. Use an eviction policy only for replaceable data.
