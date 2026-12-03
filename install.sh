#!/usr/bin/env bash
# No Quarter - one-command installer/launcher (macOS / Linux)
set -euo pipefail
cd "$(dirname "$0")"

log() { printf '[No Quarter] %s\n' "$*"; }

# 1. Check Docker
if ! command -v docker >/dev/null 2>&1; then
    log "Docker is required but was not found."
    log "Install Docker Desktop: https://www.docker.com/products/docker-desktop/"
    exit 1
fi
log "Docker found: $(docker --version)"

# 2. Detect Compose (v2 plugin preferred, standalone as fallback)
if docker compose version >/dev/null 2>&1; then
    COMPOSE="docker compose"
elif command -v docker-compose >/dev/null 2>&1; then
    COMPOSE="docker-compose"
else
    log "Docker Compose (docker compose or docker-compose) is required but not found."
    exit 1
fi

# 3. Create .env.safe with a random database password if missing
if [ ! -f .env.safe ]; then
    PASS="$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-24)"
    sed "s/replace-with-a-long-random-password/$PASS/" .env.safe.example > .env.safe
    chmod 600 .env.safe
    log "Generated .env.safe with a random database password."
else
    log ".env.safe already exists - keeping it."
fi

# 4. Build + start
log "Building and starting (first run downloads ~5 GB and takes several minutes)..."
$COMPOSE --env-file .env.safe -f docker-compose.safe.yml up -d --build

# 5. Report
printf '\n'
log "Console:  http://127.0.0.1:8787"
log "Username: admin   (set a console password on first boot)"
printf '\n'
log "Useful:   $COMPOSE --env-file .env.safe -f docker-compose.safe.yml logs -f artex"
log "Stop:     $COMPOSE --env-file .env.safe -f docker-compose.safe.yml down"
