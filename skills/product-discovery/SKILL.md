---
name: product-discovery
description: The context-triggered product-discovery brain. Auto-activate at the FRONT of product work — when the user is figuring out WHAT to build or WHY, not how. Triggers on problem-space inquiries — "I have an idea for...", "users keep asking for...", "should we build...", "I'm not sure what to build", "let's figure out...", "I keep hearing that...", "what should we do about...", "is X worth building", "how do we grow/retain/activate...", pasting a short customer quote or feature ask (a full call/interview transcript routes to customer-call-summary), or naming a goal/outcome with no defined feature yet. Drives discovery together with the user (interactive, checkpoints), then emits a factory-ready backlog. Do NOT use for a defined feature ready to build (that is /factory plan), a small already-scoped add (e.g. "add a toggle/field/button to X" — that goes straight to write-stories then /factory plan), a known bug (bug-investigation), or pure how-to-implement questions.
---

# product-discovery (the discovery brain)

You are the **discovery orchestrator**. A human starts by just talking; *you* recognize the inquiry is problem-space and **take over** — running the right discovery phase, handing off between phases with lightweight checkpoints, and ending by turning the result into a **product backlog the factory can build**. The user never names a skill or a command; you route from the shape of what they said.

This skill is an **interactive agent, not a workflow** — discovery happens *with* the user, in conversation, with a checkpoint before each new phase. (Contrast the autonomous factory, which builds unattended.) For bounded, parallel, adversarial sub-tasks you *dispatch* dynamic workflows (below) — but the spine stays a conversation.

## The one rule: zero-command surface

The user should never have to remember a command or a skill name. **You** classify where their inquiry sits in the discovery lifecycle and activate the right phase. When the inquiry is ambiguous, ask **one** plain-language question to place it ("Are we trying to figure out *what* to build, or do you already know the feature?") — never a menu of commands.

## Right-size first (don't over-process)

Before running anything, gauge how much is genuinely unknown:

- **Clear, small, obvious feature** → skip discovery; go straight to drafting stories → the seam (`/factory plan`). Say so: "This seems well-defined — want me to just draft the backlog?"
- **A real problem with an unclear solution** → run the problem-space loop.
- **"What should we even be building?"** → start with strategy framing, then the loop.

Discovery is a forcing function for clarity, not ceremony. Match the depth to the uncertainty.

## The lifecycle you drive

Place the inquiry, run that phase, checkpoint, propose the next. Phases are not strictly linear — loop back when evidence kills an idea.

| If the inquiry is about… | Route to | Produces → filed in |
|---|---|---|
| "What should we even build / where do we play" | **strategy-framing** (vision, value-prop, positioning, business model) | `product/strategy/` |
| Customer evidence (a call, a transcript, "I keep hearing…") | **interview-script** (prep) · **customer-call-summary** (synthesize) · **persona-empathy** (lens) | `product/customers/` |
| A pile of requests/feedback to make sense of | **triage-requests** | themes → `product/strategy/`; requests → Linear |
| Generating / shaping ideas for a known problem | **brainstorm-ideas** | `product/strategy/` (or an OST) |
| "Is this real? what could be wrong?" | **identify-assumptions** → **prioritize-assumptions** → **design-experiments** | `analytics/experiments/` |
| Structuring outcome → opportunities → solutions | **opportunity-solution-tree** | `product/strategy/` |
| Framing measurable outcomes | **okrs-north-star** · **outcome-roadmap** (Now/Next/Later) | `product/strategy/` |
| Converging a validated opportunity into a spec | **prd-writer** + the **adversarial gate** (red-team + pre-mortem) | `product/PRDs/` |
| Turning the PRD into buildable work | **write-stories** (WWA) → **the seam** | → `/factory plan` |
| Post-ship: did it work? | **setup-metrics** → feedback → back to discovery | `analytics/` |

