# P4 — RAG Q&A workflow

**Status:** Planned.

## What it is

A car knowledge base (FAQs, car specs, showroom list) → embeddings →
vector store → an AI Agent answers buyer questions with sources, grounded
in the knowledge base instead of guessing.

## What it proves

- RAG: retrieval-augmented generation
- Vector databases and embeddings
- AI Agent node in n8n
- Grounded answers with sources

## Stack

n8n · Embeddings · Vector store · LLM API

## Files

- `p4-rag-qa.json` — exported n8n workflow (lands here when built)
- `README.md` — this file

No credentials are committed here. See the repo's `.env.example`.
