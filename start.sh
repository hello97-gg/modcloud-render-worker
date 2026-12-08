#!/usr/bin/env bash
set -e

API_URL="${API_URL:-https://api.modvc.org}"
ROUTER_PORT="${PORT:-8080}"

if [ -z "$MASTER_URL" ] || [ -z "$WORKER_TOKEN" ] || [ -z "$TUNNEL_DOMAIN" ]; then
  echo "[ERROR] Missing required environment variables: MASTER_URL, WORKER_TOKEN, TUNNEL_DOMAIN"
  exit 1
fi

mkdir -p /app/worker-daemon /app/data/apps

echo "[RenderWorker] Fetching latest worker daemon from ${API_URL}..."
for f in daemon.js dockerManager.js processManager.js fileManager.js localRouter.js safe_extract.py; do
  curl -fsSL -H "Cache-Control: no-cache" "${API_URL}/worker-files/$f?v=$(date +%s)" -o "/app/worker-daemon/$f"
done

cat << EOF > /app/config.json
{
  "masterUrl": "${MASTER_URL}",
  "token": "${WORKER_TOKEN}",
  "tunnelDomain": "${TUNNEL_DOMAIN}",
  "routerPort": ${ROUTER_PORT},
  "dataDir": "/app/data",
  "engine": "static",
  "staticOnly": true
}
EOF

if [ -n "$CF_TUNNEL_TOKEN" ]; then
  echo "[RenderWorker] Starting Cloudflare Tunnel..."
  cloudflared tunnel --no-autoupdate run --token "$CF_TUNNEL_TOKEN" &
fi

echo "[RenderWorker] Starting modcloud Worker Daemon (Native Process Manager) on port ${ROUTER_PORT}..."
exec node --max-old-space-size=96 /app/worker-daemon/daemon.js
