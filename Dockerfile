FROM node:24-bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl jq ca-certificates \
 && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    ARCH="$(dpkg --print-architecture)"; \
    VER="$(curl -fsSL --retry 3 https://data.forgejo.org/api/v1/repos/forgejo/runner/releases/latest | jq -r .name | cut -c2-)"; \
    test -n "$VER"; \
    curl -fsSL --retry 3 -o /usr/local/bin/forgejo-runner \
      "https://code.forgejo.org/forgejo/runner/releases/download/v${VER}/forgejo-runner-${VER}-linux-${ARCH}"; \
    chmod +x /usr/local/bin/forgejo-runner; \
    forgejo-runner --version

RUN npm install -g wrangler@4

COPY entrypoint.sh /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh && chmod +x /entrypoint.sh

USER node
WORKDIR /home/node
ENTRYPOINT ["/entrypoint.sh"]
