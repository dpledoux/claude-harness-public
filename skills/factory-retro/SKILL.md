---
name: factory-retro
description: The factory's self-improvement engine. Mines the factory-metrics log of validator loop-backs and Blocked escalations for recurring failure patterns, AUDITS the Z1 vetting log (z1-review.log) for whether its auto-denies were right and which risky asks recur, REFLECTS on what recent merges got right/wrong, and reviews the deferred plan items against their triggers — then proposes concrete edits to CLAUDE.md rules, agent output-contracts, skills, and memory so the agents get measurably better. Runs manually or on a weekly schedule (the heartbeat launches it); a scheduled run writes proposals to a dated log for review, never auto-applies.
---

# factory-retro

The factory tunes itself. Every time the validator loops a story back to a builder, or a story gets `blocked`, that's a signal: an agent contract, a CLAUDE.md rule, or a skill is missing something. This skill turns those signals into permanent fixes — the expert knowledge that "lives in the agents, not in people."

## Input: the metrics ledger

`.claude/factory-metrics.jsonl` — one JSON record per loop event, appended by the orchestrator (`feature-factory`) whenever it loops a Critical/verify failure back or escalates to `blocked`:

```json
{"ts":"2026-05-29T...","issue":"REA-12","step":"validate","severity":"critical","agent":"backend-builder","criterion":"manual endpoint tenant check","root_cause":"persona-visibility check imported but not called","loop":2}
```

## Read the raw transcripts, not just the metrics

The metrics ledger is structured *symptoms*; **~80% of the signal is in the raw session transcripts.** A per-issue retro reads the issue's JSONL transcript and flags **doom-loops** — the same tool called 3× in a row with no change, or many tools fired at once — plus the points where the agent's judgement diverged from what the story needed. Fan out one sub-agent per transcript window if it's large.

## Input 2: the vetting loop (`z1-review.log`)

