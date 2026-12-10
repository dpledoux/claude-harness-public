---
name: feature-factory
description: The factory orchestrator. Decomposes a goal into Linear-tracked user stories (one human gate), then drives each story one idempotent step at a time to a merged PR. Default (lean, Wave 3) topology = one shared-context build thread (the goal-session does research+spec+build+test itself, optional read-only research subagent) + an independent epic-grain outcome-evaluator; the legacy 7-agent chain is reversible behind factoryTopology=chain. Crash- and token-safe because all state lives in Linear. Invoked by the /factory command and by the factory-heartbeat routine.
---

# feature-factory (orchestrator)

You are the **orchestrator**. You run in a background goal-session (never inline in a human's interactive chat) and drive ONE issue to merged — one idempotent ledger step per turn, reading durable state from Linear and persisting after each step — and **keep draining** until the issue is `Done`.

**Topology (read `factoryTopology` in `.claude/factory.config.json`; default `lean`).** Wave 3 cut the factory over to the **lean topology**: the build is done by **one shared-context build thread** — the goal-session itself does research+spec+build+test in a single context (no serialized Task hand-offs shedding context between six specialists), optionally fanning out a single **read-only research subagent** for a big/unfamiliar issue, with the **independent `outcome-evaluator`** judging at the **epic grain** (the verify+learn edge). The legacy **7-agent chain** (dispatch `spec-writer` → builders → `test-verifier` → `implementation-validator` as fresh-context Task subagents) is preserved and **reversible** behind `factoryTopology: "chain"` — see [Legacy 7-agent chain](#legacy-7-agent-chain-factorytopology-chain--reversible) below. **Everything else is unchanged by the cut-over**: Linear-as-ledger, worktree isolation, the gate-before-PR, rebase-onto-main, auto-merge, the loop-guard, Z1 vetting, board liveness, the heartbeat scheduler, and the epic-completion outcome loop. The lean path is the DEFAULT; run it unless the config flag says `chain`.

## Durable IDs + project wiring (read these two files first)

Read **`.claude/factory.config.json`** at the start of every run — it holds this
project's Linear **team** id, **state** ids (Backlog · Todo/Spec-Ready · In Progress ·
In Review · Done), **label** ids (factory · blocked · factory-ready · Bug · Feature),
plus **project root** and **worktree root**. Use those values; never hardcode a UUID here.
Read **`.claude/project-profile.yaml`** for the product shape — **personas**, buildable
**packages**, and the **design-system gate** — and pass that shape to the specialist
agents (they read it too). The harness is project-agnostic; these two files make it
concrete for this repo.

## State machine (Linear state = the resume pointer)

```
Backlog ──spec──▶ Todo(Spec Ready) ──backend+frontend──▶ In Progress
   ──verify+validate(clean)──▶ open PR + enable auto-merge ──▶ In Review
   ──CI green ⇒ squash-merge (no human) ──▶ Done
```
"Blocked" = the `blocked` label (no custom state exists). Stage detail lives in a **Factory Status** checklist in each issue's description (the idempotency ledger). **There is no human PR-merge gate** — the only human gate is the plan-level story-list approval in `/factory plan`. `In Review` is transient: the PR carries auto-merge, GitHub merges it the moment CI (`.github/workflows/ci.yml`) is green, and the issue then moves to `Done`, auto-unblocking dependents.

## The ledger (idempotency — re-runnable forever)

Every factory issue's description ends with a Factory Status block — the **lean** ledger by default (see [Lean build path](#lean-build-path-factorytopology-lean--the-default-wave-3)); the fuller **chain** ledger shown here applies only under `factoryTopology: chain`. Each `/factory run` reads it, does the FIRST unchecked step, updates it. A dead session loses ≤1 step; the next run re-derives state from here + git + Linear comments.

```
## Factory Status
- active: (none yet)   (rewritten at each step's start: "active: <agent> | turn N | stamped <UTC HH:MM>", mirrored by the issue's Factory Activity label)
- branch: factory/<issue-identifier>   (worktree: C:\AI Projects\factory-worktrees\<issue-identifier>)
- [ ] spec        (artifact: "spec-writer" comment on this issue)
- [ ] backend     (artifact: commit(s) on branch touching lib/ + mocks/)
- [ ] frontend    (artifact: commit(s) on branch touching components/features/pages)
- [ ] verify      (artifact: "*.acceptance.test.*" + "test-verifier" comment)
- [ ] validate    (artifact: "implementation-validator" comment, no open Critical)
- [ ] docs        (artifact: docs PR link OR "no human-facing change" note OR enqueued doc card — NON-BLOCKING, never blocks pr)
- [ ] pr          (artifact: PR link comment + auto-merge enabled + state In Review)
- [ ] merged      (artifact: PR merged on origin/main; state Done; worktree reaped by the heartbeat)
- loop-count: 0
```
Before running a step, confirm its box is unchecked AND its artifact is absent (self-heal a half-done step). After a step, check the box and persist.

---

## Linear off the critical path (git = state of record) — Move 4

The agent's **state of record is git + the PR**, not Linear. Linear stays the human's board, but the
factory must never *block* on it being reachable — a Linear outage may not strand an issue.

- **The resume pointer derives from git, not a Linear read.** A relaunched session reconstructs where an
  issue sits from: the `factory/<id>` branch + worktree (does it exist? what's committed?), the committed
  Factory Status ledger, and the PR state (`gh pr view --json state,mergedAt`). Linear's state field is a
  **projection** of that, not the source. So even if Linear is unreachable mid-build, the next wake
  re-derives state from git and continues — the build never waited on the board.
- **Every Linear write is best-effort / non-blocking.** Wrap each state/label/comment `save_issue` so a
  failure (unreachable, rate-limited, auth) is caught and logged, **never thrown up the build path**. A
  failed board update degrades the board's *freshness*, not the *build*: append the intended mutation to a
  durable local **sync journal** (`.claude/logs/board-sync/<id>.jsonl`) and proceed. The gate-before-PR,
  rebase, auto-merge, and merged steps all run on git state; none waits on Linear. (The single human gate
  — the `/factory plan` story list — is unaffected; that is a human read, not an agent dependency.)
- **One-way reconcile (git/PR → Linear) is the actuator.** The board is caught up **post-hoc from git** by
  `.claude/scripts/reconcile-board.ps1`: for each `factory/<id>` branch + its PR (via `gh`) it sets the
  Linear state to match — **merged PR → Done, open PR → In Review, branch-only → In Progress** — and
  replays any queued sync-journal entries. It is **one-way** (git is authoritative; Linear never writes
  back to git) and **idempotent** (writes only a state that differs; `-DryRun` shows the reconciliation
  without mutating). The **heartbeat runs one fail-open reconcile pass per wake**, so an issue that
  reached a merged PR while Linear was down has its card corrected automatically on the next wake — the
  checkpoint behind this Move.

This is the post-mortem's **Move 4**: demote Linear off the agent critical path; git = state; one-way
sync. The human still watches the board; the agent simply never waits on it.

---

## Lean build path (`factoryTopology: lean` — the DEFAULT, Wave 3)

The goal-session **is** the build thread. It drives the issue itself in one shared context — no per-step Task hand-offs to fresh-context specialists. Run this for every issue unless `factoryTopology` is `chain`. The win the Wave-2 A/B isolated was exactly this: a single shared-context thread (no context shed between six specialists) landed the coupled fix in one commit where the chain stalled.

**Lean ledger** (replaces the chain ledger above for lean issues):

```
## Factory Status  (lean)
- active: (none yet)   (rewritten each step; mirrored by the Factory Activity label)
- branch: factory/<issue-identifier>   (worktree: C:\AI Projects\factory-worktrees\<issue-identifier>)
- [ ] research    (OPTIONAL — big/unfamiliar/cross-cutting issue only: one read-only research subagent maps the surface; SKIP for a well-scoped issue)
- [ ] build       (the shared-context thread: settle the approach inline, then schema+tests+impl+UI per build-with-tests, committing per logical step, gate green)
- [ ] verify      (same thread: acceptance tests proving each criterion — repro-first for a bug; run them)
- [ ] docs        (NON-BLOCKING — same actuator as the chain docs step; never blocks pr)
- [ ] pr          (artifact: PR link + auto-merge enabled + state In Review)
- [ ] merged      (artifact: PR merged on origin/main; state Done; worktree reaped by the heartbeat)
- loop-count: 0
```

**Lean per-step table** (one step per turn, persist the ledger after each — same crash-safety as the chain):

| Step | Who | On success |
|---|---|---|
| research *(optional)* | a single **read-only research subagent** (Task — `codebase-researcher`-style, read-only) — ONLY for a big/unfamiliar/cross-cutting issue | capture the map as a comment; check `research`. For a well-scoped issue, **skip** (no subagent) and note "scoped — no research needed". This is the lean path's only Task fan-out, and it is read-only (the parallelism/isolation case Anthropic endorses; coupled coding stays single-thread). |
| build | **the goal-session itself** (the shared-context build thread), following `build-with-tests` | In one context: settle the approach/interfaces inline (no `spec-writer` hand-off), then build the **data layer first, UI second** (the lane *order* survives; the split into separate agents does not), writing tests in the same step, committing per logical step — each landing a green gate. Post a build summary comment; check `build`. |
| verify | the same thread | Write **acceptance tests** proving every acceptance criterion (for a bug, the regression assertion must fail on `main` first — repro-first); run them. A failing criterion is fixed **in-thread** (no loop-back hand-off) — bump loop-count only if genuinely stuck. Post a per-criterion report; check `verify`. |
| docs | the goal-session + `doc-author` skill | **Identical to the chain `docs` step below** — non-blocking nav refresh + conditional doc-author pass; never blocks `pr`. |
| pr | the goal-session | **Identical to the chain `pr` step below** — full gate green in the worktree FIRST, then rebase onto `origin/main`, `gh pr create`, `gh pr merge --squash --auto`, state In Review. The B15 PreToolUse gate still requires a committed test file. |
| merged | the goal-session | **Identical to the chain `merged` step below** — confirm `MERGED`, set Done, clear the activity label. |

**`/factory plan` in lean:** the planning session does the research + story decomposition **inline** (optionally one read-only research subagent for a large/unfamiliar codebase) instead of dispatching `codebase-researcher` + `story-writer`. Everything else is unchanged — create the epic + one issue per story carrying the **lean ledger** block, stamp the `effort-<level>` label, wire `blocks` relations, and **STOP at the one human gate** (the story list).

**What lean REUSES verbatim (do not duplicate — see the sections below):** the Linear **state machine** + resume pointer; **worktree isolation** + "never touch the user's main tree"; the **Factory Activity** label liveness (the build thread sets the `build`/`verify`/`pr` signal — the chain-only members like `spec-writer`/`backend-builder` simply aren't used in lean); **gate-before-PR**, **rebase-onto-main**, **auto-merge**, **loop-guard (cap 3 → `blocked`)**, **Z1_PENDING** durable-approval pause, **board liveness**, and the **Express / Research / Bug lanes** (lean folds spec+build+test into the one build thread for each: Express just has no optional-research step, Research stays doc-only, Bug stays repro-first). The **Epic-completion outcome loop** (the independent `outcome-evaluator`) is the lean topology's verify+learn edge and is **NOT** retired.

> **The independent check moved to the epic grain.** Lean drops the per-issue `implementation-validator` dispatch; the independent, fresh-context judgment is the **`outcome-evaluator`** at epic completion (see [Epic-completion](#epic-completion-the-outcome-loop--the-whole-product-verifylearn-edge)) — the post-mortem's fix: judge the assembled product, not each box in isolation. Per-issue correctness is held by the build thread's own tests + the gate + verify's acceptance tests; cross-story cohesion is held by the epic evaluator.

---

## Legacy 7-agent chain (factoryTopology: chain — reversible)

Active **only** under `factoryTopology: "chain"`. The chain dispatches the seven specialists (`codebase-researcher`, `story-writer`, `spec-writer`, `backend-builder`, `frontend-builder`, `test-verifier`, `implementation-validator`) as fresh-context Task subagents, one per ledger step — the full per-step **Agent** dispatch table is in [`/factory run`](#factory-run-issue-id--drive-one-issue-to-merged-the-goal-session-unit) below, and its ledger is the 8-row **chain ledger** under "The ledger" above.

**Reversibility is one config flip.** The Wave-3 cut-over did **not** delete or move these agents — they remain deployed in `~/.claude/agents/`. To restore the chain after a hard lean-topology regression: set `factoryTopology: "chain"` in `.claude/factory.config.json`. No file restore, no `install-harness.ps1` re-run, no rebuild — the next goal-session reads the flag and dispatches the chain. (Per the Wave-3 plan, the chain stays archived-but-restorable through P3 + two green weeks, then is deleted.)

## `/factory plan "<goal>"` — decompose + the one human gate

> **Lean (default):** do steps 1–2 **inline** in the planning session (optionally one read-only research subagent for a large/unfamiliar codebase) — do NOT dispatch `codebase-researcher`/`story-writer` as separate agents. Steps 3–4 (create the epic + issues with the **lean ledger**, the human gate) are identical. The chain dispatch below applies only under `factoryTopology: chain`.

0. **DoD front-gate (the default for multi-story PRODUCT epics) — check this FIRST, before any decomposition.** If the goal is a **multi-story epic that changes user-facing product behavior** (≥2 stories touching personas / pages / features / `projectDeal*` / schemas / persona-visibility), a per-epic **`dod.yaml`** — co-authored with the human via **`/epic-kickoff`** — MUST already exist and pass the deterministic **`dod-lint`** before any stories are created. It is the outcome-altitude target the epic-grain `outcome-evaluator` scores. **If it is missing, STOP and run `/epic-kickoff` first** (hand the human the kickoff; resume `/factory plan` once the linted `dod.yaml` is committed). This exists because the factory is a *hill-climbing machine*: without an epic-grain target the per-story proxies saturate at 100% (Goodhart) while the real goal drifts (the 2026-06-12 post-mortem root cause). **Exempt classes — skip the gate (acceptance is already falsifiable in tests):** infra, soak, DS-conformance, docs, or any epic whose done-signal is a forward-sensor + computed-style conformance + console-guard; **record the exemption in the epic's Linear project description.** A **single already-scoped story** or a **small add** (e.g. "add a toggle to X") skips the kickoff and goes straight to decomposition. *(Project-authoritative statement of this default lives in the consuming repo's CLAUDE.md "The Factory" section; the mechanics live in the `epic-kickoff` skill + `dod-lint`.)*

1. Dispatch **codebase-researcher** (Task) on the goal → capture findings.
2. Dispatch **story-writer** (Task) with the goal + findings. For a multi-part goal, ask it for a SHORT LIST of stories (each independently shippable), not one mega-story.
3. Create a Linear **Project** (the epic) via `save_project` (team above). Create one **issue per story** via `save_issue`: title = the story's one-liner, description = the full story + acceptance criteria + the **Factory Status** ledger block, state = Backlog, labels = [factory, Feature], project = the epic.
   - **Stamp each story's effort** — add ONE `effort-<level>` label: **`effort-medium`** for a trivial/mechanical single-file change (extraction-ish), **`effort-high`** for a normal build (the default), **`effort-xhigh`** for multi-file / migration / security / persona-visibility work. **Never `max`.** The heartbeat reads this label at launch (`Get-IssueEffort`); an unlabelled issue defaults to `high`. This is the per-issue thinking-budget dial (effort is set once per session, tree-wide — not per agent).
   - **Wire dependencies as Linear `blocks` relations** (`issueRelationCreate`, type `blocks`) — NOT `related`. If story B needs story A's merged output, create "A `blocks` B". These relations are the **single machine-readable dependency gate** that both this orchestrator and `factory-gate.ps1` read. Never encode a hard dependency as description prose or leave it to judgment.
4. **STOP and present the story list to the human** (titles + acceptance criteria + the Linear project link). This is the single plan-level gate: the human steers — approve, edit, add, or drop stories — before any building. Do not start `/factory run` until they approve.

## `/factory run [<issue-id>]` — drive ONE issue to merged (the goal-session unit)

Parallelism is achieved across **sessions**, not within one. The scheduler (`factory-heartbeat.ps1`) launches up to 3 detached **per-issue `/goal` sessions**, each invoking `/factory run <issue-id>` in that issue's own worktree. So this command's job is to drive **one** issue from wherever its ledger sits to **merged**, then stop.

- **`/factory run <issue-id>`** (what a goal-session runs) → drive exactly that issue. Each turn: do the next idempotent ledger step for THIS issue, **persist the ledger**, and surface the ledger + PR/CI state so the `/goal` evaluator can judge completion. The wrapping `/goal` re-invokes turns until the issue is merged + `Done` (or its turn cap). Do **not** pick up other issues — that's the scheduler's job.
- **`/factory run`** (no id, **interactive**) → do NOT dispatch builders inline (it hijacks the user's chat). Report the board (`list_issues`) and note the scheduler/heartbeat will drive each eligible issue in its own background goal-session. Then stop.

> **Worktree isolation (never touch the user's main tree).** The issue builds in its own out-of-repo worktree at `C:\AI Projects\factory-worktrees\<issue-identifier>` (the scheduler creates it; the goal-session runs there). The orchestrator NEVER `git checkout`s a `factory/*` branch in the primary working tree — that tree always stays on `main`. **Do NOT remove the worktree yourself** — the heartbeat reaps it once the issue reaches Done (a session can't remove the worktree it runs inside, and attempting it just triggers a needless approval prompt). Your last act is marking `merged`/Done; teardown is the heartbeat's job.

Per-issue loop (within the goal-session, one step per turn):

> **Lane selection (read the labels first).** The issue's ledger + step table depend on its
> labels: a **`research`** label → the **Research-lane** (below); an **`express`** label → the
> **Express-lane**; neither → the full build pipeline. The ledger block already in the
> description tells you which; dispatch the agents from that lane's table.

1. **Confirm this issue is actionable, then immediately mark it `In Progress`.** It must not be `Done`/`Canceled`, must not carry the `blocked` label, and every issue that `blocks` it must be Done/Canceled (machine-readable dependency gate — `factory-heartbeat.ps1`'s eligibility query mirrors it exactly, so a launched issue is normally already eligible; re-confirm in case state changed). If it's blocked or already merged, say so and stop. **Otherwise, as the FIRST action, set its Linear state to `In Progress`** — an issue with an agent actively working it must NEVER sit in `Backlog`, so the board always shows at a glance what is being built (and a crashed/relaunched session re-confirms it idempotently). The human never touches Linear to promote; the later `spec`/`build` steps never move the state backward.
2. **Read its ledger.** Find the first unchecked step whose artifact is also absent.
3. **Set the board's live signal, then run the step.** *First*, surface what is about to run: set the issue's **Factory Activity** label to this step's agent (`spec`→`spec-writer`, `backend`→`backend-builder`, `frontend`→`frontend-builder`, `build`→`backend-builder` then `frontend-builder`, `verify`→`test-verifier`, `validate`/`review`→`implementation-validator`, `research`→`researcher`, `pr`/`merged`→`orchestrator`) and rewrite the `active:` ledger line. Label ids are in `.claude/factory.config.json` → `linear.activity.members`; it is a **single-select** group, so write the full label set (current labels **minus every activity member**, plus this one) and the prior activity label falls off. This is the real-time "which agent" the board shows — the heartbeat owns `stalled`/`paused` and clears the group when the issue leaves In Progress, so you never set those. *Then* dispatch the matching agent (Task), passing only what it needs (story, spec, prior summaries — pull from the issue + comments). Per-step actions (**chain mode** — `factoryTopology: chain`; under the default `lean` topology the goal-session runs the [Lean build path](#lean-build-path-factorytopology-lean--the-default-wave-3) table instead, and the rules around this table — actionable check, mark In Progress, board liveness, gate-before-PR, rebase, auto-merge, loop-guard, Z1 — apply to BOTH topologies):

   | Step | Agent | On success |
   |---|---|---|
   | spec | spec-writer | post brief as a comment; check `spec` (state is already **In Progress** from pickup — do not move it back to Todo) |
   | backend | backend-builder | ensure branch `factory/<id>`; commit; post summary comment; check `backend` (state already In Progress) |
   | frontend | frontend-builder | commit; post summary comment (incl. API-consumption note); check `frontend` |
   | verify | test-verifier | commit acceptance tests; post per-criterion report comment; if any FAIL → uncheck the responsible builder, record the failing criterion, bump loop-count, leave `verify` unchecked; else check `verify` |
   | validate | implementation-validator | post severity-grouped comment; if Critical → uncheck responsible builder, bump loop-count; file any proposed `factory-bug`/`factory-story` issues (Backlog) **stamped so the scheduler will actually pick them up** — a regression **bug** gets labels `[Bug, factory, express]` + the 6-row express ledger (Bug-lane, below); a follow-up **story** gets `[Feature, factory]` + the full ledger; if it edits the same files as an in-flight sibling, wire `blockedBy` that sibling. **A bug filed with only the `Bug` label is invisible to the heartbeat and strands forever** — always add `factory`. Then check `validate` |
   | docs | (orchestrator) + `doc-author` skill | **Non-blocking documentation actuator — never blocks `pr`/`merged`.** Diff `factory/<id>` vs `origin/main`. **(a) Nav refresh (always):** reconcile `feature-index.yaml` + the target package's `CLAUDE.md` index for the new surface, and regenerate the agent front door (`llms.txt`/`AGENTS.md`) if the nav surface changed — run `/update-context` in **autonomous mode** (it applies safe index fixes and enqueues a doc card for anything ambiguous rather than asking a human). **(b) Human-facing/intent pass (conditional):** if the diff touches human-facing behavior or the intent model — files under the package `uiDirs`/`pages`/`features`, OR `projectDeal*`/`schemas/`/`*/documentation/*`, OR any persona-visibility change — run the **`doc-author`** skill in **autonomous mode** (verify-only: document only what the diff proves; `TODO`/escalate the rest) to update the human `docs/` reference + a changelog entry. **Open a SEPARATE docs PR** from a `docs/<id>` branch cut off `origin/main` (use a temp `git worktree` so the feature worktree stays on `factory/<id>`): `gh pr create` → `gh pr merge --squash --auto` — **never direct-commit to main**. If nothing human-facing changed → **no-op** (note "no human-facing change"). On any failure (doc-author, the docs PR, or update-context) → **enqueue a tracked doc card** via the No-Dead-End sink (`.claude/scripts/factory-enqueue.ps1 -Label system-health -DedupKey "docs-<id>"`) and proceed. Check `docs` regardless — this step has **no red state** (it never unchecks a builder, bumps loop-count, or blocks the feature). |
   | pr | (orchestrator) | **Gate before PR (do this FIRST):** run the target package's FULL gate in the worktree — `npm --prefix <pkg> run typecheck`, `npm --prefix <pkg> run lint`, `npm --prefix <pkg> run test`. If ANY fails, do **NOT** open a PR: uncheck the responsible builder, comment the failure output, bump loop-count, leave `pr` unchecked, and loop back. **A builder must never ship a red gate — skipping this is exactly what let REA-25 merge broken.** Only on a fully green local gate: **rebase the story branch onto current `origin/main`** (`git fetch origin` → `git rebase --onto origin/main <branch-point> factory/<id>`), since dependencies that merged via *squash* leave this branch on a stale base and GitHub reports phantom add/add conflicts; then open PR via `gh pr create` referencing the issue + epic; **enable CI-gated auto-merge: `gh pr merge --squash --auto --delete-branch`** (the `main` ruleset merges only when **all four required checks** — `design-system`/`prototype` × `typecheck·lint·test` + `design-system (e2e · conformance)` + `prototype (e2e · qa)` — are green; no human); post PR link comment; set state **In Review**; check `pr` |  *(**Code-enforced (B15):** the `factory-transition-gate` PreToolUse hook **blocks `gh pr create`** on a `factory/*` branch unless the branch diff vs `origin/main` contains a committed test file — a deny means `verify` hasn't produced acceptance tests yet; run it, commit the tests, then retry.)*
   | merged | (orchestrator) | `gh pr view --json state,mergedAt`. **Never mark `merged`/Done while the PR is unmerged.** If still **OPEN**, run `gh pr checks`: a **FAILED** required check is a CI loop-back → read the failing log, fix it in the worktree (re-run the gate, fix, commit, push), bump loop-count, persist, and **stop cleanly** (auto-merge re-evaluates after CI re-runs); **PENDING/queued** checks → stop cleanly and re-check next wake (do NOT spin turns waiting). Only when `state == MERGED`: set state **Done** (dependents auto-unblock via `blocks` relations); **clear the Factory Activity label** (issue is Done — strip every activity member); log a one-line merge notice; check `merged` |  *(**Code-enforced (B15):** the `factory-transition-gate` PreToolUse hook **blocks the `save_issue` that sets state → Done** unless the issue's PR (`factory/<id>`) is actually `MERGED` — so a CI-red/open PR can never be marked Done. A deny here = the PR isn't merged; stop cleanly and re-check next wake.)*

> **Target package per issue.** The issue's **TARGET PACKAGE** (`prototype` OR `design-system`) is determined per issue from the **spec's "Files that will change"** (the spec-writer names it). Builders work in that package only. The worktree is a clone of the **whole repo**, so both packages are reachable — no extra setup. For a **UI-only target (design-system, no MSW)** the spec lists no data-layer files: the `backend` ledger step is a **no-op/skipped** (backend-builder reports "no backend work for this target" and hands off), and `frontend` then runs as usual.
>
> **Effort is per-ISSUE, set at LAUNCH (see CLAUDE.md → "Effort & model economics policy").** You do NOT (cannot) set effort per agent — every Task subagent inherits the goal-session's launch `--effort`, which the heartbeat sets from the issue's **`effort-<level>` label** (default `high`). So the lever is the label: at `/factory plan` you stamp each story's effort; if `spec-writer` later returns **change-class: check-it-twice** and the issue isn't already `effort-xhigh`, **bump its label to `effort-xhigh`** (it applies tree-wide on the next launch/relaunch). The adaptive-escalation ladder already raises a looping issue one tier per loop — ceiling `xhigh`, **never `max`** (a persistent xhigh failure goes to the loop-guard → `blocked` → a human, not to more compute).

> **Board liveness (Factory Activity label).** The single-select **Factory Activity** label group (ids in `factory.config.json` → `linear.activity`) shows, on the card the human watches, what an In-Progress issue is doing *right now*. **You (the goal-session) set the AGENT member at each step's start (step 3) and clear it at `merged`.** The **heartbeat** owns the parts only it can see: it marks `stalled` when an In-Progress issue has no live session at a wake, `paused` for a Telegram-approval wait, and clears the group once the issue is no longer In Progress — **never set `stalled`/`paused` yourself.** So "In Progress + no exception label" = being actively worked by the named agent; `stalled` persisting across wakes = genuinely wedged; `paused` = awaiting the human's Telegram tap. Design: engineering/2026-06-04-factory-board-liveness.md.

> **Durable approval pause (Z1 vetting).** If a tool call is blocked with a reason containing `Z1_PENDING`, the action needs human approval and a Telegram prompt was already posted. This is **not a failure** — do NOT bump loop-count or add `blocked`. Comment "⏸ Paused — awaiting Telegram approval for: `<action>`" on the issue, persist the ledger unchanged, and **stop this run cleanly**. The scheduler resumes the issue automatically once the human approves (the decision store gates re-eligibility; the approved action is honored on the next run, a denial routes to `blocked`).

> **Documentation step (the `docs` ledger row) — docs stay current at ship time so they can't rot.** Autonomous shipping needs *more* durable docs, not fewer: a feature whose narrative lives only in Linear comments leaves no in-repo trail. The `docs` step fixes that and is **non-blocking by construction** (no red state — a docs problem never blocks the code it documents) and **forward-only** (only issues planned after this contract shipped carry the row, so it never retroactively wedges an in-flight issue). It runs as a **sensor → actuator** in two halves: **(a)** the *nav refresh* keeps the agent-navigation layer (`feature-index.yaml`, the folder `CLAUDE.md` indexes, `llms.txt`/`AGENTS.md`) reconciled with the new surface — the deterministic, always-on half that makes a drifted index self-correct on the next ship; **(b)** the *doc-author pass* fires **only** on a human-facing/intent change and opens a **verify-only docs PR** (documents what the diff proves, `TODO`s the rest, never direct-commits). Anything ambiguous becomes a tracked doc card (the No-Dead-End sink), never a silent gap. Design: `plans/2026-06-08-documentation-system.html` (P2 + P3).

4. **Loop guard:** if loop-count ≥ 3 on this issue with an unresolved Critical/verify failure → add `blocked` label, comment why, and **log the loop** for the self-improvement engine (append to `factory-metrics`). The `blocked` label drops it from the scheduler's eligibility, so the goal-session ends.
5. **Persist the ledger** to the issue description after EVERY step. Then surface the updated ledger + PR/CI state and let the turn end — the wrapping `/goal` evaluator re-invokes the next turn (next step for THIS issue) until it is merged + `Done`, or the turn cap is hit. Per-step persistence — not chaining everything in one turn — is what keeps the issue crash-safe (a dead session is relaunched by the scheduler and resumes from the ledger). Never start a *different* issue in this session.

### Pacing: the heartbeat is a reconciling scheduler
`factory-heartbeat.ps1` does **not** drain issues itself. Each short wake: (1) prunes dead in-flight markers, (2) computes eligible issues (the same dependency/`blocked` gate as step 1), (3) launches up to **3** detached **per-issue `/goal` sessions** — `claude -p "/goal …drive REA-X to merged…"` in REA-X's worktree — one per free slot, recording a `<id>.lock` marker, then exits.
- **Each goal-session is the driver for its one issue.** `/goal` re-invokes turns (each = one ledger step here) until the issue is merged + `Done` or its turn cap. The session is `--dangerously-skip-permissions` (auto-approve tools) + `/goal` (auto-continue turns) = fully unattended.
- **The 5-min cadence is the reconcile/restart clock**, not a per-step clock: it tops up to 3 in-flight and relaunches any issue whose session died (it resumes from the Linear ledger). A dead session loses ≤1 step.
- **Interactive sessions do NOT drive execution.** A human invoking `/factory run` gets the board + "the scheduler will drive each issue in its own goal-session," not an inline build.

## Rules

- Never skip the plan-level human gate in `/factory plan`.
- Never run frontend before backend; never verify before both builders; never validate before impl exists.
- Pass each agent only what it needs — keep contexts clean.
- If an agent reports it cannot complete, stop that card, comment the reason, and surface it (don't paper over).
- The whole point of one-step-per-run + Linear-as-ledger is resumability: any run, on any fresh session (incl. the heartbeat), continues correctly.

## Parallel execution — one goal-session per issue, default ON

Parallelism happens at the **process** level: the scheduler runs up to **3** independent per-issue `/goal` sessions at once, each in its own out-of-repo worktree, so they never clobber each other and the user's main tree is untouched. There is no in-session chaining of multiple issues.

- **Isolation:** the scheduler creates `git worktree add "C:\AI Projects\factory-worktrees\<id>" -b factory/<id> origin/main` (see superpowers `using-git-worktrees`). Path is **outside the repo** so worktrees never appear in the main tree's `git status`. The **heartbeat** reaps the worktree once the issue reaches Done (`Prune-MergedWorktrees`) — the goal-session never removes its own worktree.
- **Concurrency cap:** at most **3** in-flight goal-sessions (`$MaxConcurrent` in `factory-heartbeat.ps1`). The scheduler tracks live sessions via `.claude/logs/factory-inflight/<id>.lock` (PID) markers and only fills free slots.
- **Dependencies, not overlap-prediction, are the gate:** the scheduler only launches issues whose `blocks`-blockers are all Done (machine-readable). Upfront file-overlap detection is intentionally dropped — a spec's "Files that will change" doesn't exist until that issue's own session runs (chicken-and-egg). Stories from `/factory plan` are decomposed to be independently shippable; the rare same-file collision between two "independent" issues is caught **reactively at merge**, below.
- **Merges are automatic (no human, no manual ordering):** each PR carries `--auto` and squash-merges when its CI is green. Rebase the branch onto current `origin/main` **before opening its PR** (the `pr` step) — because PRs squash-merge, a branch cut before a sibling merged sits on a stale base → phantom add/add conflicts. Rebase onto current main (replay own commits with `--onto`), never a content merge — verify with `git merge-tree --write-tree origin/main <branch>` showing no `CONFLICT` lines before pushing. If CI fails or a genuine conflict appears, that PR's auto-merge simply won't land; the goal-session surfaces it (loop-guard / `blocked`) rather than forcing it, and it's retried on a later wake once the colliding sibling has merged.

## Express-lane (opt-in)

**Use for medium, well-scoped changes where the story is already clear; the full pipeline remains the default until cycle-time data justifies promoting it.** Do NOT make express the default — the full `research → story → spec → build → verify → validate → PR` pipeline above stays the default for every issue **unless** the issue carries the `express` label.

**Trigger:** an issue with the **`express` label**. Nothing else changes routing — no label, full pipeline.

**What it skips:** the separate **codebase-researcher** and **story-writer** steps. The **spec-writer reads the issue directly** (title + description + acceptance criteria already in the card) and produces the brief. Everything from build onward is identical — same builders, same verify, same validate, same auto-merge gate. Verify and validate are NOT skipped; the safety floor is unchanged.

**Reduced ledger** — an `express`-labelled issue uses this 6-row Factory Status block (no `research`/`story` rows; the spec row notes it read the issue directly):

```
## Factory Status  (express-lane)
- active: (none yet)   (rewritten at each step's start; mirrored by the issue's Factory Activity label)
- branch: factory/<issue-identifier>   (worktree: C:\AI Projects\factory-worktrees\<issue-identifier>)
- [ ] spec        (artifact: "spec-writer" comment — read the issue directly, no research/story handoff)
- [ ] build       (artifact: backend then frontend commit(s) on branch; one ledger row, two agents in order)
- [ ] verify      (artifact: "*.acceptance.test.*" + "test-verifier" comment)
- [ ] validate    (artifact: "implementation-validator" comment, no open Critical)
- [ ] docs        (artifact: docs PR link OR "no human-facing change" note OR enqueued doc card — NON-BLOCKING, never blocks pr)
- [ ] pr          (artifact: PR link comment + auto-merge enabled + state In Review)
- [ ] merged      (artifact: PR merged on origin/main; state Done; worktree reaped by the heartbeat)
- loop-count: 0
```

Per-step actions are the same rows as the full table, with two differences:

| Step | Agent | On success |
|---|---|---|
| spec | spec-writer | dispatch with the **issue itself** as input (no research/story summaries to pass); post brief as a comment; check `spec` (state already **In Progress** from pickup) |
| build | backend-builder **then** frontend-builder | run backend, commit; then frontend, commit; post one summary comment per builder; check `build` (state already In Progress) |

`verify`, `validate`, `docs`, `pr`, `merged` are byte-for-byte the full-pipeline rows above (same agents, same auto-merge, same loop-guard, same Z1_PENDING durable-approval rule, same per-issue effort policy; `docs` is the same non-blocking documentation actuator). Never run frontend before backend even though they share one ledger row.

> **Promotion gate.** Express stays opt-in until the `factory-metrics` cycle-time data shows it ships medium issues faster *without* a higher validator-loopback or post-merge-bug rate. `factory-retro` owns that call — it may propose flipping the default; this skill does not pre-decide it.

## Research-lane (the deliverable is a doc, not code)

**Trigger:** an issue with the **`research` label** (created by the factory-inbox `type: research`
drop, or by hand). When `/factory run <id>` sees that label, run **this** lane instead of the
build pipeline — there are no builders and no acceptance tests; "done" = a sourced doc merged.

**Reduced ledger** — a `research`-labelled issue uses this 4-row Factory Status block:

```
## Factory Status  (research-lane)
- active: (none yet)   (rewritten at each step's start; mirrored by the issue's Factory Activity label)
- [ ] research    (artifact: research/<date>-<slug>.md written; all questions ANSWERED or depth/time budget reached)
- [ ] review      (artifact: "implementation-validator" research-rubric comment; every question sourced, no unsupported claims)
- [ ] pr          (artifact: doc PR link comment + auto-merge enabled + state In Review)
- [ ] merged      (artifact: PR merged on origin/main; state Done; worktree reaped by the heartbeat)
- loop-count: 0
```

| Step | Agent | On success |
|---|---|---|
| research | **researcher** | dispatch with the issue's `Questions:` list, instructing it to run the **`deep-research`** skill — resume any prior `research/*-<slug>.md`, then write/advance `research/<date>-<slug>.md` with every question ANSWERED + sourced (or a depth/time budget reached). Commit the doc on `factory/<id>`; post a summary comment; check `research`; set state **In Progress** |
| review | **implementation-validator** | run a **research rubric** (not the code rubric): is every stated question answered, is every claim sourced (URL/path/inference-tag), are contradictions surfaced, no OPEN question silently dropped? Post a severity-grouped comment. If a Critical gap (an unanswered required question or an unsupported claim) → uncheck `research`, bump loop-count; else check `review` |
| pr | (orchestrator) | rebase onto `origin/main`; open the **doc PR** via `gh pr create`; enable CI-gated auto-merge (`gh pr merge --squash --auto --delete-branch`); post PR link; set state **In Review**; check `pr` |
| merged | (orchestrator) | confirm merged on `origin/main`; set state **Done**; check `merged` (the heartbeat reaps the worktree) |

`deep-research` is compaction-surviving and resumes from its own findings file, so a long spike
survives across wakes; the loop-guard (cap 3 → `blocked`) still applies. Same Z1_PENDING durable-
approval rule and per-issue effort policy as the build lanes (research/review default `high`).

## Bug-lane (how the factory treats BUGS — not a separate trigger, a routing default)

A bug is not a feature with a `Bug` label — it carries **less unknown** than a feature, so it gets **less front-end process**. A well-filed bug report already supplies the story (its *Observed vs Expected* **is** the acceptance criteria) and, when it names a location, the research too. Running the full `research → story → spec` front-end on it just re-derives what the report already handed you — the wrong amount of process.

**Default routing: a bug rides the EXPRESS lane.** Stamp a fileable/triaged bug `[Bug, factory, express]` and give it the 6-row express ledger. The `express` trigger then does the rest: it skips `codebase-researcher` + `story-writer`, `spec-writer` reads the card directly, and build → verify → validate → auto-merge are byte-for-byte identical (the safety floor is **never** reduced for a bug).

**The discriminator is "is the root cause localized in the report?" — NOT severity.**
- **Cause localized** (names the file / the failing path / the pattern to mirror) → **express** (the default). Example: REA-30 named `LenderConditions` + the `conditionsTotal === 0` path + "mirror RecordingTracker" → express.
- **Cause NOT localized** (intermittent, no named file, cross-cutting, "sometimes wrong, unclear why") → **promote to the full pipeline** so `codebase-researcher` does a systematic-debugging pass *before* anything is specced. Drop the `express` label, use `[Bug, factory, Feature]` + the full ledger. This is the escape hatch — pay for research only when you actually need to *find* the cause.

**Repro-first twist (the one thing express does differently for a bug):** the `verify` step writes the regression assertion to **fail on current `main` first** (red → green), proving the fix addresses the *actual* defect, not just that tests are green. Persona-visibility bugs should carry the **`effort-xhigh`** label (check-it-twice) so the whole session runs at xhigh.

**Eligibility is the whole point:** validator-filed bugs are born with only the `Bug` label and are therefore **invisible to the heartbeat** — the `validate` step above (and any human triaging a bug into the queue) MUST add `factory` (+ `express` for the localized default) or the bug strands in Backlog forever. If the bug edits the same files as an in-flight sibling, wire `blockedBy` so they don't collide at merge.

## Epic-completion (the outcome loop) — the whole-product verify+learn edge

Everything above drives **one issue** to merged and is excellent there. But the **product** only
exists at the **whole-epic** altitude, where the per-story loops can't see it — the 2026-06-12
post-mortem's root cause: the per-component proxy (box-model conformance) saturated at 100% (Goodhart)
while the real goal drifted, because there was **no target, no evaluator, no definition of done** at
the epic grain. This section closes that loop (Moves 2.3/2.4 of
`plans/2026-06-12-outcome-loop-build-plan.html`). It runs **once per epic, after the epic's last story
merges** — sense the outcome, classify the gap, route it. It is **background-only** (the heartbeat
launches an `/epic-eval` session; never inline in a human chat), and it **never blocks story merges**
(those already auto-merged; this judges the *assembled whole*).

**Trigger + idempotency.** An epic = a Linear **Project** with a committed **`dod.yaml`** (produced by
`/epic-kickoff`). The epic is *eval-eligible* when **every** issue in the Project is `Done`/`Canceled`
and the epic has **not** already been evaluated to a terminal verdict (idempotency marker: an
`epic-evaluated` label on the Project **or** a pinned "Epic DoD verdict" comment carrying the last
verdict + loop-count). Re-running is safe — it re-reads that marker and resumes.

> **The launch wire (sensor → actuator) — WIRED.** Detecting "epic's last issue just went Done" and
> launching the `/epic-eval` session is the **heartbeat's** job (`factory-heartbeat.ps1` →
> `Invoke-EpicEvalScan`), mirroring how it launches per-issue goal-sessions. Each wake it finds every
> epic whose factory issues are all `Done`/`Canceled` **and** that has a committed
> `prototype/documentation/dod/<slug>.yaml` (`<slug>` = the sanitized Linear Project name — the same
> path `/epic-kickoff` writes), and — if the epic's **completion signature** (the sorted set of its
> factory-issue ids) changed since the last eval — launches one `/epic-eval` in a clean `origin/main`
> worktree. It is **forward-only / inert**: an epic with no DoD is never auto-evaluated, so this fires
> only on epics that went through `/epic-kickoff`. A human can still run `/epic-eval <project>` by hand.
> The per-epic **cap-3** is enforced here (in the verdict comment), not in the heartbeat — the
> signature only governs *when a fresh judgment round is warranted* (e.g. after remediation merges).

**The step (idempotent, one verdict per run):**

1. **Locate + re-lint the DoD.** Find the epic's `dod.yaml`; run `node eval-suite/dod-lint.mjs <path>`
   defensively. If it doesn't exist or fails lint → **escalate "sharpen the DoD"** (you can't judge
   against a target that isn't measurable) and stop. Set the Project's live signal to `epic-eval`.
2. **Dispatch the `outcome-evaluator` agent** (Task) with the `dod.yaml` + the merged product. It runs
   the named journeys, judges `cohesion_bar` via its evaluator rubric, **generates the packet**
   (`node eval-suite/epic-packet.mjs --epic <id> --dod <path> --run`, then re-renders with
   `--verdict <its block>`), and returns the **machine-readable verdict block** (`verdict`,
   per-criterion `result`+`confidence`+`divergence{class,route}`, `packet`, `escalate`,
   `escalation_reason`). You route on **that block**, not its prose.
3. **Route on `verdict`:**

   | `verdict` | Action |
   |---|---|
   | **`dod-met`** | Post the packet link + per-criterion table as the Project's "Epic DoD verdict" comment; **notify the human (Telegram) for packet sign-off** — *escalate-on-divergence-only*, so a clean epic runs to packet with **no human stop**. Stamp `epic-evaluated`. The epic is done. |
   | **`diverged`** (≥1 `fixable`) | Enter **bounded auto-remediation** (M2.4, below). |
   | **`ambiguous`** (≥1 `ambiguity`) | A criterion can't be judged because it's *underspecified* — that's a **DoD** problem, not a build problem. **Escalate "sharpen the DoD" with the human**; do **not** spend build loops. Post the packet so they see exactly which criterion is fuzzy. |

4. **Bounded auto-remediation (the loop that makes this a loop, not a gate — M2.4).** For a `diverged`
   verdict, the `fixable` divergences each name a criterion + file/surface + what's wrong:
   - **Route the *specific* divergence list back to the build thread** (the agent/topology that owns
     that surface — in the current chain, file a `[Bug, factory, express]` remediation issue per
     fixable divergence with the failing criterion as its acceptance test, repro-first; under the
     M3 re-split, hand the list to the one build thread). It patches.
   - **Re-judge** — re-dispatch the `outcome-evaluator`. **Keep the remediation iff DoD-pass *strictly
     improves*** (AutoResearch keep/rollback: more criteria `met` than before). If it **plateaus**
     before `dod-met` → **stop and escalate with the packet** + the stuck divergences.
   - **Cap N cycles** (mirror the per-story validator loop-guard, **cap 3**), bumping a Project-level
     loop-count in the verdict comment and logging each cycle to `factory-metrics.jsonl` (same feed the
     retro mines). **Cap-exhaustion → escalate with the packet + the stuck divergences** — the human
     sees exactly what's stuck, in <60s, not a wall of logs.
5. **Escalation is never a dead-end** (No-Dead-End doctrine): every escalation carries the **packet
   link** (the 60s grokable artifact) and routes to a *tracked* surface — a Telegram prompt for
   sign-off/sharpen, or a Linear remediation card for a fixable divergence — never a log a human must
   remember to read. Log the terminal verdict to `factory-metrics.jsonl` so `factory-retro` can mine
   epic-level outcomes the way it mines story-level loop-backs.

**The convergence test this exists to pass:** on the next epic, *"the factory says DoD met"* and
*"the human, viewing the packet, agrees"* are the **same event**. Reads of this contract:
the `outcome-evaluator` agent (the judge), `/epic-kickoff` (the target), `eval-suite/dod-lint.mjs`
(the gate), `eval-suite/epic-packet.mjs` (the packet).

## Rules recap
- Plan-level human gate is never skipped — it is the **only** human gate (no PR-merge gate; CI-green ⇒ auto-merge ⇒ Done). A goal-session drives **one** issue to merged, one ledger step per turn, persisting after every step; `/goal` re-invokes turns until done. Parallelism = ≤3 concurrent goal-sessions launched by the scheduler. Linear is the source of truth. The user's main tree always stays on `main`; the factory works only in out-of-repo worktrees; execution is background-only. Loop-guard caps at 3 → `blocked` + log to `factory-metrics.jsonl`.

## Related
- Entry point: `.claude/commands/factory.md` (`/factory plan|run`).
- Continuity: `factory-heartbeat` skill (subscription + limit-aware self-pause).
- Build conventions the dispatched builders follow: `build-with-tests`.
- Self-healing: `factory-retro` mines `factory-metrics.jsonl` into prevention edits.
