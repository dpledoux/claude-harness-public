---
description: Ingest ONE factory-inbox drop file into Linear work. Invoked by the heartbeat's detached vetted session — not for interactive use. Usage: /factory-ingest "<abs path to ingesting/<name>.md>"
argument-hint: "<absolute path to .claude/factory-inbox/ingesting/<name>.md>"
---

Invoke the **`factory-inbox`** skill and act as the ingestion worker for the single drop file
at this path:

`$ARGUMENTS`

Follow the skill exactly: read + validate the file, route by `type:` (plan → express stories ·
goal → full pipeline · research → research-lane), create the Linear work, write the veto hold
file(s), finalize the drop into `processed/` (or `failed/` on any error), and queue the Telegram
summary into `.outbox/`. You create Linear issues only — you never build code, run specs, open
PRs, or touch git branches. Use the durable Linear IDs from the skill. Fail closed: a malformed
file lands in `failed/` with a `.error` note and a Telegram, never half-created issues.
