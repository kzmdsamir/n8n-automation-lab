# n8n Automation Lab

Production n8n workflows built for real use — not tutorials. Each workflow
solves a job I actually do, ships as exported JSON with docs, and reports a
measured before/after number.

## Why this repo exists

The single most-asked skill in the AI Automation roles I'm targeting is n8n
(n8n / Make / Zapier, REST APIs, webhooks, error handling, retries, LLM steps
with human approval). This repo is how I learn it: one real workflow at a
time, each one running on a real problem.

## Projects

1. **Car-business lead pipeline** — Marketplace lead → Google Sheets CRM →
   follow-up reminders + alerts + error queue. Status: building.
2. **Job-alert & deadline tracker** — Bdjobs watch → new-role alerts,
   deadline reminders, Gmail reply watch.
3. **AI lead classifier** — LLM step classifies buyer messages, extracts the
   offer, drafts a reply for human approval.
4. **Doshomik GitHub notifier** — webhook alerts on team activity.
5. **Showroom outreach tracker** — call results → sheet → auto-tally.
6. **Advice-video pipeline** — video → transcript → advice sheet.
7. **Self-hosting notes** — Docker Compose (n8n + Postgres), backups.

## How each workflow ships

- `workflows/<name>.json` — exported n8n workflow
- `workflows/<name>/README.md` — what it does, architecture, how to run it,
  and the measured result (time saved, leads missed: before vs after)
- `.env.example` — never real credentials

## Stack

n8n (Docker, self-hosted) · Google Sheets · Gmail · GitHub · JavaScript
expressions · OpenAI / Claude APIs (LLM steps)

## Status

Work in progress — one project at a time, depth over stubs.
