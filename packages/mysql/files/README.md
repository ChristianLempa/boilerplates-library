# MySQL Backup

One-shot Bash backup script for dumping MySQL or MariaDB databases from a running Docker container to timestamped .sql or .sql.gz files with retention cleanup, latest symlink support, dry-run mode, and automation-friendly exit codes.

Outputs: [`scripts/`](scripts/).

Run the script with Bash against a running Docker container that provides `mysqldump`.
