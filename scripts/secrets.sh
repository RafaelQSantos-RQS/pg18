#!/bin/sh

ERR=0
TS=$(date '+%Y-%m-%d %H:%M:%S')

log() { echo "[$TS] $1"; }

# Check values/secrets exists
if [ ! -d values/secrets ]; then
  log "❌ values/secrets not found. Run 'make setup' first."
  exit 1
fi

# Create secrets in Swarm
for SECRET_FILE in values/secrets/POSTGRES_18_PASSWORD values/secrets/POSTGRES_18_USER values/secrets/POSTGRES_18_DB; do
  SECRET_NAME=$(basename "$SECRET_FILE")
  if docker secret inspect "$SECRET_NAME" >/dev/null 2>&1; then
    log "✔️ Secret $SECRET_NAME already exists"
  elif [ -f "$SECRET_FILE" ]; then
    log "Creating secret $SECRET_NAME..."
    docker secret create "$SECRET_NAME" "$SECRET_FILE"
  else
    log "❌ File $SECRET_FILE not found"
    ERR=1
  fi
done

if [ "$ERR" = "1" ]; then
  log "❌ Secrets setup failed"
  exit 1
else
  log "✅ Secrets setup completed"
fi
