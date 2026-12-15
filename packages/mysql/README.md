---
boilerplates: 2
slug: docker-mysql-backup-bash
name: MySQL
description: Deploy MySQL with Docker Compose or back up an existing MySQL or MariaDB container with Bash.
tags: [docker, backup, mysql, mariadb, database, bash]
icon: simple-icons:mysql
color: blue
draft: false
---
# MySQL

## Deploy MySQL

[`deployment/compose.yaml`](deployment/compose.yaml) runs MySQL 8.4 LTS and stores data in a named volume. It does not publish a host port.

Set `MYSQL_ROOT_PASSWORD_PATH` in the Compose environment to the absolute path of an existing, protected file containing the root password. MySQL uses it to initialize an empty data volume; changing the file does not reset an existing password.

From the rendered package root, start the service with `docker compose -f deployment/compose.yaml up -d`. To open a local MySQL session as root, run `docker compose -f deployment/compose.yaml exec mysql mysql -u root -p`.

## Back up a database

Run [`scripts/backup-mysql.sh`](scripts/backup-mysql.sh) with Bash against this deployment or an existing MySQL or MariaDB container that provides `mysqldump`. It writes timestamped SQL dumps, optionally compressed, and can clean up older backups. Supply the database user's password through the configured host environment variable (`MYSQL_PWD` by default).

Use a private, writable backup directory on the Docker host. Install `gzip` if compression is enabled. From the rendered package root, check the selected container and output paths before writing a dump:

```sh
bash scripts/backup-mysql.sh --dry-run
bash scripts/backup-mysql.sh --retention-days 0
```

The second command leaves older backups untouched. The dry run checks Docker and the dump tool, not database access. Test a restore in a separate database before relying on scheduled backups.
