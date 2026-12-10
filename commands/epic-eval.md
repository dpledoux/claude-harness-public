---
description: Run the epic-completion outcome loop on a finished epic — dispatch the outcome-evaluator against the epic's dod.yaml, generate the 60-second grokable packet, and route the verdict (DoD met → sign-off · fixable divergence → bounded remediation · ambiguity → sharpen the DoD). Usage: /epic-eval <epic-project-id-or-dod-path>
argument-hint: <Linear epic/project id  |  path to the epic's dod.yaml>
---

Invoke the **`feature-factory`** skill and run its **Epic-completion (the outcome loop)** section.

Arguments: `$ARGUMENTS`

This is the **outcome-altitude verify+learn edge** — it fires when an epic's last story has merged (the
heartbeat launches it; a human can run it directly on an epic). You are the orchestrator: you do **not**
judge the product yourself — you dispatch the **`outcome-evaluator`** agent against the epic's
`dod.yaml`, generate the packet via `eval-suite/epic-packet.mjs`, and route on its machine-readable
verdict per Move 2.3/2.4 of `plans/2026-06-12-outcome-loop-build-plan.html`:

- **`dod-met`** → post the packet + "DoD met"; notify the human for packet sign-off (no build loop, no stop).
- **`diverged`** (fixable) → bounded auto-remediation: hand the *specific* divergence list to the build
  thread, re-judge, cap N cycles, keep iff DoD-pass strictly improves; on plateau/cap → escalate with the packet.
- **`ambiguous`** → escalate "sharpen the DoD" with the human (don't burn build loops against a bad target).

Follow the skill's Epic-completion contract exactly (idempotency marker, the bounded loop, the
escalation rules). Run in the background, never inline in a human's interactive chat.
