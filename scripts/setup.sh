#!/bin/sh

ERR=0
TS=$(date '+%Y-%m-%d %H:%M:%S')

log() { echo "[$TS] $1"; }

# Generate values/.env from template
if [ -f values/.env ]; then
  log "✔️ values/.env already exists"
elif [ -f templates/.env ]; then
  log "Generating values/.env from template..."
  mkdir -p values
  cp templates/.env values/.env
  log "⚠️ Please edit values/.env with your values"
  ERR=1
else
  log "❌ No templates/.env found. Cannot continue."
  ERR=1
fi

# Generate values/secrets from templates
if [ -d values/secrets ] && [ "$(ls -A values/secrets 2>/dev/null)" ]; then
  log "✔️ values/secrets already exists"
elif [ -d templates/secrets ]; then
  log "Generating values/secrets from templates/secrets..."
  mkdir -p values
  cp -r templates/secrets values/secrets
  log "⚠️ Please edit values/secrets/* with your real values"
  ERR=1
else
  log "❌ No templates/secrets found. Cannot continue."
  ERR=1
fi

if [ "$ERR" = "1" ]; then
  log "❌ Setup completed with warnings. Please edit the generated files and run 'make setup' again."
  exit 1
else
  log "✅ Setup completed"
fi
