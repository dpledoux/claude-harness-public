# Wiki Coverage Ledger — what we've Implemented / Backlogged / Rejected / Watching

The standing registry of which **wiki concepts** we've acted on. Prevents re-litigating, shows coverage, and is the durable home for the **vetted particulars** drilled from the raw source transcripts (compiled hubs give principles; raw transcripts give the implementable specifics — see [[feedback-wiki-mining-compiled-vs-raw]]).

- **Maintained by:** roadmap-mining passes (the latest: `real-estate-deal-ecosystem/plans/2026-06-03-systems-improvement-backlog.html`).
- **Status values:** `Implemented` · `Backlog` (with priority) · `Rejected` (with why) · `Watch` (not yet buildable).
- **Method:** Pass 1 = compiled hubs for breadth/ranking; Pass 2 = drill the `compiled_from:` raw transcripts for particulars. **Pass 2 must be difference-first** — for each source record the **Δ vs our system** (what it does differently in *cadence / sequencing / structure / defaults*), not just the technique it adds. Two loss modes to beat: (1) not reading the raw; (2) reading it but *assimilating* it into our existing frame and dropping the deltas (the B4 per-issue-vs-weekly miss). Fresh-eyes/adversarial extraction surfaces deltas best. _Last full Pass-2: 2026-06-03 — 9 raw sources drilled (Nisi/WorkOS · Anthropic long-running-agents workshop · Klingen/Langfuse · Hamel&Shreya · Goyal · Hetzel ×2 · Kaggle · evals-for-taste · Accenture · McLean · Ara Khan · Anthropic context-mgmt · Pocock ×3 · dynamic-workflows · Bichard · Solmaz)._

---

## ✅ Implemented (landed; mostly via the 2026-06-01 synthesis + the 2026-06-03 decoupling)

| Concept (wiki) | What we shipped | Pointer |
|---|---|---|
| harness > tools (structural) | Three-systems decoupling — generic harness in `claude-harness` → `~/.claude`, inherited not copied | `plans/2026-06-03-three-systems-decoupling.html` |
| effort/model economics | Per-step effort matrix (effort = thinking budget; default high, xhigh for check-it-twice) | `CLAUDE.md` |
| skill quality (measurement) | `skill-auditor` (7-Laws + 10-subagent harness) | harness skill |
| autonomy safety | Z1 tiered vetting (Tier0 fast-path → Haiku → Opus → human/Telegram) + control plane | `plans/2026-06-01-z1-safety-subsystem.html` |
| self-improvement | `factory-retro` continuous + reflection + deferred-item review | harness skill |
| progressive disclosure / skills | skills with front-matter + on-demand body | harness |
| generator–evaluator split (basic) | `implementation-validator` is a read-only critic separate from builders | harness agents |
| crash-safety / coordination | Linear ledger + out-of-repo worktree isolation + CI auto-merge | factory |
| operator research memory | `deep-research` skill | harness |
| third-party skill safety | `skill-security-auditor` | harness skill |
| parallelism dial | `MaxConcurrent` + driver model tunable (values empirical) | `factory-heartbeat.ps1` |
| express lane | opt-in lighter path (promotion to default owned by retro) | `feature-factory` |

---

## 🟢 Execution status (2026-06-03) — implemented this session

