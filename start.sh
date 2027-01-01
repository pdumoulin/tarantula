#!/bin/bash

set -e

mkdir -p logs

if [ ! -f .env ]; then
    echo "Error: .env file not found. Copy .env.example to .env and configure it." >&2
    exit 1
fi

if [ ! -f .env.db ]; then
    echo "Error: .env.db file not found. Copy .env.db.example to .env.db and configure it." >&2
    exit 1
fi

STATIC_CACHE_KEY=$(git log -1 --pretty=format:%H -- static)
if grep -q '^STATIC_CACHE_KEY=' .env; then
    sed -i "s/^STATIC_CACHE_KEY=.*/STATIC_CACHE_KEY=${STATIC_CACHE_KEY}/" .env
else
    printf '\nSTATIC_CACHE_KEY=%s\n' "${STATIC_CACHE_KEY}" >> .env
fi

docker compose build deploy

docker compose down deploy

docker compose up -d deploy
