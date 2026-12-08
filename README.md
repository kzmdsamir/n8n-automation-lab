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

Built in order — one at a time, depth over stubs. The order comes from a
deep dive into 13 live n8n / AI-automation listings (Dec 2026): the market
asks for n8n + REST/webhooks + LLM steps with human approval + error
handling, and the scarcest named skills are idempotency, structured outputs
and human-in-the-loop — so every workflow here ships with those.

0. **[Self-host n8n (Docker + Postgres)](workflows/p0-self-host-n8n/README.md)** — the foundation. Nothing else
   runs in production without it. Status: documented — compose file + guide in its folder; the live instance runs on Render (free tier) with Supabase Postgres.
1. **[Car-business lead pipeline](workflows/p1-car-lead-pipeline/README.md)** — Marketplace lead → Postgres (system of
   record, dedup key) → Google Sheets mirror → follow-up reminders + alerts
   + error queue; confirmed leads sync to HubSpot (free tier). Status: live —
   intake, dedup, follow-up and error-queue tests pass, Telegram alerts
   deliver; Sheets mirror and HubSpot sync are the next steps.
2. **[Job-alert & deadline tracker](workflows/p2-job-alert-tracker/README.md)** — Bdjobs watch → new-role alerts,
   deadline reminders, Gmail reply watch.
3. **[AI lead classifier](workflows/p3-ai-lead-classifier/README.md)** — LLM step classifies buyer messages, extracts the
   offer, drafts a reply for human approval.
4. **[RAG Q&A workflow](workflows/p4-rag-qa/README.md)** — car knowledge base (FAQs, specs, showrooms) →
   embeddings → vector store → answers buyer questions with sources.

The showroom outreach tracker lives inside project 1 as a reporting
sub-workflow, not a standalone project.

## How each workflow ships

- `workflows/<name>/` — one folder per project, holding the exported
  workflow JSON and its README
- `workflows/<name>/README.md` — what it does, architecture, how to run it,
  and the measured result (time saved, leads missed: before vs after)
- Test checklist per workflow (happy path + 3 failure cases, actually run)
- `.env.example` — never real credentials

## Stack

n8n (Docker, self-hosted) · Postgres · Google Sheets · Gmail · GitHub ·
HubSpot · JavaScript expressions · OpenAI / Claude APIs (LLM steps)

## Status

P0 documented, P1 live, P2–P4 planned — one project at a time, depth over stubs.
