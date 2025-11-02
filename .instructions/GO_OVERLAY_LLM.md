## Overview
Stack with FastAPI (backend), Bun (frontend), Caddy (proxy) and MariaDB, orchestrated by go-overlay via `services.toml`.

## Requirements
- The configuration file must be named exactly `services.toml` and be valid TOML. By default, go-overlay reads `/services.toml` inside the container.
- The go-overlay binary must be installed by root during the Docker build (e.g., `ADD ... /go-overlay` followed by `chmod +x /go-overlay`).

## Relevant files
- Docker (Ubuntu): `Dockerfile`
- Docker (Alpine): `Dockerfile.alpine`
- Services: `services.toml`
- FastAPI backend: `backend/app/main.py`
- Peewee DB helper: `backend/app/db.py`
- MariaDB init: `init/init-mariadb.sh`

## Build
- Ubuntu (default):
```bash
make build
```
- Alpine:
```bash
make build DOCKERFILE=Dockerfile.alpine
```

## Run (foreground with logs)
```bash
make run
```
Ports: proxy 8080, frontend 3000, backend 8000, mariadb 3306.

## Services (services.toml)
- mariadb: `/usr/local/bin/init-mariadb.sh` (creates DB `appdb`, user `admin`/`StrongPass`, grants and starts at 0.0.0.0:3306)
- fastapi-backend: `uvicorn app.main:app --host 0.0.0.0 --port 8000` (depends on mariadb)
- bun-frontend: `/usr/local/bin/bun /app/frontend/server.js` (depends on backend and mariadb)
- caddy-proxy: `caddy run --config /etc/caddy/Caddyfile` (depends on frontend)

## Environment and volume
- DB_USER=admin, DB_PASSWORD=StrongPass, DB_NAME=appdb, DB_HOST=127.0.0.1, DB_PORT=3306
- Volume: `/var/lib/mysql` (MariaDB persistence)

## Quick verification
```bash
curl -s http://localhost:8000/api/health
curl -s http://localhost:8000/api/db-test
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://localhost:3000
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://localhost:8080
```

## Useful go-overlay commands
```bash
go-overlay list
go-overlay status
go-overlay restart <service>
```

## Troubleshooting
- Access denied `admin@localhost`: init applies `CREATE/ALTER/GRANT` on each run. If it persists, recreate `/var/lib/mysql` volume.
- Alpine `Connection refused`: final init starts mysqld with `--bind-address=0.0.0.0 --port=3306 --skip-networking=0`. Wait for `wait_after` before dependents.
- Caddy “Caddyfile input is not formatted”: Dockerfiles run `caddy fmt --overwrite` at build time. If edited later, run it inside the container.

## Steps for LLMs
1) Choose variant (Ubuntu/Alpine) and build
2) Run `make run`
3) Validate health and db-test URLs
4) Use `go-overlay` to list/status/restart
