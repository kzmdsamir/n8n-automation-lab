# P0 — Self-host n8n (Docker + Postgres)

**Status:** Documented — runs on any Docker host (needs Docker + 1GB+ RAM).
This is the foundation: nothing else in this repo runs in production
without it.

## What it is

A Docker Compose setup running n8n backed by Postgres, with an encryption
key set, telemetry off, and backups in place. The production home for every
workflow in this repo.

The live instance runs the official n8n Docker image on **Render
(free tier)** with **Supabase Postgres** as its database — no card, $0.
This compose file is the same setup for any Docker host (a VPS, a home
server), and the workflows import unchanged on either.

## What it proves

- Docker and Docker Compose
- Postgres as n8n's backend database
- Environment and secrets hygiene (credentials in n8n's credential store,
  never in code or workflow JSON)
- Backups

## Stack

Docker · Docker Compose · Postgres · n8n

## Quickstart

```bash
cp .env.example .env        # then fill in real values (see below)
docker compose up -d        # starts Postgres, waits until healthy, then n8n
```

Open http://localhost:5678 and create the owner account. n8n stores its
workflows, credentials and executions in Postgres (`pgdata` volume);
n8n's own data lives in the `n8n_data` volume.

Generate the encryption key before the first run:

```bash
openssl rand -hex 32
```

Paste the output as `N8N_ENCRYPTION_KEY` in `.env` and keep it forever —
losing it means every saved credential stops working. Never commit `.env`.

## Backups

```bash
mkdir -p backups
# n8n's own database (workflows, credentials, executions)
docker compose exec postgres pg_dump -U n8n n8n > backups/n8n-db-$(date +%F).sql
# exported workflow JSON (also committed to this repo after every change)
docker compose exec n8n n8n export:workflow --all --output /backups/
```

## Files

- `docker-compose.yml` — n8n + Postgres
- `.env.example` — every variable, with a placeholder value; copy to `.env`
- `README.md` — this file
