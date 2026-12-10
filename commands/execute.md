---
description: Execute a previously-generated HTML plan. Requires the plan file path as an argument — there's no implicit "the plan I just made" lookup. Confirms review before starting.
argument-hint: "<path to plan file, e.g., plans/2026-05-23-environment-setup.html>"
---

# /execute

You are executing an HTML plan that was previously generated (typically via `/plan`). This command is the explicit gate for implementation — without it, no plan auto-executes.

## Argument

`$ARGUMENTS` — path to the plan file. Required. If absent, list the recent plans in `plans/` and ask the user which one.

## Step 1: Validate the plan exists

```bash
test -f "$ARGUMENTS" && echo "ok" || echo "missing"
```

If missing:
- Check `plans/` for similarly-named files; suggest if found.
- Check `~/.claude/plans/` in case the user pointed at an ephemeral one — suggest copying to workspace first via `/save-plan`.
- Don't guess; ask the user to clarify.

## Step 2: Read the plan

Read the file. Confirm it has the plan-html structure:
- A hero with title and date
- Numbered phases (§03 typically)
- A verification section
- A risks section

If the file is NOT a plan-html artifact (e.g., a raw markdown todo or an unrelated file), surface that and ask for confirmation before treating it as a plan.

## Step 3: Confirm review

Output:

```
Ready to execute: <plan title>
File: <path>
Phases: <N>

Confirm you've reviewed the plan and any edits are already saved. Reply "yes" or "go" to proceed; reply with edits if any.
```

**Wait for explicit confirmation.** Do not start until the user signals go.

## Step 4: Create tasks from phases

Parse the phases (§03 in plan-html structure) and create one TaskCreate entry per phase. Each task's description should include the phase's checkpoint criterion verbatim.

## Step 5: Execute phase by phase

For each phase, in order:

1. Mark its task `in_progress`.
2. Perform the work described.
3. Run the checkpoint check at the end of the phase.
4. Mark the task `completed`.
5. Briefly summarize what was done before starting the next phase.

If a phase fails its checkpoint:
- Mark the task as remaining `in_progress`.
- Surface the failure to the user.
- Do not proceed to the next phase without resolution.

## Step 6: Final commit

After all phases complete:
- Run `git status` and show what changed.
- Stage and commit with a structured message referencing the plan.
- Push if the repo has a remote and the user hasn't opted out.

## Conventions

- One plan = one commit (or one PR if branching strategy in use).
- Commit message references the plan: `<feature>: implement <plan-file>`.
- Plan file is NOT deleted after execution — it's the historical record.
- Update `plans/CLAUDE.md` status (Draft → Implemented).

## When NOT to use this

- For bug fixes (use `bug-investigation` skill directly).
- For exploratory work (no plan should exist).
- If the plan is genuinely stale (the underlying world has moved) — surface and regenerate via `/plan` first.

## Why this exists

This is the gate that makes "plan → review → execute" structural rather than behavioral. With `/execute` as a required, explicitly-typed step, the editable interface in the plan actually gets used. Pairs with [`/plan`](plan.md).
