# TekNaBox — Platform

Complete Docker deployment — API + Worker + UI + Database + Cache.

## Directory Structure

```
platform/
├── docker-compose.yml        ← Runs everything from the published images
├── docker-compose.build.yml  ← Override: build from this checkout
├── .env                  ← Your secrets (copy from .env.example)
├── .env.example
├── server/               ← FastAPI backend
│   ├── app/
│   └── Dockerfile
└── ui/                   ← React frontend
    ├── src/
    ├── nginx.conf
    └── Dockerfile
```

## First-Time Setup

```bash
cd platform

# 1. Create your .env file
cp .env.example .env
# Edit .env — fill in passwords, generate SECRET_KEY:
# python3 -c "import secrets; print(secrets.token_hex(32))"

# 2. Start (pulls the published images)
docker compose up -d

# 3. Verify everything is running
docker compose ps
docker compose logs api --tail=20
```

## Updating

GitHub Actions builds `ghcr.io/benjonesva/teknabox-api` (API and worker) and
`ghcr.io/benjonesva/teknabox-ui` for amd64 and arm64. No login is needed to pull them.
To update:

```bash
cd platform
git pull                  # compose file and the agent bundle, which is served from this checkout
docker compose pull
docker compose up -d
```

`latest` follows `master`, and each build is also tagged `sha-<short commit>`.
Set `TEKNABOX_TAG` in `.env` to pin a version.

## Services

| Service  | Host Port | Purpose |
|----------|-----------|---------|
| `ui`     | **3005**  | nginx — serves React UI + proxies `/v1` to API |
| `api`    | **8005**  | FastAPI backend |
| `worker` | —         | Celery background task processor |
| `db`     | internal  | PostgreSQL 16 |
| `redis`  | internal  | Redis 7 — Celery broker + pub/sub |

## Nginx Proxy Manager Setup

Two proxy host entries:

**UI (web dashboard)**
```
Domain:       yourserver.com
Forward Host: <server-ip>
Forward Port: 3005
WebSockets:   ✅ Enabled
SSL:          Let's Encrypt
```

**API (agent WebSocket connections)**
```
Domain:       tekn-api.yourserver.com
Forward Host: <server-ip>
Forward Port: 8005
WebSockets:   ✅ Enabled  ← Critical for agent connections
SSL:          Let's Encrypt
```

> WebSocket support must be enabled on the API proxy host or agent connections will fail.

## Agent Installation

Once your domain is configured, enroll a device:

1. In the UI: **Devices → Add Device** — creates an enrollment record and provides a secret.
2. On the target Linux device:

```bash
scp -r agent/ user@device:/home/user/
ssh user@device
sudo bash /home/user/agent/install.sh \
  --server https://tekn-api.yourserver.com \
  --secret <enrollment_secret>
```

The agent installs as a systemd service (`teknabox-agent`) and connects outbound only.

## Useful Commands

```bash
# View logs
docker compose logs -f
docker compose logs api -f

# Build from this checkout after code changes
docker compose -f docker-compose.yml -f docker-compose.build.yml up -d --build api worker
docker compose -f docker-compose.yml -f docker-compose.build.yml up -d --build ui

# Restart a service
docker compose restart api

# Stop everything
docker compose down

# Stop and wipe database (destructive)
docker compose down -v
```
