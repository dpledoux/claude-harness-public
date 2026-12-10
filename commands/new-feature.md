---
description: Kick off a new feature — PRD → RFC → engineering plan chain. Orchestrates product-manager, architect, and (optionally) designer agents end-to-end with checkpoints between each phase.
argument-hint: "<one-line feature description>"
---

# /new-feature

You are orchestrating the introduction of a new feature into the real estate deal ecosystem prototype. Drive the chain PRD → RFC → engineering plan, checking in with the user between each phase.

## Argument

The user has supplied a feature description: $ARGUMENTS

If `$ARGUMENTS` is empty, ask the user for a one-line feature description before proceeding.

## Phase 1 — Product framing (product-manager agent)

1. Spawn the `product-manager` agent with the brief: "Frame this feature as a PRD: $ARGUMENTS"
2. The PM agent will:
   - Read CLAUDE.md and `docs/domain/` for context.
   - Interview the user with AskUserQuestion to surface persona priorities, success metrics, and out-of-scope items.
   - Apply the `prd-writer` skill.
   - Save the PRD to `product/PRDs/{area}/{feature-slug}-prd.md`.
   - Update `feature-index.yaml`.
3. **Checkpoint:** Show the user the PRD path. Spawn `reviewer` to critique. Surface concerns and refine if needed. Proceed only after user signoff.

## Phase 2 — Design (designer agent) — IF the feature has new UI

1. Decide if this phase applies. If purely backend/infra, skip to Phase 3.
2. Spawn the `designer` agent with the brief: "Design this feature given the PRD: <path>"
3. The designer will:
   - Search refero for style + screen inspiration.
   - Update `design/design-system.html` if new tokens/components needed.
   - Build an HTML mockup at `design/mockups/{area}/{feature-slug}.html`.
   - Spec each new component with `component-design` skill.
4. **Checkpoint:** Show the user the mockup. Spawn `reviewer` to lens-check all 5 personas. Proceed only after user signoff.

## Phase 3 — Architecture (architect agent)

1. Spawn the `architect` agent with the brief: "Translate this PRD into an RFC + engineering plan: <PRD path>, <mockup path if any>"
2. The architect will:
   - Design Zod schemas first.
   - Surface trade-offs explicitly.
   - Write the RFC to `engineering/rfcs/{area}/{feature-slug}-rfc.md`.
   - Write the engineering plan to `engineering/plans/{area}/{feature-slug}.md` using the `engineering-plan` skill.
   - Self-review walk-through.
3. **Checkpoint:** Show the user the RFC and plan paths. Spawn `reviewer` to audit trade-off reasoning. Refine if needed. Proceed only after user signoff.

## Phase 4 — Implementation handoff

DO NOT auto-execute the plan. Implementation is a separate decision (compute cost, time investment).

Output:
```
Feature: $ARGUMENTS
PRD: product/PRDs/{area}/{feature-slug}-prd.md
Mockup: design/mockups/{area}/{feature-slug}.html (if UI)
RFC: engineering/rfcs/{area}/{feature-slug}-rfc.md
Plan: engineering/plans/{area}/{feature-slug}.md

Ready to implement. Run:
  > Use frontend-engineer to execute engineering/plans/{area}/{feature-slug}.md
```

## Conventions

- Slug is lowercase-hyphenated, derived from the feature description (e.g., "Document Vault" → `document-vault`).
- Product area: ask the user if ambiguous (e.g., "is this `deal-room`, `underwriting`, `pipeline`, or new?").
- Update `feature-index.yaml` at each phase as artifacts are produced.

## When NOT to use this command

- Bug fixes — use `bug-investigation` skill directly via `frontend-engineer`.
- Pure refactors — go straight to engineering-plan.
- Exploratory spikes — don't formalize; use a scratch session.
