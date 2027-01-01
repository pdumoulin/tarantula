#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BACKUP_DIR="${SCRIPT_DIR}/backups"
OUTPUT_FILE="${BACKUP_DIR}/backup_$(date +%Y%m%d_%H%M%S).sql"

mkdir -p "${BACKUP_DIR}"

cd "${REPO_ROOT}"
trap 'rm -f "${OUTPUT_FILE}"' ERR

docker compose exec -T db sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB"' > "${OUTPUT_FILE}"

echo "Backup saved to ${OUTPUT_FILE}"
