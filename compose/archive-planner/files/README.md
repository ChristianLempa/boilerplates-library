# Will these backups fit on two drives?

Use a list of complete archives, such as the `.tar.gz` files from the Docker
Volume Backup playbook. The planner assigns each file to A or B, keeping it
intact. It only sees labels and sizes. It never opens or copies a backup.

The sample has two 15,000 KiB budgets. Always choosing the emptier drive
gets stuck on the last file. The worker finds a split of 6 + 5 + 4 and
8 + 7 thousand KiB. For 42 archives it may search millions of combinations.
Save the request first so the calculation can run after you disconnect.

## One-time setup

Use Docker Compose on a single host with private local storage. Review
`job/` before building. Docker pulls the Node base image from Docker Hub
by digest. The build downloads first-worker from npm and verifies the
tarball’s SHA-256 before unpacking it. The runtime has no network.

Only proceed if `<< queue_name >>` is a new, unused volume name.
Docker reuses existing names. Keep the same project, volume and code when
you return. Anyone with volume access can read the saved inputs and plans.

```sh
docker compose build planner &&
docker volume create << queue_name >> &&
docker compose run --rm -T planner prepare-state
```

## Save, then run

```sh
docker compose run --rm -T planner request set1 < sample.json
```

After a `pending` receipt, start one worker for that ID. Plain
`docker compose up` only shows counts.

```sh
docker compose run --rm -d planner work-next --id set1
```

Check the original request after reconnecting or losing a reply.

```sh
docker compose run --rm -T planner confirm set1 < sample.json
```

Read the JSON status. On `pending`, check `docker compose ps --all` before
restarting an interrupted worker. On `conflict` (even with exit code zero)
or any error, stop and check the original input, code and volume. Never
prepare another queue to recover a request. Only after `succeeded` run

```sh
docker compose run --rm -T planner result set1
```

For your inventory, keep the original JSON and use a fresh ID throughout.
Supply 1–42 unique labels and positive integer KiB values. Round each
archive up to its allocated size, reserve filesystem overhead and round each
available budget down. `fits: false` means no intact split fits those budgets.
Check real space, file size limits and restore procedures separately.
