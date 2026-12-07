# P2 — Job-alert & deadline tracker

**Status:** Planned.

## What it is

Watches Bdjobs for new roles → sends an alert when a matching role appears
→ reminds about upcoming deadlines → watches Gmail for employer replies.

## What it proves

- Scheduled triggers
- HTTP Request node and pagination (multi-page results)
- JSON parsing and data transformation
- Dedup of new vs already-seen roles
- Gmail API and notifications

## Stack

n8n · HTTP Request · Gmail

## Files

- `p2-job-alert-tracker.json` — exported n8n workflow (lands here when built)
- `README.md` — this file

No credentials are committed here. See the repo's `.env.example`.
