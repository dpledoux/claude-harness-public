# Harness manifest

The exact inventory of what is **generic harness** (lives here) vs. what stays in a
project. Seeded from `real-estate-deal-ecosystem/.claude` on 2026-06-03.

## The routing rule (what belongs here)

1. **"If I spun up an unrelated project tomorrow, would I want this verbatim?"** -> harness.
2. "Is it a fact/finding I'd *consult*, not a behavior?" -> **wiki** (not here).
3. "Does it only make sense for *this* product?" -> **project** (not here).
4. "Generic behavior, but this project needs a twist?" -> harness stays generic; the
   project adds a **local override** — never edit the harness for one project.

## agents/ (all 7 generic; persona/package assumptions read the project profile)

codebase-researcher, story-writer, spec-writer, backend-builder, frontend-builder,
test-verifier, implementation-validator

## skills/ (generic)

axi, bug-investigation, build-with-tests, component-design, customer-call-summary,
deep-research, doc-author, engineering-plan, factory-heartbeat, factory-inbox,
factory-init, factory-retro, feature-factory, persona-empathy, plan-html,
skill-auditor, skill-security-auditor, vendor-skill, verify-ui

> `doc-author` is the **generic** vendored (Mintlify, MIT) doc-writing skill — the engine the
> factory's `feature-factory` `docs` step runs in autonomous mode. The wiki keeps a same-named
> **local override** (`compile-wiki` contract + Obsidian voice) under its own `.claude/skills/`;
> that more-specific copy wins in the wiki, this generic base is inherited everywhere else.

## commands/ (generic)

factory, factory-ingest, factory-queue, plan, execute, new-feature, save-plan,
update-context

## hooks/ + safety/ (generic)

block-secrets, format-on-edit, typecheck-on-stop, vet-tool-call, wiki-before-web;
safety/telegram-bridge

## NOT here — stays in the project

- Domain skills: `domain-real-estate`, `mock-data-real-estate`
- Project artifact templates: `prd-writer`, `design-system-html`
- Per-project config: `factory.config.json`, `project-profile.yaml`
- Local agent overrides + archived persona agents (`agents/_archive/`)

## NOT here — belongs in the wiki (C:\AI Projects\wiki)

- Wiki machinery skills: `compile-wiki`, `poll-notebooklm`, `wiki-now`, `wiki-export`
  (the wiki *call path* — `wiki-lookup` skill + `wiki-before-web` hook — is global and
  ships here under skills/ + hooks/.)
