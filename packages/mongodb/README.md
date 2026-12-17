---
boilerplates:
  slug: mongodb
  name: MongoDB
  description: Run a standalone MongoDB database with authenticated application access, optional TLS and a Bash backup script.
  tags: [docker, mongodb, database, backup, bash]
  icon: simple-icons:mongodb
  color: emerald
  draft: true
---
# MongoDB

Run one MongoDB 8.0 server with Docker Compose v2 on Linux containers. Use an x86-64 CPU with AVX or ARMv8.2-A or newer. Keep [`docker/compose.yaml`](docker/compose.yaml) and [`docker/init-users.js`](docker/init-users.js) together. This is not a replica set.

## Prepare the deployment

Choose a unique service name and a non-system database name (not `admin`, `config` or `local`). Use the default named volumes or prepare a dedicated directory on a native Linux filesystem for `/data/db`. The image can change ownership of its contents. Leave room for memory outside the [WiredTiger cache](https://www.mongodb.com/docs/v8.0/reference/configuration-options/#mongodb-setting-storage.wiredTiger.engineConfig.cacheSizeGB).

Set these variables in the Compose environment, not in the template:

- `MONGODB_ROOT_USERNAME` and `MONGODB_APP_USERNAME`: administrator and application usernames.
- `MONGODB_ROOT_PASSWORD_PATH` and `MONGODB_APP_PASSWORD_PATH`: absolute host paths to separate protected files containing different strong passwords, one line each.
- With TLS enabled, `MONGODB_TLS_CERT_KEY_PATH`: absolute path to the server certificate chain and matching unencrypted private key in one PEM file. `MONGODB_TLS_CA_PATH`: absolute path to the trusted CA bundle in PEM format. Include `<< service_name >>` and every client-facing DNS name or IP address in the certificate's subject alternative names.

[Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/) mount these files into the container. Restrict access while allowing the image's `mongodb` user (UID/GID 999) to read them and `init-users.js`.

The [official image](https://hub.docker.com/_/mongo) runs the script only on **empty storage**. The script reads both passwords directly from files to keep them out of command arguments. It creates a SCRAM-SHA-256 administrator on `admin` and a separate application user with [readWrite](https://www.mongodb.com/docs/v8.0/reference/built-in-roles/) only on `<< database.name >>`. Changing files or variables won't rotate existing credentials or rerun a failed initialization.

## Start and connect

From the rendered package root:

```sh
docker compose -f docker/compose.yaml config --quiet
docker compose -f docker/compose.yaml up -d --wait
docker compose -f docker/compose.yaml ps
```

The health check signs in as the application and runs `ping`. Connect trusted clients on the database network to `<< service_name >>:27017` with database and `authSource` both set to `<< database.name >>`. Supply the application credentials through the client, not the administrator account. MongoDB creates the database on first write.

By default the network is internal and no port is published. To share with another Compose project, select an existing private client network. Optional host publication binds only to `127.0.0.1` and needs a network that permits port forwarding. Follow the [security checklist](https://www.mongodb.com/docs/v8.0/administration/security-checklist/): enable [native TLS](https://www.mongodb.com/docs/v8.0/tutorial/configure-ssl/) on untrusted links and configure clients to verify the server against the CA. TLS mode requires encrypted connections, not client certificates.

## Back up the application database

Run [`scripts/backup-mongodb.sh`](scripts/backup-mongodb.sh) with Bash and Docker access on a host with a private backup directory (mode `0700`, owned by you, on a filesystem supporting hard links). Install `gzip` on the host for compressed archive validation. The dry run prints the plan without contacting Docker or changing files.

```sh
bash scripts/backup-mongodb.sh --dry-run
bash scripts/backup-mongodb.sh --retention-days 0
```

The script uses the running container's application password file and [mongodump](https://www.mongodb.com/docs/database-tools/mongodump/). It excludes users, roles and other databases. Pause writes for a consistent standalone dump. Retention is off by default; a positive number removes older matching archives for this container, database and compression format only after success.

Compression does not encrypt data. Keep an encrypted off-host copy and test [mongorestore](https://www.mongodb.com/docs/database-tools/mongorestore/) on an isolated server with matching server and tools versions. Use `--archive=PATH` and add `--gzip` for `.gz` files. Provision users separately.
