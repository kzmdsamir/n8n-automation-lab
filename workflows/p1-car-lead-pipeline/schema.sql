-- P1 — Car-business lead pipeline: Postgres schema
-- Runs on Supabase Postgres 15 (SQL editor) or any Postgres 13+.
-- Run once. Safe to re-run: CREATE TABLE / CREATE INDEX IF NOT EXISTS.
-- No secrets in this file.

-- Leads: Postgres is the system of record. Google Sheets is only a
-- human-readable mirror of the same rows.
CREATE TABLE IF NOT EXISTS leads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  buyer_name TEXT NOT NULL,
  buyer_phone TEXT NOT NULL,
  -- 'succeed' or 'probox', lowercased by the intake workflow's Code node.
  car TEXT NOT NULL,
  -- Offer in taka. NULL means the buyer has not made an offer yet.
  offer_amount INTEGER,
  -- Where the lead came from: 'form' by default, or e.g. 'facebook',
  -- 'whatsapp', 'walk-in'.
  source TEXT NOT NULL DEFAULT 'form',
  -- 'new' | 'contacted' | 'viewing' | 'closed' | 'lost'
  status TEXT NOT NULL DEFAULT 'new',
  -- Set by the intake workflow to now + 24h. The follow-up workflow
  -- reminds about leads whose follow_up_due has passed.
  follow_up_due TIMESTAMPTZ,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- Set to now() by the intake upsert on every repeat submission.
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- DEDUP KEY: one row per buyer + car. A repeat submission for the same
  -- buyer and car updates the existing row (upsert) instead of creating
  -- a duplicate — that is the idempotency guarantee for this pipeline.
  UNIQUE (buyer_phone, car)
);

-- Follow-up lookups filter on status.
CREATE INDEX IF NOT EXISTS leads_status_idx ON leads (status);

-- The daily follow-up query only cares about open leads whose
-- follow-up time has passed, so the index only covers those rows.
CREATE INDEX IF NOT EXISTS leads_follow_up_due_idx ON leads (follow_up_due)
  WHERE status IN ('new', 'contacted');

-- Error queue: every workflow failure lands here instead of failing
-- silently. The error workflow inserts one row per failed execution
-- and alerts on Telegram; set resolved = true once it is handled.
CREATE TABLE IF NOT EXISTS error_queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workflow_name TEXT NOT NULL,
  execution_id TEXT,
  error_message TEXT,
  -- Full error context as JSON (trigger payload).
  payload JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved BOOLEAN NOT NULL DEFAULT false
);
