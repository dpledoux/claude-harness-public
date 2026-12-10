# doc-author — house overlay (generic)

**Precedence:** the vendored upstream (`doc-author.vendored.md`, from Mintlify) is authoritative on doc craft; the items below override **only where they conflict.** This file carries the house deltas only — never re-copy upstream prose into it.

## Voice: sound human, not AI-generated
Strip the AI tells before finishing any doc:
- em-dashes used for drama, and the rule-of-three cadence ("fast, simple, and powerful")
- negative parallelism ("it's not just X, it's Y")
- inflated significance ("crucial", "vital", "a testament to", "in today's world")
- vague attribution ("studies show", "experts say", "it is widely known")
- AI vocabulary ("delve", "leverage", "robust", "seamless", "underscore", "tapestry")
- hedging filler and throat-clearing intros

Write plainly; second person; imperative when giving steps. Read it back — if no human would say it, cut it.

## Diátaxis discipline (separate the four purposes)
Never mix the four documentation types in one document:
- **Tutorial** — learning-oriented (a guided lesson). **How-to** — goal-oriented (steps for someone who knows what they want). **Reference** — information-oriented (dry, complete, look-up). **Explanation** — understanding-oriented (the why).
- A how-to that drifts into explanation, or a reference that tries to teach, serves neither reader. If a doc needs two purposes, split it.

## One source, many renders
Author the facts once. The **agent render** (`llms.txt` — terse, in-repo, links) and the **human render** (Diátaxis guides in `docs/`) are two views of the *same* source. When you update one, update the other from the shared facts — do not let a fact live in three files that drift. This is the anti-rot and anti-duplication mechanism. **Reference, don't inline** — link to the source of truth; don't paste its body.

## Honesty about current state
Document what is actually built, not what is intended. Where a behavior is mocked, partial, or unenforced, say so plainly (and, in an as-built contract, a documented rule with no enforcement is a finding, not a feature). Prototype honesty beats aspirational polish.

## Autonomous mode (the factory documentation step)
When the `feature-factory` `docs` step runs this skill non-interactively on a shipped change, the contract is strict:

- **Verify-only.** Document **only what the change's diff proves.** For anything you cannot verify from the diff + the as-built contract, write a `TODO(doc-author): <what to confirm>` and/or escalate a tracked doc card — never invent behavior, numbers, or screenshots.
- **Never direct-commit.** All output goes through a **docs PR** (a branch off `origin/main`, auto-merge enabled), never a push to a protected branch. This keeps a CI gate on generated content.
- **Scope to human-facing/intent changes.** Update the human `docs/` reference (the Diátaxis how-to/reference touched by the change) and add a one-line changelog entry. Do not churn docs for purely internal refactors.
- **Non-blocking.** A documentation failure must never block the feature it documents. On failure, enqueue a tracked doc card (the No-Dead-End sink) and stop cleanly.
- **Keep the renders in sync.** If the change altered the nav surface (a new folder, a new feature, a new route), refresh the agent render (`llms.txt` / the relevant `CLAUDE.md` index) as part of the same pass — that reconciliation is `/update-context`'s job; call it rather than re-deriving the index by hand.

## Scope
Use for authoring/editing **prose** — in-repo `docs/` guides, the `llms.txt`/`AGENTS.md` front door, `CLAUDE.md` indexes, plan write-ups, and as-built intent contracts. For skill-quality audits use `skill-auditor`; for what a knowledge base *believes* (revision, contradictions, provenance) follow that project's `compile-wiki` contract.
