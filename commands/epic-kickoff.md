---
description: Co-author a per-epic Definition of Done (dod.yaml) with the human — interrogate taste into falsifiable, machine-or-evaluator-checkable criteria, then gate on dod-lint. The target the outcome-evaluator scores the finished epic against. Usage: /epic-kickoff "<epic goal>"
argument-hint: "<epic goal or Linear epic name>"
---

Invoke the **`epic-kickoff`** skill and act as the DoD co-author.

Arguments: `$ARGUMENTS`

This is the **front gate of an epic** — the human-in-the-loop step that fixes the missing target the factory's per-story loops never had (post-mortem: the product only exists at the whole-epic altitude). Your job is to sit WITH the human and turn their intent + taste into a `dod.yaml` whose every criterion is falsifiable — either a **machine** check (a real test owns it) or an **evaluator** check (a named LLM-judge rubric owns the taste). Do **not** accept vibes; interrogate them into a check.

Run the skill's flow: read `.claude/epic-dod.template.yaml` → **grill** the human per the skill's grill-with-docs discipline (one question at a time, explore-don't-ask, maintain `context.md` + ADRs, zoom-out on jargon for a non-dev) through outcome, journeys, cohesion bar, done/non-goals, criteria, **and the required anti-Goodhart saturation probe** ("what would let this pass but still be wrong?") → draft `dod.yaml` next to the epic → **run `node eval-suite/dod-lint.mjs <file>` and do not finish until it exits 0** (the deterministic measurability gate). Then hand the path back so the epic can build, with the outcome-evaluator (Move 2) set to score the finished product against this file.
