---
description: Walk each folder and refresh its CLAUDE.md doc index. Use after structural changes (new folders, new artifacts, renamed files) to keep context routing accurate so future sessions don't burn tokens on exploration.
---

# /update-context

You are auditing the CLAUDE.md routing across the workspace and updating any indexes that have drifted from the actual file system state.

## Why this matters

Per Hannah's team-OS theory: CLAUDE.md files act as **doc indexes**. They tell Claude what's in a folder so it doesn't have to spawn explore agents to find things. When the file system drifts from the index, Claude burns context searching for things it could have found instantly.

## Steps

### 1. Inventory the workspace

For each folder that has a CLAUDE.md (or should), list:
- The folder's actual contents (use `ls` / `tree`).
- The folder's CLAUDE.md (if exists).

Folders to check:
- Root (`.`)
- `product/`
- `engineering/`
- `design/`
- `analytics/`
- `plans/`
- `docs/`, `docs/domain/`, `docs/how-to/`, `docs/reference/` (the human-facing Diátaxis guides, if present)
- `prototype/` (just confirm README.md exists)
- `prototype/documentation/` (the as-built intent contract, if present — confirm it's routed in the root `CLAUDE.md`)

Also check the **agent front door** at the repo root: `llms.txt` and `AGENTS.md` (the agent render of the nav layer), if present.

### 2. For each folder, diff:

- **In CLAUDE.md but not on disk:** stale entry, remove.
- **On disk but not in CLAUDE.md:** missing entry, add.
- **Renamed:** update the link.

### 3. Update root CLAUDE.md

The root `CLAUDE.md` doc index points at the top-level folders' CLAUDE.md files. Confirm those links are all valid; also confirm the personas/MCPs sections are current (any new agents in `.claude/agents/`? Any new MCPs from `claude mcp list`?). Confirm the **agent front door** (`llms.txt`/`AGENTS.md`) and any new doc folders (`docs/how-to/`, `docs/reference/`, `prototype/documentation/`) are routed in the Doc index.

### 3b. Regenerate the agent front door (llms.txt / AGENTS.md)

If `llms.txt` exists, keep it in sync with the nav layer — it is the **agent render** of the same source the `CLAUDE.md` indexes are the per-folder view of (one source, many renders). When a structural change added a folder, a feature, a route, or a doc guide, update the matching section of `llms.txt` (and the thin `AGENTS.md` pointer) so a fresh agent still reaches every fact in one hop. Don't duplicate prose between `llms.txt` and the folder indexes — `llms.txt` links to them.

### 4. Update feature-index.yaml

For each feature in `product/PRDs/`:
- Ensure it's listed in `feature-index.yaml` with all its current artifacts (PRD, RFC, plan, mockup, etc.).
- Add `status:` if missing (planning / designing / building / shipped).

### 5. Report

Output a structured summary:

```markdown
## Context Update Report

### Files changed
- [path]: [what changed]

### Folders with no drift
- [folder]: ✓ in sync

### Suggestions
- [Anything that looks worth restructuring]
```

## When to run

- After completing a `/new-feature` chain (artifacts were just created).
- After any rename or reorganization.
- Before opening a PR that touched multiple folders.
- On a recurring basis (e.g., weekly during active development).
- **Automatically, on every factory ship** — invoked by the `feature-factory` `docs` ledger step in autonomous mode (below) so the nav layer self-heals without a human.

## Autonomous mode (the factory documentation step)

When the factory's `docs` ledger step runs this command **non-interactively** (no human in the loop), behave the same way with three differences — it must terminate in an action, never a question:

- **Apply safe fixes directly.** Add a missing index entry, remove a stale one, fix a renamed link, sync the `llms.txt` section for a new surface — these are unambiguous reconciliations; just make them.
- **Enqueue, don't ask.** For anything ambiguous (a restructure judgment call, an entry whose correct home is unclear, a drift you can't safely auto-resolve), file a tracked doc card via the No-Dead-End sink — `.claude/scripts/factory-enqueue.ps1 -Label system-health -DedupKey "docs-context-<issue-id>"` — instead of stopping for input. A human glances and routes it; the run continues.
- **Never block.** This step is non-blocking — it must not fail the feature it documents. Reconcile what you can, enqueue the rest, and exit cleanly.

This is what makes the nav layer self-heal on every ship (a deliberately-drifted index is auto-corrected on the next feature merge) with no new standing human touch.

## What this command does NOT do

- It does not summarize the *contents* of artifacts — only that they exist.
- It does not enforce a specific structure — it reconciles whatever exists with the index.
- It does not delete files — only updates indexes.
