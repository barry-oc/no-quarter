#!/usr/bin/env bash
# No Quarter - fast installer for colleagues (macOS / Linux).
# Pulls the prebuilt image from GHCR instead of building (no ~5 GB source build).
set -euo pipefail
cd "$(dirname "$0")"

log() { printf '[No Quarter] %s\n' "$*"; }

if ! command -v docker >/dev/null 2>&1; then
    log "Docker is required but was not found."
    log "Install Docker Desktop: https://www.docker.com/products/docker-desktop/"
    exit 1
fi

# GHCR login is required once to pull a private image.
if ! docker login ghcr.io >/dev/null 2>&1; then
    log "Log in to GitHub Container Registry (a PAT with 'read:packages' scope)."
    docker login ghcr.io
fi

# Create .env.safe with a random database password if missing.
if [ ! -f .env.safe ]; then
    PASS="$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-24)"
    sed "s/replace-with-a-long-random-password/$PASS/" .env.safe.example > .env.safe
    chmod 600 .env.safe
    log "Generated .env.safe with a random database password."
fi

log "Pulling the prebuilt image and starting..."
docker compose --env-file .env.safe -f docker-compose.dist.yml up -d

printf '\n'
log "Console:  http://127.0.0.1:8787"
log "Username: admin   (set a console password on first boot)"
