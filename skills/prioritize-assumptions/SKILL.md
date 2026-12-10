---
name: prioritize-assumptions
description: Rank surfaced assumptions by what's worth testing first — the leaps of faith that are both high-impact and high-uncertainty. Use after assumptions are identified, or when the discovery brain reaches prioritization, to pick the few to test before building. Produces a ranked shortlist + what to test next, not a roadmap.
---

# prioritize-assumptions

Not every assumption deserves a test. Find the **leaps of faith** — the ones where being wrong sinks the idea AND we don't yet know the answer — and test those first. Usually invoked by the `product-discovery` brain.

## Method

1. **Score each assumption on two axes (0–1):**
   - **Impact** — if this is false, how much does the idea collapse? (load-bearing vs. cosmetic)
   - **Uncertainty** — how little evidence do we have either way? (a thing we already know isn't a risk)
2. **Plot Impact × Uncertainty.** The **high-impact + high-uncertainty quadrant = leaps of faith** → test these first. High-impact + low-uncertainty = decisions, not tests. Low-impact = ignore for now.
3. **Tie-break by cost-to-test** — among equally risky assumptions, test the cheapest-to-falsify first (fast learning per dollar).
4. **Return the top 2–3** with a one-line "fails if…" for each (the falsifiable condition), ready for experiment design.

## Output & handoff

- Record the ranked shortlist with the idea in `product/strategy/`.
- Hand back to the brain → next phase is **design-experiments** for the top assumptions.

## Consult the wiki
For the prioritization frameworks themselves (RICE/ICE/Opportunity-Score, the Assumption Prioritization Canvas), reference `wiki-lookup` — don't re-derive the formulas inline.

## Anti-patterns
- ❌ Prioritizing by gut "importance" without the uncertainty axis (you'll test things you already know). ❌ A long ranked list — the output is the 2–3 to test now. ❌ Confusing a leap of faith with a decision already supported by evidence.

## Related
`product-discovery` · `identify-assumptions` · `design-experiments` · `wiki-lookup`
