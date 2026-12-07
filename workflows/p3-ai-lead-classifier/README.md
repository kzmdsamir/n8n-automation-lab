# P3 — AI lead classifier

**Status:** Planned.

## What it is

An LLM step reads an incoming buyer message, classifies it, extracts the
offer amount, and drafts a reply — then a human approves the draft before
anything is sent. Nothing goes out without human approval.

## What it proves

- LLM API integration (OpenAI / Claude)
- Structured outputs (offer-amount extraction)
- Human-in-the-loop approval
- Prompt design and classification

## Stack

n8n · OpenAI / Claude APIs

## Files

- `p3-ai-lead-classifier.json` — exported n8n workflow (lands here when built)
- `README.md` — this file

No credentials are committed here. See the repo's `.env.example`.
