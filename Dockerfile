FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y python3 python3-pip curl unzip debian-keyring debian-archive-keyring apt-transport-https ca-certificates gnupg && \
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg && \
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | tee /etc/apt/sources.list.d/caddy-stable.list && \
    mkdir -p /etc/apt/keyrings && \
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg && \
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list && \
    apt-get update && apt-get install -y caddy nodejs mariadb-server mariadb-client && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://bun.sh/install | bash && \
    ln -s /root/.bun/bin/bun /usr/local/bin/bun

RUN pip3 install fastapi uvicorn[standard] peewee pymysql scalar-fastapi


RUN mkdir -p /app/backend /app/frontend /etc/caddy /run/mysqld

COPY backend/ /app/backend/
COPY frontend/ /app/frontend/

WORKDIR /app/frontend

RUN bun install && bun run build && \
    test -f /app/frontend/server.js || (echo "ERROR: server.js not found!" && exit 1)

COPY Caddyfile /etc/caddy/Caddyfile
RUN caddy fmt --overwrite /etc/caddy/Caddyfile || true

# MariaDB init helper
COPY init/init-mariadb.sh /usr/local/bin/init-mariadb.sh
RUN chmod +x /usr/local/bin/init-mariadb.sh

WORKDIR /app

ENV PYTHONPATH=/app/backend

EXPOSE 8080 3000 8000 3306

VOLUME ["/var/lib/mysql"]

# ------------------------------------------- GO OVERLAY (Process supervisor) -----------------------
# go-overlay acts as a process supervisor inside the container. It reads
# the services.toml file and manages start order, dependencies, wait_after
# delays, and graceful shutdowns of services (e.g., mariadb, backend, frontend, caddy).
#
# How it works in this container:
# 1) services.toml is copied to /services.toml
# 2) The go-overlay binary is placed at /go-overlay and set as ENTRYPOINT
# 3) On container start, go-overlay reads /services.toml and starts services
#    according to rules and dependencies.
#
# Customize:
# - Replace services.toml with your own service definitions
# - Use environment variables to parameterize commands/routes
# - At runtime, use: `go-overlay list`, `go-overlay status`, `go-overlay restart <service>`
# - The binary is downloaded and installed by root during build; ensure it is executable (chmod +x)
# ---------------------------------------------------------------------------------------------------
ADD https://github.com/srelabz/go-overlay/releases/latest/download/go-overlay /go-overlay
COPY services.toml /services.toml
RUN chmod +x /go-overlay

ENTRYPOINT ["/go-overlay"]
# ---------------------------------------------------------------------------------------------------
