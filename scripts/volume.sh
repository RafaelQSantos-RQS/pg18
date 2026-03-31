#!/bin/sh

TS=$(date '+%Y-%m-%d %H:%M:%S')

log() { echo "[$TS] $1"; }

if docker volume inspect POSTGRES_18_PGDATA >/dev/null 2>&1; then
  log "✔️ Volume POSTGRES_18_PGDATA already exists"
else
  log "Creating volume POSTGRES_18_PGDATA..."
  docker volume create POSTGRES_18_PGDATA
  log "✅ Volume POSTGRES_18_PGDATA created"
fi
