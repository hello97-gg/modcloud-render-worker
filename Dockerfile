FROM node:20-bookworm-slim

# Lightweight runtime: Node 20 + Python 3 + essentials (no Jupyter, no proot, no Docker)
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates git unzip psmisc python3 python3-pip python3-venv \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install WebSocket dependency required by worker-daemon
RUN npm init -y >/dev/null 2>&1 && npm install --omit=dev --no-audit --no-fund ws@^8.18.0

# Install cloudflared binary for optional Cloudflare Tunnel support
RUN ARCH=$(dpkg --print-architecture) && \
    curl -fsSL "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${ARCH}.deb" -o /tmp/cloudflared.deb && \
    dpkg -i /tmp/cloudflared.deb && \
    rm -f /tmp/cloudflared.deb

COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh

CMD ["/app/start.sh"]
