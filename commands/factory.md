---
description: Run the agent factory — decompose a goal into Linear stories (one human gate); the scheduler then drives each story to a CI-gated auto-merge in its own per-issue /goal session. Usage: /factory plan "<goal>" | /factory run <issue-id>
argument-hint: plan "<goal>"  |  run <issue-id>
---

Invoke the **`feature-factory`** skill and act as the orchestrator. Do NOT do any specialist's work yourself — dispatch the seven factory agents via the Task tool and manage state in Linear.

Arguments: `$ARGUMENTS`

Routing:

- **`plan "<goal>"`** → run the `/factory plan` flow from the skill: codebase-researcher → story-writer (decompose into a short list of independently-shippable stories) → create a Linear Project + one issue per story (Backlog, label `factory`, with the Factory Status ledger in each description) → **STOP and present the story list for human approval.** This is the single plan-level gate. Do not start building until approved.

- **`run <issue-id>`** (e.g. `/factory run REA-31`) → drive **that one issue** to merged. Each turn: do the next idempotent ledger step for this issue, dispatch the right agent, **persist the ledger**, and surface the ledger + PR/CI state. This is the unit a per-issue `/goal` session runs; the wrapping `/goal` re-invokes turns until the issue is merged + `Done`. When `verify` + `validate` are green, the `pr` step opens the PR with CI-gated auto-merge; the `merged` step sets `Done` and removes the worktree. Do not pick up other issues.

- **`run`** (no id) → this is **not** the execution path. Parallel execution is driven by the scheduler (`factory-heartbeat.ps1`), which launches up to 3 detached per-issue `/goal` sessions, each running `/factory run <id>` in its own out-of-repo worktree. So when invoked **interactively with no id**, do NOT dispatch builders inline (that hijacks the user's session) — report the board and note the scheduler will drive each eligible issue in its own background goal-session. Then stop.

- **no/unknown args** → briefly explain the two subcommands and show the current board: `list_issues` for team `Real-estate-deal-ecosystem` with label `factory`, grouped by state.

Follow the `feature-factory` skill's state machine, ledger, idempotency, and loop-guard rules exactly. Use the durable Linear IDs from the skill.
