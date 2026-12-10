---
name: setup-metrics
description: Instrument a shipped feature so you can tell if it worked — the north-star/input/health metrics to watch, with success thresholds, and the feedback that loops back into discovery. Use after something ships, when the user asks "how do we know if this worked / what should we track", or when the discovery brain closes the loop. Defines what to measure, not the dashboard code.
---

# setup-metrics

Closes the discovery loop: a feature isn't done when it merges, it's done when you know whether it moved the outcome. Defines the measurement + the feedback path back to discovery. Usually invoked by the `product-discovery` brain after a feature ships (or when planning a launch).

## Method

1. **Tie to the outcome** — which north-star / OKR does this feature move? (from `okrs-north-star`).
2. **Define the metric set** — the **input metric** this feature targets, the **north-star** it should nudge, and the **health/guardrail** metrics that must not regress.
3. **Set success thresholds + a read date** *before* launch (e.g. "activation +5pts within 30 days"); pre-commit what "it worked / it didn't" looks like (mirrors the experiment kill-criterion discipline).
4. **Name the events/data** needed to compute each (so engineering can instrument); flag anything not yet tracked.
5. **Wire the feedback path** — where results land (`analytics/`), and that misses + new signals route back through `triage-requests` into discovery.

## Output & handoff
- File the metric plan + later results in `analytics/` (dated). Hand back to the brain → results either validate the outcome or **loop back** to discovery via `triage-requests`.

## Consult the wiki
Reference `wiki-lookup` for north-star/input metrics, activation/retention metric design, and guardrail metrics.

## Anti-patterns
- ❌ Tracking outputs (shipped, clicks) with no tie to an outcome. ❌ No pre-set threshold/read-date (un-falsifiable). ❌ Results that don't feed back into discovery.

## Related
`product-discovery` · `okrs-north-star` · `triage-requests` · `outcome-roadmap` · `wiki-lookup`
