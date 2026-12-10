---
name: doc-author
description: Write and maintain documentation in a human, non-AI-generated voice — vendored from Mintlify (MIT) with house overrides. Use when authoring or editing in-repo docs (Diátaxis how-to/reference guides under docs/), the agent front door (llms.txt / AGENTS.md / folder CLAUDE.md indexes), plan prose, or the as-built intent contract — and as the engine the factory's documentation step runs in autonomous mode. Triggers: "draft documentation", "improve this doc", "make this read less like AI", "update the docs for this change". NOT for grading a skill (use skill-auditor) or deciding what the wiki BELIEVES (that is compile-wiki).
---

# doc-author (vendored)

This skill is **vendored** from Mintlify (MIT) and kept current via the harness `vendor-skill` pattern. **Do not hand-edit the vendored file** — local changes go in the overlay.

1. **Read `doc-author.vendored.md`** — the upstream skill (authoritative on general doc-writing craft).
2. **Then apply `doc-author.overlay.md`** — the house overrides (human voice, Diátaxis discipline, one-source/many-renders, and the **autonomous-mode contract** the factory documentation step runs under). The overlay wins on any conflict.

Provenance + pin live in `doc-author.vendored.md.provenance.json`. Refresh with the harness drift-check (`skills/vendor-skill/update-vendored-skill.ps1`); land a refresh as a commit — never by hand-editing the vendored copy.

## Where it's used

- **Interactive** — authoring/editing in-repo `docs/` Diátaxis guides, the `llms.txt`/`AGENTS.md` agent front door, plan write-ups, or the intent contract (`*/documentation/*`).
- **Autonomous (the factory documentation step)** — the `feature-factory` `docs` ledger step runs this skill in autonomous mode on a human-facing/intent change: it updates the human `docs/` reference + a changelog entry and **opens a docs PR** (never direct-commits), documenting **only what the diff proves** and leaving a `TODO`/escalation for anything it cannot verify. See the overlay's "Autonomous mode" section for the exact contract.

A project may keep a more-specific override by adding a same-named `doc-author` skill under its own `.claude/skills/` (e.g. the wiki's Obsidian/compile-wiki overlay) — that local copy wins there; this harness version is the generic base every project inherits.
