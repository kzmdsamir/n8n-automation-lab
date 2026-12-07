# P0 — Self-host n8n (Docker + Postgres)

**Status:** Planned — next. This is the foundation: nothing else in this repo
runs in production without it.

## What it is

A Docker Compose setup running n8n backed by Postgres, with an encryption
key set, telemetry off, and backups in place. The production home for every
workflow in this repo.

## What it proves

- Docker and Docker Compose
- Postgres as n8n's backend database
- Environment and secrets hygiene (credentials in n8n's credential store,
  never in code or workflow JSON)
- Backups

## Stack

Docker · Docker Compose · Postgres · n8n

## Files

- `docker-compose.yml` — n8n + Postgres (lands here when built)
- `README.md` — this file
