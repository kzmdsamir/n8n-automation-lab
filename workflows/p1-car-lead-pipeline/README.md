# P1 — Car-business lead pipeline

**Status:** Live — running on self-hosted n8n (Render free tier) with
Supabase Postgres. Database tests pass (insert, dedup, bad-input
rejection, follow-up lookup) and Telegram alerts deliver.

## What it is

A Marketplace lead comes in → it is stored in Postgres (the system of
record, with a dedup key on buyer + car) → mirrored to Google Sheets for a
human-readable view → follow-up reminders and alerts go out on schedule →
failures land in an error queue instead of failing silently. Confirmed leads
sync to HubSpot (free tier) — that sync is a later sub-workflow, not part
of this build.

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

n8n · Postgres (Supabase) · Google Sheets · Telegram

## Files

- `p1-car-lead-pipeline.json` — the intake workflow (form → validate →
  Postgres upsert → Sheets mirror → Telegram alert)
- `p1-followup-reminder.json` — daily 09:00 Asia/Dhaka: due leads →
  Telegram reminder (one message per due lead)
- `p1-error-queue.json` — Error Trigger: failed executions → `error_queue`
  table → Telegram alert
- `schema.sql` — `leads` + `error_queue` tables (run once in the Supabase
  SQL editor; safe to re-run)
- `README.md` — this file

## How it works

### 1. Intake — `p1-car-lead-pipeline.json`

```
Form Trigger → Code (validate + normalise) → Postgres upsert → Google Sheets (disabled) → Telegram
```

- **Form Trigger** — public form: buyer name, phone, car (Succeed/Probox
  dropdown), offer in ৳ (optional), source, notes.
- **Code node (JavaScript)** — validates and normalises: trims strings,
  normalises the phone to `01XXXXXXXXX` (accepts `+880…`, `880…`, spaces,
  dashes), lowercases the car and rejects anything but `succeed`/`probox`,
  requires a positive whole-number offer when one is given, and sets
  `follow_up_due` to now + 24h. Invalid input throws — the error workflow
  catches it, so a bad submission never silently becomes a row. Why Code
  and not native nodes: one place holds all the rules; the native-node
  version would be a Set node plus several IF nodes for the same checks.
- **Postgres node** — `INSERT … ON CONFLICT (buyer_phone, car) DO UPDATE`
  with `RETURNING *`. A repeat submission for the same buyer + car updates
  the offer/notes instead of creating a duplicate row. `COALESCE` keeps
  the old offer when the new submission has none. All values are bound
  parameters (`$1…$8`), never interpolated into the SQL.
- **Google Sheets node — disabled.** Appends the row to the leads sheet
  (columns are created automatically from the lead fields on first write).
  It is off because the Google credential does not exist yet — enabling it
  later is one toggle plus one credential. The Telegram alert still fires
  while it is disabled.
- **Telegram node** — `🆕 New car lead` with name, car, offer and phone.

### 2. Follow-up — `p1-followup-reminder.json`

```
Schedule Trigger (daily 09:00 Asia/Dhaka) → Postgres (due leads) → IF (any rows?) → Telegram
```

Selects leads with `status IN ('new', 'contacted')` and `follow_up_due`
in the past, oldest first. The IF node sends nothing when there is nothing
due — no alert on a quiet day. One Telegram message per due lead.

### 3. Error queue — `p1-error-queue.json`

```
Error Trigger → Postgres (INSERT into error_queue) → Telegram
```

Any failure in the other two workflows is logged to `error_queue`
(workflow name, execution id, error message, full payload as JSONB) and
alerted on Telegram naming the workflow and the error. Set
`resolved = true` on a row once it is handled. **After importing, set
this workflow as the Error Workflow in the settings of the other two**
(workflow Settings → Error Workflow) — that is what routes their failures
here.

## Setup — n8n Cloud

### 1. Create the database tables

In the Supabase dashboard → SQL editor, run `schema.sql` once. It creates
`leads` (dedup key `UNIQUE (buyer_phone, car)`, index on `status`, partial
index on `follow_up_due` for open leads) and `error_queue`. Safe to re-run.

### 2. Create a free n8n Cloud account

No card needed. Then import the three workflows: Workflows → Import from
File, one file at a time. They import inactive — activate each one after
the credentials below exist.

### 3. Create the credentials (exact names matter — the workflows reference them by name)

- **Postgres - Supabase** (Postgres credential): host
  `db.<your-project-ref>.supabase.co`, port `5432`, database `postgres`,
  user `postgres`, password = the Supabase database password — paste it
  yourself in n8n, it never goes in this repo. SSL: the Supabase host
  requires it; n8n's Postgres credential turns SSL on by default.
- **Telegram - KZ alerts** (Telegram credential): create a bot with
  BotFather, paste the bot token. The chat ID is already set in all three
  workflows to kz's Telegram (@kzsamir).
- **Google Sheets - KZ** (Google Sheets OAuth2 credential): optional, only
  needed to enable the Sheets node. Create a sheet named e.g.
  `KZ Motors — Car Leads` with a tab called `leads`, pick it in the node,
  then set the node Enabled.

### 4. Point the error workflow at the other two

In the intake and follow-up workflows: Settings → Error Workflow → select
`P1 — Error queue (log + alert)`, save.

## Test checklist

Run these before calling P1 done. Each one is a real execution, not a
dry run.

1. **Happy path** — submit the form with a test lead (your own number,
   car `succeed`, offer `600000`) → row appears in Postgres → Telegram
   alert arrives with the right name, car, offer and phone.
2. **Dedup** — submit the same buyer + car again with a different offer →
   still one row in Postgres, offer updated, `updated_at` moved.
3. **Bad input** — submit with a wrong phone (`12345`) or a wrong car →
   no row in Postgres, an entry appears in `error_queue`, Telegram gets
   the `🚨 Workflow error` alert naming the intake workflow.
4. **Follow-up** — set a test lead's `follow_up_due` to yesterday in
   Supabase, run the follow-up workflow manually (Execute Workflow) → one
   Telegram message lists that lead; run it again with nothing due → no
   message.
5. **Sheets (after enabling)** — submit a lead → the row appears in the
   `leads` tab as well as in Postgres.

No credentials are committed here. See the repo's `.env.example`.
