FROM node:22-slim

# Install OpenClaw and dependencies
RUN npm install -g openclaw && \
    apt-get update && \
    apt-get install -y --no-install-recommends python3 python3-pip curl jq && \
    pip3 install --break-system-packages requests && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Create openclaw user
RUN useradd -m -s /bin/bash openclaw

# Copy workspace
COPY workspace/ /home/openclaw/workspace/
COPY openclaw.json /home/openclaw/.openclaw/openclaw.json

# Set ownership
RUN chown -R openclaw:openclaw /home/openclaw

USER openclaw
WORKDIR /home/openclaw

EXPOSE 18800

CMD ["openclaw", "gateway", "start", "--foreground"]
