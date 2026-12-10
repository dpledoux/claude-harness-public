---
name: opportunity-solution-tree
description: Structure discovery as outcome -> opportunities -> solutions -> experiments (Teresa Torres). Use when organizing what you're learning into a tree, prioritizing customer opportunities (problems) over features, or when the discovery brain needs to map the opportunity space for a single outcome. Keeps the team out of the first-solution trap.
---

# opportunity-solution-tree (OST)

The backbone of continuous discovery: connect ONE desired outcome to the customer opportunities under it, the candidate solutions for each, and the experiments that validate them. Usually invoked by the `product-discovery` brain. Prioritize **opportunities (problems), never features**.

## Structure (4 levels)

1. **Desired outcome** (top) — one measurable business/product metric (from OKRs/strategy), e.g. "increase 7-day retention to 40%." One outcome per tree.
2. **Opportunities** — customer needs/pains from research, framed in their words ("I struggle to…"). Prioritize with **Opportunity Score = Importance × (1 − Satisfaction)** (normalize 0–1); upper-left of the Importance×Satisfaction chart is the sweet spot. Focus the top 2–3.
3. **Solutions** — generate **3+ per opportunity** (Product Trio: PM + Design + Eng) before choosing; avoid the first-idea trap. (Dispatch `brainstorm-ideas` for breadth.)
4. **Experiments** — fast tests of whether a solution addresses the opportunity (hand to `design-experiments`; prefer skin-in-the-game).

## Principles
- One outcome at a time. Opportunities, not features. Compare ≥3 solutions before committing. Discovery is non-linear — loop back, kill solutions that don't validate. Update the tree continuously as evidence arrives.

## Output & handoff
- File the tree in `product/strategy/`. Hand back to the brain → `identify-assumptions`/`design-experiments` on the chosen branch, or `prd-writer` once an opportunity+solution is validated.

## Consult the wiki
Reference `wiki-lookup` for OST, Opportunity Score, and the Product Trio rather than inlining the theory.

## Related
`product-discovery` · `brainstorm-ideas` · `design-experiments` · `okrs-north-star` · `wiki-lookup`
