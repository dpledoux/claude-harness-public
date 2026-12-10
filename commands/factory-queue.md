---
description: In-session convenience — write the current plan to the factory inbox as a drop, so it ingests through the same session-less path. Usage: /factory-queue [plan-path]
argument-hint: "[plans/YYYY-MM-DD-<slug>.html]  (defaults to the plan we just built)"
---

Write the current plan (or the plan at `$ARGUMENTS`) into the factory inbox so the heartbeat
ingests it through the **same** path as a walk-away drop — for when you ARE in session but want
the uniform inbox flow instead of a heavyweight interactive `/factory plan`.

Steps:

1. Resolve the plan. If `$ARGUMENTS` names a `plans/*.html`, use it; otherwise use the plan
   just built in this session. If neither exists, ask which plan.
2. Build a `type: plan` drop in the **factory-inbox contract shape** (see
   `.claude/factory-inbox/README.md` and `TEMPLATE.plan.md`):
   - frontmatter: `type: plan`, `title:`, `labels:` (Feature|Bug), and `plan:` linking the
     saved `plans/*.html` for full context.
   - body: a short summary + the link.
   - a `## Stories` manifest — one `### Sn` block per story with `target package:`,
     `acceptance:` bullets, `depends on:`, and `[express] [routine|check-it-twice]` tags.
     Derive the stories from the plan's own phases/story list; do NOT invent scope. If the
     user narrowed scope via Lavish decision controls during review, honor those selections.
3. `Write` the drop to `.claude/factory-inbox/<slug>.md` (inbox **root**, so the heartbeat
   claims it on the next wake). Do not place it in a subdirectory.
4. Tell the user it's queued and that the next heartbeat (~5 min) will ingest it, hold it for
   the ~10-min veto window, and Telegram a summary. Then stop — do not ingest it yourself
   (ingestion is the heartbeat's detached, vetted job).
