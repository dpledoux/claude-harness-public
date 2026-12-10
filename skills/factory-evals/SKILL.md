---
name: factory-evals
description: The factory's eval + error-analysis practice — the keystone that makes every other harness improvement measurable. Use to build/run evals over the factory's OWN outputs (did a story actually satisfy its criteria?), to run error-analysis on factory traces, and to gate auto-merge on evidence. Auto-invoke when setting up evals, reading factory traces, or deciding whether a harness change helped.
---

# factory-evals

"In 2026 the eval suite, not the feature, is the unit of trust." Models and frameworks churn in weeks; an eval — your encoded understanding of what *good* looks like — is the durable moat. This is the measurement layer the rest of the backlog is gated on (B8 auto-merge, B5 scaffold-stripping, B3 evaluator, B16 retro all need it to prove they helped).

> **Status:** practice + structure defined here; **running it needs real factory-run volume** (a trace corpus). Until a soak run exists, set up the structure and the 5 starter scenarios; populate from real traces as they arrive.

## An eval is three things (data → task → score)

1. **Data** — inputs (optionally with ground-truth expected output).
2. **Task** — the thing under test (one agent call … a full factory issue) producing an output.
3. **Score** — a function `(input, expected, output) → [0,1]`, **normalized 0–1** so this week's run is comparable to next month's.

Version them in **`eval-suite/`** in the target project (next to the code they grade), one folder per failure-mode/criterion.

## A "basic eval" is 5 scenarios — start there, don't wait for a platform

NL assertions + an LLM-judge (or code check) over the **git-diff / file-system state before-and-after** a factory issue runs. Example: "after this story, an MSW persona-visibility filter exists" → judge the diff. Five rough scenarios beat none. **Adopt Claude's built-in evals skill** (it runs the scenarios and emits an HTML side-by-side, with-skill vs without) rather than building a harness from scratch.

## Error-analysis ritual (what to measure, before you measure)

The highest-leverage, most-skipped step. **The domain expert owns it — don't delegate it to an agent.**

1. **Get traces** — capture full factory goal-session transcripts.
2. **Open-code** ~100 traces, ~30s each: free-text note where something's wrong; skip the clean ones; don't root-cause yet (~40 issues/100 is normal).
3. **Axial-code** into 5–6 actionable buckets (dump notes to Claude → propose categories → **edit, never accept verbatim**; add a **"none-of-the-above"** bucket so a misfit resurfaces a missing category).
4. **Count** (pivot table) → rank failure modes by evidence; override by severity where a rare miss is catastrophic.

## Judges: binary, scored against human labels (TPR/TNR, not agreement)

Promote the top 2–3 failure modes to **binary** LLM-judges (5–7 explicit pass/fail conditions). Validate each judge against your hand-labels by **TPR and TNR separately** — *agreement is the trap* (a judge that always says "pass" scores 90% on a 10%-failure mode). **Reasons before score**, always. Use **code-based evals** for deterministic checks (grep px-count, file-count, schema, computed-style) — cheap, every commit in CI; reserve **LLM-judges** for subjective calls, run weekly on a sample.

## The flywheel + the model-upgrade sensor

- **Online → offline:** run the same scorer on live factory merges; when an online example fails, pull it into the offline golden set. This is what **B8 (eval-evidence-earned auto-merge)** gates on.
- **Keep evals that FAIL** (`expected_failures`, seeded by `test-verifier`): on a new model release, **re-run the failing evals first** — a pass without regression is the green light to adopt.
- **Harness-isolation:** when comparing configs (model, effort, prompt), hold the *whole harness constant* — the same model varies ~22% by scaffold; otherwise your numbers are noise.

## Interface-cost evals (the agent-ergonomics axis -- added 2026-06)

The evals above measure **outcome correctness** (did the story satisfy its criteria). They say nothing about whether the agent's *path* to do the work was token-cheap. That second axis -- **interface cost** -- is what the [`axi`](../axi/SKILL.md) skill standardizes and what this mode measures.

- **What it scores:** for a recurring task, the **tokens / turns / $ / success** of doing it through each candidate interface (a CLI/AXI vs an MCP vs a raw script). Same condition-matrix x tasks x repeats shape as the kunchenguid/axi benchmark; LLM-judge the trajectory; parse per-run usage from the stream-json. **Harness-isolation still applies** -- hold model/effort constant or the numbers are noise.
- **When it fires (no new ritual):** a new or changed agent-facing tool must clear an **ergonomics check** before it is trusted -- the deterministic `axi/axi-conformance-check.ps1` on its output (cheap, every change, in CI / the self-heal loop), plus a cost/turn budget on a couple of real tasks sampled on the existing cadence. A **regression alarm** fires when a tool's tokens/turns trend up across runs -- sensor->actuator: enqueue a retrofit card, never just log.
- **The standing question it answers:** "match the interface to the access pattern" -- CLI/AXI for high-frequency read paths, MCP where a service is rare/stateful/no-good-CLI. The eval decides per case instead of by habit, and it is what keeps AXI honest (a retrofit that does not measurably save is not shipped).
- **Code-based first:** `axi-conformance-check.ps1` is the deterministic code-eval; reserve the LLM-judged cost A/B for when a real interface decision is on the table (a tool swap, a new MCP).

## Related
- `test-verifier` (emits the rubric results + evidence hash) · `implementation-validator` (machine-readable findings + per-criterion confidence) · `factory-retro` (reads traces; per-issue) · `build-with-tests` (the proof-over-trust evidence gate).
- Sources: wiki `evals` / `error-analysis` (Hamel & Shreya, Goyal, Hetzel); see `claude-harness/WIKI-COVERAGE.md` B1.
