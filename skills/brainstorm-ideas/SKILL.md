---
name: brainstorm-ideas
description: Generate and shape candidate solutions for a KNOWN problem or opportunity — multi-perspective, divergent, avoiding the first-idea trap. Use when the user has a problem/opportunity and wants options ("how might we...", "ideas for...", "ways to solve..."), or when the discovery brain reaches the ideation phase. Not for choosing WHAT problem to solve (that is opportunity/assumption work) nor for a decided feature (that is write-stories).
---

# brainstorm-ideas

Divergent ideation for a known problem. The goal is *options*, not a decision — generate broadly, then the discovery loop tests the riskiest assumptions behind the best ones. Usually invoked by the `product-discovery` brain; can run standalone.

## Method

1. **Anchor on the opportunity, not a feature.** Restate the customer problem/job from their perspective ("I struggle to…"). If the user jumped to a solution, surface the problem under it first.
2. **Generate from three lenses** (the Product Trio — best ideas often come from engineers):
   - **PM**: demand, willingness to pay, competitive angle.
   - **Designer**: first-run experience, cognitive load, the moment of value.
   - **Engineer**: a cheaper/faster build path, a different mechanism, leverage of what exists.
3. **At least 3 distinct solutions** per opportunity before any narrowing — explicitly avoid committing to the first idea. Include one "boringly simple" and one "what if we had no constraints."
4. **For each idea**, one line on the mechanism + the single biggest reason it might fail (feeds `identify-assumptions`).
5. **Narrow lightly** — flag the 1–2 most promising to carry forward, with why. Don't over-converge; that's the experiments' job.

For "best of N" idea selection on taste-heavy choices (naming, framing), the brain may dispatch a **tournament** workflow (pairwise judging) instead of ranking by hand.

## Output & handoff

- File the idea set in `product/strategy/` (or attach to an `opportunity-solution-tree`).
- Hand back to the brain with the carried-forward ideas → next phase is usually **identify-assumptions**.

## Consult the wiki
For ideation structure (OST, JTBD, the Product Trio) reference `wiki-lookup`; don't inline the theory.

## Anti-patterns
- ❌ One idea presented as "the answer." ❌ Ideas that are restated requirements. ❌ Narrowing to a single idea before testing assumptions.

## Related
`product-discovery` (orchestrator) · `opportunity-solution-tree` · `identify-assumptions` · `wiki-lookup`