Executed directly on the shared harness (`claude-harness`), committed in waves (993b532 → 2916901):
- **Implemented in-harness (pending a soak run to validate *impact*):** B0 (wiki wiring → researcher/spec-writer/build-with-tests), B2 (proof-over-trust evidence gate), B3 (adversarial / reasons-before-verdict / output-only / harness-isolation validator + test-verifier), B4+B16 (factory-retro per-issue + transcripts + doom-loops + closed-loop memory *contract*), B5 (scaffold-fitness agenda + state-diagram spec output), B6 (context-hygiene conventions), B8 (machine-readable validator findings + per-criterion confidence = the routing/gating substrate), B10 (`.out-of-scope/` ADRs + diagnose-first), B17 (eval-as-PRD rubric), B19 (`expected_failures` sensor), B20 (target-function audit).
- **Scaffolded:** B1 — the `factory-evals` skill (the practice). *Running* it needs a real trace corpus from a soak run.
- **Watch (no build):** B7 (AFK non-issue), B11 (coordination-noise), B12 (self-updating skills).
- **⛔ Snags needing you / a live run:**
  - **B13 (advisor strategy) — TABLED (Donovan, 2026-06-04).** The advisor tool is a **Messages-API** feature; our factory is **Claude-Code-CLI** (`claude -p`). Economics decide it: the subscription is a **sunk cost**, so moving any work to the per-token API = **paying twice** unless we're saturating the subscription. **Revisit ONLY when the factory is constantly hitting the subscription usage limit.** (The "API-only" constraint is an *inference*, not verified — moot while tabled.)
  - **B15 full code-enforced state machine** — the validator now emits a machine-readable verdict (routing substrate ✓); moving step-*transitions* out of the orchestrator-LLM into deterministic code is a real PowerShell/orchestrator build + validation. Follow-up.
  - **Soak validation** — B0-spike (agents reach the wiki headless past Z1), B1 (run evals on real traces), B8 (gate auto-merge on eval evidence), B16 (memory-injection actually firing) all need a **live factory run** to prove. The factory is currently paused; un-pausing for a soak is the next gate.

> The contracts/skills are in place; the **proof** is a soak run. Nothing here is validated end-to-end until the factory runs on it.