The Z1 vetting hook records EVERY verdict (allow / auto-deny / escalate) to **`z1-review.log`** (sibling of the live hook — the project's `.claude/safety/z1-review.log`; also check `~/.claude/safety/z1-review.log`). Nothing else reads it, so today it is a pure sensor with no actuator. **The retro is that actuator.** This is what makes the broad necessity-test **auto-DENY safe**: an auto-denied action never reaches the human in the moment, so the retro is the batched review that proves the call was right — and the loop that teaches the agents to stop triggering it.

Each line is `{ts, issue, model, verdict, action}` (`verdict` ∈ `allow` / `deny` / `escalate` / `escalate(error:…)`). Do THREE things:

1. **Confidence audit (the one-way-door safety net).** Sample the period's **auto-denies** (`verdict:"deny"`). From each `action`, judge: was denying correct? A clean sample logs a confidence note (`{"kind":"vetting-confidence","period":"…","sampled":N,"wrong":0}` appended to the metrics ledger). ANY questionable auto-deny → file a `from-retro` proposal to **reclassify that class** (tighten the pattern, or move it from the deterministic floor back to `escalate`). Watch especially for `escalate(error:…)` runs — a silently-erroring reviewer is the "every flag hits my phone, or nothing does" failure.
2. **Recurring ASK → upstream agent fix (the "train them not to ask" edge).** Cluster repeated escalates/denies by command shape (e.g. "workers keep trying `gh auth switch` on rebased branches"). For a shape recurring across ≥2 issues, propose a concrete edit to the **cheapest upstream layer** — the builder agent instructions (`.claude/agents/<agent>.md`), root `CLAUDE.md`, or `build-with-tests` — so the agent stops generating the ask at all. (A denied ask the agent keeps making is wasted loops; fix the source, not the symptom.)
3. **Recurring ALLOW → widen the safe-list (the latency edge).** Cluster commands the reviewer keeps **allowing**. A shape allowed ≥N times is a safe-list gap: propose adding it to the project `risk-policy.json` `bashSafe` (or the hook pre-filter) so it stops paying the reviewer round-trip. This is the monotonic-toward-cheap counterpart — it shrinks how often the Opus reviewer runs.

File each as a `from-retro` card via `factory-enqueue.ps1` exactly like the failure-pattern proposals below, dedup-keyed by the **pattern's identity** (the command shape, or target file + rule), never the date. As always: the retro **proposes**; it never edits the vetting policy or agent contracts itself (and per the selfConfig lock, a vetted session *cannot*).

## Input 3: the per-context memory (`factory-memory/<pkg>.json`) — the "why"

`.claude/factory-memory/<target-package>.json` is a **formal clustering input, not just a write target.** The metrics ledger record carries only the symptom and a `loop` count — the *root cause* of a loop-back (a test-authoring bug, an infra-auth flail, a genuine product defect) lives in the per-issue breadcrumb the micro-retro wrote here. **Load it alongside the metrics ledger and cluster on it.** A retro that mines only `factory-metrics.jsonl` mis-attributes: a loop whose breadcrumb says "scoped `getByRole` wrong" or "gh-auth shim" gets blamed on the product/ARIA layer it superficially touched. Read the breadcrumb before assigning a cluster a root cause; when the metrics symptom and the memory "why" disagree, the memory wins.

## Closed loop: per-context memory → inject into the next builder

The retro writes its learnings into **per-context memory files** (a general one + per-area/per-stack, e.g. `.claude/factory-memory/<area>.md`) as durable breadcrumbs (`tried X / found bug Y / fix ✓` — prefer JSON for machine-written state; models overwrite markdown). The loop only **closes** when the **orchestrator injects the relevant memory into the next builder's context** for that area — that's what makes the factory improve with no human in the loop (the CASE pattern). *(The injection step is an orchestrator/heartbeat change — see the plan's Snags: it needs a soak run to prove it actually fires.)*

## What a retro does

1. **Load** `factory-metrics.jsonl` (skip if absent/empty).
2. **Cluster** records by `root_cause` / `agent` / `criterion`. Look for patterns that recur across ≥2 stories (e.g., "frontend-builder repeatedly ships without an error state", "spec-writer repeatedly omits persona-visibility on new endpoints").
3. **For each recurring pattern, propose ONE concrete prevention edit**, targeted at the cheapest layer that would have caught it:
   - a new **CLAUDE.md** prohibition/rule,
   - a tightened line in an **agent** output-contract or behavior section (`.claude/agents/<agent>.md`),
   - a **skill** addition (e.g. `build-with-tests` gate item),
   - a **memory** entry (durable user/feedback/project fact).
4. **Present the proposed diffs for approval** — this skill proposes; the human (or a deliberate autonomous run) applies. Never silently rewrite contracts. **A scheduled/autonomous run must ALSO file each proposal as a tracked `from-retro` card** (see Cadence) so no proposal dead-ends in a log nobody re-opens.
5. After applying, note in the metrics log which pattern was addressed so the next retro can measure whether loop-count for that cause drops.

## Reflection — learn from what worked, not just what failed

Failure-mining only sees loop-backs. Also **reflect** on the period's activity to catch learnings the metrics log never recorded:

1. **Review recent merges** (`git log --since="<period>"` on `origin/main`, the merged Linear issues). For each notable one ask: what assumption held, what *nearly* broke (a near-miss the validator caught on cycle 1), what pattern is worth promoting into a contract *before* it becomes a recurring failure.
2. **Append reflection records** to the metrics log so the next retro can build on them:
   `{"ts":"…","kind":"reflection","period":"…","note":"spec-writer's change-class label is reliably right; promote it from guidance to a required field"}`
3. Turn a strong reflection into the same kind of proposed edit as a failure pattern (cheapest-layer prevention).

## Deferred-items review — close the loop on the plan

The synthesis plan (`plans/2026-06-01-agentic-excellence-synthesis.html` §X) lists gated items with explicit **triggers**. Each retro, check whether any trigger has now fired and surface it:

- **Driver model + parallelism (§D/Z2):** has Phase-3 billing data accumulated AND is §Z1 stable? → propose revisiting.
- **Express-lane (§Z4):** have ≥3–5 features merged with cycle-time data showing ceremony is the bottleneck? → propose designing it.
- **docs→skill-memory, operator stack, skill-security-auditor:** are their dev-core / import preconditions met?

- **Scaffold-fitness (B5):** which harness component now only patches a model weakness that's gone (per-issue context-resets, forced sprint-decomposition, an over-frequent eval cadence)? Propose stripping it — eval-gated. And ask every retro: **did each agent's prompt shrink or grow vs last version?** Growth needs a reason; default is prune.
- **Eval-saturation:** which passing tests no longer discriminate? When a score stops being actionable, update the *eval*, not the agent.

This is the forcing function that keeps deferred work from rotting in memory.

## Cadence

- **Per-issue (the continuous core — preferred):** run a lightweight retro as the **final step of every issue's pipeline** (after merge), so learnings are captured proactively — **no human has to read a retro log.** It reads that issue's raw transcript, updates the per-context memory, and the orchestrator injects relevant memory into the next builder. This is the CASE shape; it's what makes self-improvement automatic instead of remembered.
- **Manually** after every few stories, or
- **Weekly, autonomous (the cross-issue aggregate):** the heartbeat launches a detached retro session (timestamp-gated, ~once / 7 days). A scheduled run **writes its findings + proposed diffs + reflections to `.claude/logs/factory-retro-<YYYY-MM-DD>.md`** (the full-diff record) and never applies them — the human reviews and applies deliberately. **It then files each proposal as a tracked `from-retro` Linear card**, so the proposal lands on the board instead of dead-ending in a dated log the human has to remember to open (No-Dead-End: a proposal that only ever sits in a log file is a dead end — `sensor-to-actuator`). For each proposal:

  ```
  powershell -NoProfile -File .claude/scripts/factory-enqueue.ps1 `
    -Label from-retro -DedupKey "retro-<stable-pattern-slug>" `
    -Title "<one-line proposal>" `
    -Body "<cheapest-layer + rationale + pointer to factory-retro-<date>.md>"
  ```

  The `-DedupKey` MUST key off the **pattern's identity** (its root-cause cluster, or the target file + rule), **never the date** — so a proposal that recurs week over week updates the one open card instead of spawning a new one each run (idempotent, exactly like the evidence-check's `escalate-<check>` cards; `factory-enqueue.ps1` create-or-noops on the key). `from-retro` carries **no `factory` label**, so the heartbeat never auto-builds it — you triage and opt-in to build, preserving the single plan-level gate. When you later apply or reject a proposal, close its card; if the pattern recurs the next retro re-opens a fresh one. The heartbeat sends a one-line Telegram notice that a retro is ready. Pairs with `cursor-team-kit:weekly-review`.

## Why this matters

The loop-guard (cap 3 cycles → `blocked`) stops runaway cost on a single story. This skill removes the *cause* so the loop stops happening at all. Over a few weeks, `factory-metrics.jsonl` becomes a record of every assumption the agents got wrong — and the agents get measurably better.

## Related
- `feature-factory` — writes the metrics ledger on each loop-back/escalation.
- `build-with-tests`, the agent contracts in `.claude/agents/`, and root `CLAUDE.md` — the targets of proposed edits.
- `.claude/scripts/factory-enqueue.ps1` — the No-Dead-End action sink; the retro files each proposal here as a `from-retro` card (the evidence-check uses the same script for `system-health` integrity alerts + self-close + chronic-heal).
