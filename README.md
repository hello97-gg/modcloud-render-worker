# modcloud Render Worker

Lightweight Docker-based worker node for Render (512 MB Free Web Service).
Runs `daemon.js` directly in **Native Process Manager** mode without JupyterLab, `proot`, or `systemd`.

## Environment Variables
- `MASTER_URL`: Master Hub WebSocket URL (default: `wss://api.modvc.org/cluster-hub`)
- `WORKER_TOKEN`: Worker join token generated from the modcloud Admin Dashboard
- `TUNNEL_DOMAIN`: Worker tunnel domain (e.g. `onren.modmc.dpdns.org`)
- `CF_TUNNEL_TOKEN`: *(Optional)* Cloudflare Tunnel token
- `API_URL`: *(Optional)* Master HTTP API base URL (default: `https://api.modvc.org`)
