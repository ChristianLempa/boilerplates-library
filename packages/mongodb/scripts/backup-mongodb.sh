#!/usr/bin/env bash
set -euo pipefail
umask 077

container='<< service_name >>'
database='<< database.name >>'
<## @backup.directory Absolute path to a private directory on the backup host. ##>
directory='<< backup.directory | pattern("^(/[A-Za-z0-9_-][A-Za-z0-9_. -]*)+$") | default("/backups/mongodb") >>'
<## @backup.retention_days Delete only matching older archives after a successful dump. Set to 0 to keep all. ##>
retention_days=<< int(backup.retention_days) | min(0) | max(36500) | default(0) >>
dry_run=false

fail() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

while (($#)); do
  case "$1" in
    --backup-dir) directory=${2:?Missing backup directory}; shift 2 ;;
    --retention-days) retention_days=${2:?Missing retention days}; shift 2 ;;
    --dry-run) dry_run=true; shift ;;
    -h|--help)
      printf 'Usage: %s [--backup-dir /path] [--retention-days DAYS] [--dry-run]\n' "$0"
      exit 0 ;;
    *) fail "Unknown option: $1" ;;
  esac
done

[[ "$directory" == /* && "$directory" != / ]] || fail 'Use an absolute backup directory other than /.'
[[ "$retention_days" =~ ^(0|[1-9][0-9]{0,4})$ && "$retention_days" -le 36500 ]] || fail 'Retention must be 0 to 36500 days.'

prefix="mongodb.$container.$database"
<#-# @backup.compress Use mongodump's gzip compression and verify the resulting stream on the host. ##>
<%- if backup.compress | default(true) %>
extension=archive.gz
<%- else %>
extension=archive
<%- endif %>
archive="$prefix.$(date -u +%Y%m%dT%H%M%SZ).$extension"
printf 'Container: %s\nDatabase: %s\nOutput: %s/%s\nRetention days (0 = keep all): %s\n' \
  "$container" "$database" "$directory" "$archive" "$retention_days"
if [[ "$dry_run" == true ]]; then
  exit 0
fi

mkdir -p -- "$directory"
[[ -O "$directory" && -n $(find "$directory" -maxdepth 0 -type d -perm 0700 -print) ]] ||
  fail 'The backup directory must be owned by you and have mode 0700.'
cd -P -- "$directory"
tmp=$(mktemp .mongodb.XXXXXXXX)
trap 'rm -f -- "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

# Send the script, not a password. The config flows through a pipe inside the container.
docker exec -i --user mongodb "$container" bash -seuo pipefail > "$tmp" << "<<" >>'DUMP'
jq -Rsc 'sub("\\r?\\n$"; "") | {password: .}' /run/secrets/mongodb_app_password |
  mongodump --config=/dev/stdin --host='<< service_name >>' \
    --username="${MONGODB_APP_USERNAME:?Missing application username}" \
    --authenticationMechanism=SCRAM-SHA-256 --db='<< database.name >>' \
    <%- if tls.enabled %>
    --ssl --sslCAFile=/run/secrets/mongodb_tls_ca \
    <%- endif %>
    <%- if backup.compress %>
    --gzip \
    <%- endif %>
    --archive
DUMP

[[ -s "$tmp" ]] || fail 'mongodump returned an empty archive.'
<%- if backup.compress %>
gzip -t -- "$tmp"
<%- endif %>
# Publish atomically without overwriting a simultaneous backup with the same timestamp.
[[ ! -e "$archive" && ! -L "$archive" ]] || fail 'Backup already exists.'
ln "$tmp" "$archive"
printf 'Saved %s/%s\n' "$directory" "$archive"

if ((retention_days > 0)); then
  day='[0-9][0-9]'
  stamp="$day$day$day${day}T$day$day${day}Z"
  find . -maxdepth 1 -type f -name "$prefix.$stamp.$extension" ! -name "$archive" \
    -mtime "+$retention_days" -print -delete
fi
