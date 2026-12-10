---
name: design-experiments
description: Design the cheapest test that could falsify a risky assumption — hypothesis, method, metric, success threshold, and kill criterion. Use after assumptions are prioritized, or when the discovery brain reaches experiment design, to validate before building. Prefers skin-in-the-game evidence over opinions. Produces runnable tests, not a build spec.
---

# design-experiments

Turn the top leaps of faith into fast, cheap tests that could prove them wrong *before* you build. The aim is maximum learning per dollar, with a pre-committed line for "this killed the idea." Usually invoked by the `product-discovery` brain.

## Method

For each prioritized assumption:

1. **Hypothesis** — the falsifiable statement and the "fails if…" condition (carried from prioritization).
2. **Cheapest method that could falsify it** — prefer **skin-in-the-game** signals (Savoia: a pre-order, a fake-door click-through, a signed LOI, a paid pilot) over opinions ("would you use this?"). Surveys/interviews are evidence about *past behavior*, not stated intent.
3. **Metric + success threshold** — the number you'll read and the bar set *before* running (e.g. "≥30% of the 50 emailed click the fake-door CTA").
4. **Kill criterion** — the result at which you stop or pivot. Pre-commit it so you can't rationalize later.
5. **Cost & time box** — keep it to days, not a build.

When several assumptions need testing at once, or the test is "check N items against a rubric," the brain may dispatch a **fan-out** / **loop-until-done** workflow rather than running them serially.

## Output & handoff

- File each experiment (and later its result) in `analytics/experiments/` — dated, append-only.
- Hand back to the brain: a passed leap of faith advances toward **prd-writer** + the **adversarial gate**; a failed one **loops back** to `brainstorm-ideas` (kill the solution, keep the opportunity).

## Consult the wiki
For experiment patterns (fake door, Wizard-of-Oz, concierge, pretotyping) reference `wiki-lookup`.

## Anti-patterns
- ❌ A "test" with no pre-set threshold or kill criterion (un-falsifiable theater). ❌ Opinion surveys standing in for skin-in-the-game. ❌ A test that costs as much as just building it.

## Related
`product-discovery` · `prioritize-assumptions` · `brainstorm-ideas` · `prd-writer` · `wiki-lookup`
