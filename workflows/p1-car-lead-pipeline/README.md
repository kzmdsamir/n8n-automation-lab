# P1 — Car-business lead pipeline

**Status:** Planned.

## What it is

A Marketplace lead comes in → it is stored in Postgres (the system of
record, with a dedup key on buyer + car) → mirrored to Google Sheets for a
human-readable view → follow-up reminders and alerts go out on schedule →
failures land in an error queue instead of failing silently. Confirmed leads
sync to HubSpot (free tier).

The showroom outreach tracker lives here as a reporting sub-workflow (call
results → sheet → weekly tally), not as a standalone project.

## What it proves

- n8n core: triggers, nodes, expressions
- Google Sheets API and HubSpot CRM integration
- Scheduled triggers, error handling and retries
- Monitoring and alerts
- Idempotency: dedup keys and upserts in Postgres
- Real production use, with before/after numbers

## Stack

n8n · Postgres · Google Sheets · HubSpot · Gmail

## Files

- `p1-car-lead-pipeline.json` — exported n8n workflow (lands here when built)
- `README.md` — this file

No credentials are committed here. See the repo's `.env.example`.
