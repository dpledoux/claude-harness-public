---
description: Generate an HTML plan for the given task and STOP. Opens the plan in Lavish Editor for an annotate-and-iterate review. Does NOT execute. Pair with /execute to implement after review.
argument-hint: "<task description — what should the plan cover>"
---

# /plan

You are generating an HTML plan for the user to review BEFORE any implementation begins. This is the explicit "plan, don't execute" surface.

## Argument

`$ARGUMENTS` — the task or scope to plan. If empty, ask the user for a one-line description.

## Mandatory behavior

1. **Invoke the [`plan-html`](../skills/plan-html/SKILL.md) skill.** Follow its full structural rules and quality checklist.

2. **Save the plan to the workspace** at `plans/YYYY-MM-DD-{slug}.html`. Date is today; slug derived from the task description (lowercase, hyphenated).

3. **Open it in Lavish Editor for review** (per the `plan-html` skill — this replaces the old static browser render). Hardened, non-negotiable invocation: telemetry off, pinned version, and **never** `setup hooks`.
   - Open: `$env:LAVISH_AXI_TELEMETRY=0; npx -y lavish-axi@0.1.20 "<absolute path to plans/...html>"`
   - Then **poll** for the user's annotations and iterate: `npx -y lavish-axi@0.1.20 poll "<path>"` (long-poll — run it in the background or with a shell timeout above 10 minutes, never short, never `--timeout-ms`). Apply feedback by editing the file (Lavish live-reloads the browser in place); reply and keep looping with `poll "<path>" --agent-reply "<what changed>"`.
   - **Headless / no-browser context:** skip the open + poll entirely — just leave the saved file. The long-poll would block forever with nobody to answer it.

4. **Output a brief summary** to the conversation (3–5 bullets max):
   - Section count and the section titles
   - Key inventories (e.g., "11 skills, 7 agents, 3 commands" if applicable)
   - Top 1–2 risks or open questions
   - The file path

5. **HARD STOP.** Do not:
   - Call TaskCreate for implementation phases
   - Begin writing files outside the plan itself
   - Run installation or setup commands
   - Call ExitPlanMode
   - Continue past this point on any "implicit go-ahead"

6. **Wait for one of these explicit signals before doing anything else:**
   - User runs `/execute plans/YYYY-MM-DD-{slug}.html`
   - User annotates in Lavish or fires a decision control (queued via `window.lavish.queuePrompt`) — treat as iteration: edit the file (Lavish live-reloads), `poll --agent-reply`, stop again
   - User says clearly "implement it" / "execute" / "build it" / "ship it" — confirm review first if uncertain

7. **If the user says something ambiguous** ("do it," "go ahead," "yeah"), respond once: *"Have you reviewed the plan in the browser? Want any edits before I implement?"*

## What this command does NOT do

- It does not implement anything.
- It does not commit anything to git.
- It does not modify code, configs, or settings outside of writing the plan file.
- It does not assume the user wants to proceed.

## Why this exists

Separating the *creation* of a plan from its *execution* is the whole point of the editable HTML pattern (per the Shihipar transcript). When generation and execution happen in one continuous flow, the editable interface is decorative — the user never gets a chance to interact with it. This command forces the pause.

Pairs with [`/execute`](execute.md) — that one's the gate to implementation.
