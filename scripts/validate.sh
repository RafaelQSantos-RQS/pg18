#!/bin/sh

ERR=0
TS=$(date '+%Y-%m-%d %H:%M:%S')

log() { echo "[$TS] $1"; }

docker network inspect swarm-net >/dev/null 2>&1 && log "✔️ Network swarm-net exists" || { log "❌ Network swarm-net not found"; ERR=1; }
docker volume inspect POSTGRES_18_PGDATA >/dev/null 2>&1 && log "✔️ Volume POSTGRES_18_PGDATA exists" || { log "❌ Volume POSTGRES_18_PGDATA not found"; ERR=1; }
docker secret inspect POSTGRES_18_PASSWORD >/dev/null 2>&1 && log "✔️ Secret POSTGRES_18_PASSWORD exists" || { log "❌ Secret POSTGRES_18_PASSWORD not found"; ERR=1; }
docker secret inspect POSTGRES_18_USER >/dev/null 2>&1 && log "✔️ Secret POSTGRES_18_USER exists" || { log "❌ Secret POSTGRES_18_USER not found"; ERR=1; }
docker secret inspect POSTGRES_18_DB >/dev/null 2>&1 && log "✔️ Secret POSTGRES_18_DB exists" || { log "❌ Secret POSTGRES_18_DB not found"; ERR=1; }

if [ "$ERR" = "1" ]; then
  log "❌ Validation failed"
  exit 1
else
  log "✅ Validation succeeded"
fi