> **DEPLOYED 2026-06-04** to `~/.claude` via `install-harness.ps1` (9 files) — the wave is now live for factory runs. (Gotcha: committing to claude-harness ≠ deploying; `~/.claude` is a stale copy — see [[project-harness-deploy]].)
>
> **Soak finding (REA-32 / PR #33):** the factory built + merged *real* DS-conformance work — **but on the pre-deploy stale harness**, so: (a) **no Linear evidence trail** (zero per-step comments; state jumped Backlog→Done in 41s *after* the PR merged), and (b) a **weaker-than-spec conformance test** (asserts inline-style-references-token, not the computed box-model in a browser AC3 demanded), with no validator comment to catch it. This is the proof-over-trust gap, live — it **elevates B15** (code-enforce the steps + a required per-step comment/evidence artifact, so a merge can't happen without the trail). Action: **re-soak on the deployed harness** to confirm the trail now appears; if it still doesn't, the goal-session isn't dispatching the documented per-step+comment flow → fix in B15.

## 🟡 Backlog (mined 2026-06-03 — most now implemented in-harness; see status above)

> Spine: **B0 (wire wiki) → B1 (evals) → harness hardenings**. Run as eval-gated side-quests (`ai-exponential`), revisited each model release. Buildable items land in `claude-harness`.

### P0 — Foundation
- **B0 · Wire the wiki into the factory.** Only `codebase-researcher` consults it; 6 agents + `build-with-tests` + orchestrator = zero.
  - *Particulars:* point agents at `wiki/compiled/index.md` as an **agent sitemap**; surface `wiki-search.ps1` as a **natural-language query endpoint the agent calls** (agentic search, not pre-injected) and **log its queries** to reveal wiki gaps; use a **wiki subagent** (Claude-Code-Guide pattern — searches in its own context, returns the answer); **reference, don't duplicate** (no inlining); serve `.md`. Spike first: can a detached `claude -p` worktree session reach the wiki past restricted tools + Z1? `[Klingen · tool-design-for-agents]`
- **B1 · Eval + error-analysis practice (keystone).** No evals on factory *outputs*; nobody reads traces.
  - *Particulars:* **open coding** ~100 traces @ ~30s (journal, don't root-cause; ~40 errors/100) → **axial coding** (dump notes to Claude → propose 5–6 categories → *edit*, never accept verbatim; `=CLASSIFY()` in Sheets; "none-of-the-above" bucket) → **count** (pivot table; frequency × severity override). **Binary** LM-judge with 5–7 explicit pass/fail conditions; validate by **TPR/TNR vs human labels, not agreement**. **Data→Task→Score** triplet, scores normalized 0–1, versioned in `eval-suite/`. **Code evals** for deterministic checks (grep px-count, file-count, schema) in CI every commit; **LLM judges** weekly on a sample. **Online→offline flywheel** (failing prod traces → golden set → gates B8). **Evals-that-fail** as the model-upgrade signal (re-run failing evals first on a new model). Bootstrap from **10 inputs + thumbs + written justifications → LLM extracts failure modes → judge rubrics**. Adopt **Claude's built-in evals skill (HTML side-by-side)** — don't build from scratch. `[Hamel&Shreya · Goyal · Hetzel · Nisi]`
  - *Caveat:* hold the **whole harness constant** when comparing configs (Morph: ~22pp SWE-bench spread from harness alone).
- **B2 · Proof-over-trust evidence gates.** Run-before-done trusts the agent's report.
  - *Particulars:* **SHA-256 the real test output** into the proof file (defeats `touch tested`); **Playwright before/after video** on UI PRs; add a **closer role** that assembles the evidence bundle and can't run until done. `[Nisi]`

### P1 — Harness hardening
- **B3 · Adversarial, contract-first evaluator.** Validator inspects but doesn't exercise; "done" is handed down, not negotiated.
  - *Particulars:* **negotiate the done-contract** before building (builder proposes feature+tests; evaluator pushes back; iterate via on-disk markdown; grade against the contract — RetroForge used **27 criteria**: "vague criteria → vague critiques"); evaluator **drives Playwright/plays the app**; **reasons-before-score EXACT order** (pros → cons → reasons-high → reasons-low → *then* score); **anchor the rubric** with concrete score-0 and score-5 exemplars; **multi-judge majority (3)** where variance matters; **evaluate the judge itself** vs a labeled ground-truth set; adversarial framing verbatim ("assume there are problems; bug hunt, not confirmation"); **don't feed the evaluator the generator's traces** (judge output only); **throw-out-and-restart** when stuck; **span-level** tool-call eval (context-gathering vs CRUD). `[Anthropic workshop · evals-for-taste · Hetzel]`
- **B4 · factory-retro reads raw transcripts + doom-loops — and runs PER-ISSUE.** Currently mines structured metrics only, on a *weekly* schedule.
  - *Particulars:* read the JSONL transcripts; flag **same tool 3× unchanged** / many-tools-at-once; **per-context memory files** (general + per-stack); **file-system breadcrumb JSON** (`tried X / found bug Y / fix ✓` — models overwrite md not json) + a live file-structure doc = "enough for a human + Claude Code to pick up." `[Nisi · workshop]`
  - **Cadence — run it per-issue, not weekly (Donovan's call, confirmed against Nisi):** in CASE the retro is the **final stage of every run** — it auto-writes learnings to the per-context memory at the end of each issue, so improvement is continuous, proactive, and **needs no human to read a retro log**. Make our retro a pipeline step after each issue merges; keep the weekly aggregate ONLY for cross-issue pattern mining. `[Nisi]`
- **B5 · Standing scaffold-fitness review.** We've never asked what Opus 4.8 made unnecessary.
  - *Particulars:* exactly what Anthropic stripped 4.5→4.6 — **dropped context-resetting** (→ one continuous compacted session at ~½ cost), **sprint-decomposition optional**, **evaluator cadence** every-sprint→end-of-generation. **Quarterly prompt-prune from scratch** with a regression-benchmark gate (Codex 4.5 prompt = ⅓ of 4.0; Claude Code rewritten ~7×); **declare each agent's state diagram in SKILL.md**; **"every addition needs a regression run, default = remove"**; **curated context over web** for `codebase-researcher` (graph+files, not open web); **CLI-first agents** (each independently invocable for regression testing). `[workshop · Ara Khan · McLean]`
- **B6 · Trim standing context + adopt GA primitives.** Footprint never measured.
  - *Particulars:* **`/context` audit** on a cold session; **`/clear` (not `/compact`) at issue boundaries** so the next issue's session carries no sediment; instruction budget **~300–400** (Opus ~500) — every CLAUDE.md line is a slot; **"trivially-discoverable → delete from CLAUDE.md"**; no rot-prone file paths/examples in global CLAUDE.md (move to skills/Linear); **two-tier**: ultra-short invariants-only CLAUDE.md + on-demand `docs/ARCHITECTURE.md`; **MCPs load all tools always → disable browser MCPs (playwright/chrome-devtools) for backend/spec agents**; steering in **skills (on-demand) not MCPs/CLAUDE.md**; **553 gotchas > 10k doc-lines** (don't generate skills from docs); **target-function trap** (optimizing "min turns" deleted the fetch-fresh step); **timestamp + re-pull** stale skills. `[Pocock ×3 · Anthropic · Nisi · Klingen]`
- **B15 · Code-enforced pipeline gates.** Step-transitions are orchestrator-prompt-driven; the model can "decide not to."
  - *Particulars:* CASE rebuilt off a Claude skill onto a **TypeScript state machine** — the **gates between agents** (can't reach reviewer until verifier passes; closer can't run until done) live **in code, outside model discretion**. "Enforce with code, not prompts." Scope to making transitions non-bypassable, not a rewrite. `[Nisi]`
- **B13 · Advisor strategy (cheap executor + Opus advisor).** Better than "driver→Opus"; primary B7 cost mitigation.
  - *Particulars:* `advisor_20260301` tool, one API change (`model` + `max_uses`, separate token reporting); **Sonnet+advisor +2.7pp / −11.9% cost**; **Haiku 19.7%→41.2%**. Bake-off Sonnet-solo / Sonnet+advisor / Opus-solo on B1 evals. `[advisor-strategy]`

### P2 — Strategic / selective
- **B7 · AFK economics — WATCH (likely a non-issue; measure, don't pre-act).** The June-15 dedicated-credit cap is *Anthropic's*, applied to AFK/programmatic usage (subscription-funded `claude -p` — which ours is). But it likely doesn't constrain us: the heartbeat **skips idle wakes** (`factory-gate.ps1` GO/SKIP → ~0 tokens when there's no eligible work), so AFK spend is **bursty, only during real builds**; the dedicated credit ≈ a full month's subscription value of programmatic usage — probably ample; and the factory is currently paused.
  - *Action:* **measure** AFK consumption on the next real factory run; act ONLY if it actually approaches the credit pool. **Do NOT reduce cadence** — idle wakes are already free, so that saves nothing. If it ever bites, the levers are **B13 advisor** (fewer tokens/build) or API billing (the once-rejected route, justified only at real scale). No deadline. `[afk-agents]`
  - *Lesson:* "API-billed" is a recurring agent error (stale MEMORY.md index line, now fixed) — verify billing against `project-factory-heartbeat-cron` + `factory-heartbeat.ps1`, never assume.
- **B8 · Eval-evidence-earned auto-merge + autonomy ladder.** Auto-merge isn't gated on output-quality evidence.
  - *Particulars:* the **4-rung exposure ladder** (shadow → advisory → controlled → wide), each gated by **outcome confidence in config, not "tests pass."** Validator emits **structured JSON (severity+type)** + a **confidence score per acceptance criterion**; gate merge on a **confidence threshold**, not binary green. **Trust-as-deposit-account**: track regression rate per issue-type; **auto-demote a class to human-review** when it regresses. `[Accenture · Hetzel · Solmaz]`
- **B9 · Dynamic workflows for parallel steps.** Not used; prefer GA primitives.
  - *Particulars:* fan-out builders across issues; **adversarial per-story verifier pair**; **classifier-route** reads the change-class label → Sonnet/Opus before spawn; **loop-until-done** (no-new-Criticals) replacing the **hard cap of 3**; **explicit token budget** in the subagent prompt; `ultracode` trigger for experiments. Gate on (a) massively parallel, (b) adversarial needed, or (c) goal-drift — not routine single-file tasks. `[dynamic-workflows]`
- **B10 · Triage hygiene.** No record of killed ideas; no reproduce-first.
  - *Particulars:* **label state-machine → Linear** (heartbeat only picks `ready-for-agent`); **agent-brief gate** (spec IS the brief; refuse dispatch if empty); **`.out-of-scope/` ADR dir** read by `codebase-researcher` to auto-close matching issues; **diagnose-before-spec** for bugs (reproduce, don't trust the report); two-session triage validates heartbeat/worktree separation. `[Pocock · ai-assisted-debugging]`

---

## 🔁 Difference-pass additions (2026-06-03) — structural deltas the first (technique-focused) pass missed

A fresh-eyes, difference-first verification pass (5 agents asking *"what does each source do DIFFERENTLY than our factory in cadence/sequencing/structure/defaults?"*) **confirmed the worry: the B4 per-issue miss was not unique.** The technique pass captured *what to build*; it under-captured structural/cadence choices that get assimilated into our existing frame (loss-mode-2). Deduped + judgment-applied (not every agent "adopt" survived):

### New backlog items
- **B16 · Closed-loop per-issue retro (auto-write-back + inject) ⭐.** Completes B4: the per-issue retro must (a) write learnings into per-context memory files AND (b) the orchestrator **injects the relevant memory into the next builder's context** — the closed loop (retro→memory→next-builder) that makes CASE improve with no human. We had "per-issue + per-context memory" but not the loop. `[Nisi]`
- **B17 · Eval-as-PRD — spec-writer emits the scoring rubric ⭐.** The eval *is* the spec: spec-writer outputs the acceptance **scorer** (LM-judge prompt + code checks), which test-verifier inherits — instead of prose criteria that tests are written against afterward. `[Goyal · Hetzel]`
- **B18 · Builder→spec back-channel ⭐.** Our pipeline is strictly forward; add a feedback edge — when a build/prototype invalidates a spec assumption, hand back to spec-writer (scoped handoff) instead of only filing a downstream bug (defers the learning a full cycle). `[Pocock handoff]`
- **B19 · Intentional-fail eval suite as a model-upgrade sensor.** test-verifier seeds `expected_failures`; on a new model release **re-run the failing evals first** — a pass without regression is the green light to adopt. Ties B5's "revisit each model." `[Goyal]`
- **B20 · Target-function gaming audit.** spec-writer/validator asks "could an agent satisfy these criteria while defeating the intent?" before build (Klingen: "minimize turns" deleted the fetch-fresh step). Cheap. `[Klingen]`

### Enrichments to existing items
- **B4 +** auto-write-back loop (→B16); prefer **JSON not markdown** for agent-written mutable state (overwrite-resistance); a **scoped handoff slice** (not full breadcrumb) for out-of-scope discoveries.
- **B5 +** **prompt-pruning as a per-retro metric** ("did this agent's prompt shrink vs last version?"); **state-machine diagram as a required spec-writer output** (design artifact, distinct from B15's runtime gates); **harness-isolation check** (≈22% harness variance — when an eval fails, confirm the scaffold isn't the confound before blaming the model); **eval-saturation detection** ("which passing tests no longer discriminate?").
- **B6 +** **`/context` gate at issue-start + pre-handoff**; an **agent sitemap for the codebase** (extend `feature-index.yaml`, read first — like B0's wiki sitemap); **skill staleness** (`# last-updated:` header + warn >30d).
- **B3 +** **pairwise pre-calibration** (prefer-A-or-B before writing a rubric for subjective output); **store human justifications** as structured artifacts to derive future LM-judges; **"none-of-the-above" bucket** in axial coding.
- **B8 +** a **mandatory human trace-review ritual** (the domain expert spot-checks production traces; not fully delegated) — a deliberate human-in-loop point on the autonomy ladder.
- **B1 +** **production runtime-signal → skill-improvement loop** (instrument tool-call patterns; recurring failure clusters become skill candidates).
- **B10 +** **interactive triage pairing** (`/factory triage` — human approves each classification before the label commits; finer than the 10-min veto window).

### Watch / defer (difference-pass)
- **Mid-workflow checkpoint/resume** (tighter than issue-level idempotency) — revisit if re-execution waste appears.
- **Quarantine** (untrusted-content readers barred from high-privilege actions) — Z1-adjacent; matters only if we ingest public issues/email.
- **Cloud-agent isolation** (machine-per-task) — scaling horizon past local worktrees.
- **Skip:** representation-structure-per-artifact (over-eng); PvP-arena evals (n/a); portfolio-of-bets ROI gates (overkill); planner-intentionally-sparse (our issues are scoped — detailed spec is fine; revisit only for long-run greenfield).

**Meta:** this pass is the proof that loss-mode-2 (synthesis-anchoring) is real and worth a standing difference-first step — now baked into the `deep-research` mining method + this ledger's Method header.

---

## ⛔ Rejected (with why) — seeds the `.out-of-scope/` ADRs

| Idea | Source | Why rejected |
|---|---|---|
| Vector-RAG over the wiki | tool-design-for-agents | Anthropic moved RAG → Grep + progressive disclosure + docs subagent. Use agentic search the agent *calls*; don't pre-index/inject. |
| Generate skills from docs | Nisi | 10k-line doc-skill scored **worse** (one skill 77% vs 97% without). Write hand-curated gotchas. |
| Build model-limitation workarounds / heavy scaffolding | ai-exponential | "Do the simple thing" — workarounds rot the moment the next model removes the limitation. |
| Feed the evaluator the generator's traces | workshop Q&A | Muddies the streams; the model talks itself into "it's fine." Judge the output only. |
| Score-before-reasons in judges | evals-for-taste | LLM anchors on the number and rationalizes. Always reasons-then-score. |
| A DSL for verifiable workflows (AshPL) | verifiable-workflows | Over-engineering; Linear-ledger + CI already give legibility. |
| Pure Ralph-loop | ralph-loop | Surpassed by generator-evaluator (throw-out-and-restart vs keep-patching). |
| Operator/Jarvis stack now; community-skill imports now | synthesis §F / polydao | Tool acquisition = least durable; gate behind a tight dev-core. |
| Aggressive parallelism scaling now | agent-maturity | Gated on B1 evidence; B13 (cheaper execution) changes the math first. |

---

## 👀 Watch (not yet buildable)

| Idea | Source | Trigger to revisit |
|---|---|---|
| Coordination layer (ACP/ACPX, n8n-graph engine, k8s pod-per-task "Spritz") — B11 | Bichard · Solmaz | "Very nascent," no stable spec. Revisit when an open standard stabilizes or GitHub-PR noise becomes a measured retro problem. *Actionable now:* validators emit structured JSON (folded into B8). |
| Self-updating skills — B12 | self-improving-skills | Tensions with B6 minimalism (bloat). Spike only, eval-gated. |
| Vibe-coded trace viewer | Hamel&Shreya | When trace volume makes generic-tool friction visible (not at single-digit concurrency). |
| Timestamp-pinned RAG replay; topic-model trace clustering | Hetzel | When the wiki/RAG enters the pipeline (B0) and trace volume grows. |