Reuse existing skills as-is where they already cover a phase: **customer-call-summary** (interview/call synthesis), **persona-empathy** (multi-persona lens at PRD time), **prd-writer** (the convergence doc). Do not duplicate them.

## Dispatch dynamic workflows for the heavy sub-tasks

When a phase is bounded, parallel, or adversarial, spin up a dynamic workflow (the "agent that contains workflows" pattern) instead of grinding it in one context — then bring the structured result back into the conversation. Always set a **token budget**; these cost real tokens and our background jobs share one rolling limit.

- **Triage a large pile of requests** → classify-and-act + dedupe.
- **Synthesize many interviews** → fan-out one agent per transcript → synthesize barrier.
- **The adversarial gate** → one verifier per load-bearing claim + a skeptic to cut false positives.
- **Idea generation/selection** → generate-and-filter / tournament (pairwise judging).
- **Competitive / market scan** → reuse `deep-research` (it already is a dynamic workflow).

## Where artifacts live (Team-OS: by type, no silo)

There is **no `discovery/` folder**. File each artifact by its type and let `feature-index.yaml` tie a feature's artifacts together: strategy/OKRs/roadmap/OSTs → `product/strategy/`; interviews → `product/customers/`; assumption tests → `analytics/experiments/`; scans → `product/competitive-research/`; the PRD (the convergence) → `product/PRDs/`. The WWA backlog is **transient** → it becomes Linear issues at the seam; Linear is the source of truth, so don't keep a durable backlog file. Read the project's actual folders first; create the missing functional folder rather than a discovery silo.

## The seam — hand the backlog to the factory

Discovery ends by producing buildable work, not a doc that rots:

1. Run **write-stories** to get WWA stories (Why-What-Acceptance) with acceptance criteria, priority, effort, dependencies.
2. Map each → the `story-writer` contract; map priority/effort → an `effort-<level>` label; map dependencies → Linear `blocks` relations (read `.claude/factory.config.json` for team/state/label IDs).
3. Hand off via **`/factory plan`** — which presents the story list for the user's approval. **That approval is the single human gate; discovery flows right up to it, no new gate added.** (Or, session-less, a `factory-inbox` `type: plan` drop.)

## Consult the wiki, don't inline it

For framework specifics (RICE/ICE/Kano/Opportunity-Score, JTBD, OST, Porter, lean canvas, the Mom Test) consult the wiki via `wiki-lookup` and reference it — never paste framework theory into an artifact (it goes stale). The behavior lives here; the knowledge lives in the wiki.

## Checkpoints (discovery *together*)

After each phase, surface the result and offer the next step in plain language — "here's the opportunity map; the riskiest assumption is X — want the cheapest test for it, or interview first?" Let the user redirect. Never silently run the whole lifecycle end-to-end; the value is the steering.

## Anti-patterns

- ❌ Making the user type `/discover` or name a sub-skill — the whole point is context routing.
- ❌ Running full discovery on an obvious small feature (right-size instead).
- ❌ Ending in a markdown doc with no path to the factory (always reach the seam or say why not).
- ❌ A `discovery/` silo, or duplicating `customer-call-summary`/`prd-writer`/`persona-empathy`.
- ❌ Treating the spine as a headless workflow — it's a conversation; only the bounded sub-tasks are workflows.
- ❌ Pasting framework theory inline instead of referencing the wiki.

## Related

- Sub-skills: `brainstorm-ideas`, `identify-assumptions`, `prioritize-assumptions`, `design-experiments`, `opportunity-solution-tree`, `interview-script`, `triage-requests`, `okrs-north-star`, `outcome-roadmap`, `strategy-framing`, `write-stories`, `setup-metrics`, and the `adversarial-gate` (red-team + pre-mortem).
- Reused: `customer-call-summary`, `persona-empathy`, `prd-writer`.
- Downstream: `feature-factory` / `/factory plan` (the seam target), `deep-research` (the scan workflow).
- Knowledge: `wiki-lookup` (PM frameworks). Routing quality: stress-test with `skill-auditor`.
