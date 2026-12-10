---
name: write-stories
description: Turn a validated opportunity or PRD into a buildable backlog of independent, valuable, testable stories — Why-What-Acceptance (WWA), with acceptance criteria, priority, effort, and dependencies. Use when discovery has converged and it's time to produce work the factory can build, or when the user asks for user stories / a backlog. Produces the input to the factory seam, not the build itself.
---

# write-stories

The last discovery step: convert a validated opportunity/PRD into stories shaped so the **factory seam** can hand them straight to `/factory plan`. Usually invoked by the `product-discovery` brain after the adversarial gate.

## Format — Why-What-Acceptance (WWA)

Each story is **independent, valuable, testable**:

- **Why** — the strategic context / outcome this serves (one line; ties to the opportunity or OKR).
- **What** — the deliverable, user-facing ("As a {persona}, I {goal}, so that {outcome}" is fine for the What).
- **Acceptance** — testable criteria, one bullet each; these become the factory's acceptance tests.
- **Priority** — P0 / P1 / P2 (must / should / could).
- **Effort** — S / M / L (rough; maps to the effort label at the seam).
- **Dependencies** — which stories must merge first.

Story-map the set: must-have → should-have → nice-to-have. Group into an epic if 15+ stories.

## Map to the factory (the seam contract)

Produce the set so the seam can translate mechanically:

| WWA field | Factory target |
|---|---|
| Why + What + Acceptance | the `story-writer` contract (one-liner + acceptance criteria) |
| Priority / Effort (P/S-M-L) | an `effort-<level>` label (medium/high/xhigh) |
| Dependencies | Linear `blocks` relations |
| Persona-visibility / multi-persona note | flagged for the validator's contract check |

Stamp **`effort-xhigh`** on any story that is multi-file, a migration, or touches security / persona-visibility.

## Emit format (the seam drop)

Emit the backlog in the shape the factory already ingests — the `factory-inbox` **`type: plan`** manifest (parsed by the `factory-inbox` worker into express Linear issues):

```
---
type: plan
labels: [Feature]        # or Bug
inbox-source: <feature-slug>
---

## Stories

### S1
<the What — story one-liner>
why: <strategic context / the outcome this serves>
acceptance:
- <testable criterion>
- <testable criterion>
effort: medium|high|xhigh
target: prototype|design-system

### S2
<one-liner>
why: ...
acceptance:
- ...
depends on: S1
```

`### Sn` title → the issue one-liner; `acceptance:` → acceptance criteria; `depends on:` → Linear `blocks` relations; `labels:` → Feature/Bug. Stamp **`effort: xhigh`** on any multi-file / migration / security / persona-visibility story.

## Hand off to the factory (two paths)

- **Interactive (default, since discovery is in-session):** call **`/factory plan`** with the story list — it presents the stories for the user's approval (the single human gate) and stamps the `effort-<level>` label per story.
- **Session-less:** write the manifest to `.claude/factory-inbox/` (or `/factory-queue`); the heartbeat ingests it (veto hold, then auto-builds). *Note:* the inbox plan lane today defaults effort to `high`; if per-story `effort:` must be honored on this path, that's a one-line `factory-inbox` extension — otherwise prefer `/factory plan`.

The backlog is **transient** — it becomes Linear issues at the seam; do not keep a durable backlog file (Linear is the source of truth). A pointer in `feature-index.yaml` ties it to the feature's PRD.

## Anti-patterns
- ❌ Stories that aren't independently shippable (the factory builds them in parallel). ❌ Acceptance criteria that aren't testable. ❌ Writing a durable backlog doc instead of emitting to Linear. ❌ Everything P0.

## Related
`product-discovery` · `prd-writer` · `adversarial-gate` · `feature-factory` / `/factory plan` (the seam target)
