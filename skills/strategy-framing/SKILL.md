---
name: strategy-framing
description: Frame WHERE to play and WHY before picking features — product vision, value proposition, positioning, business model, and competitive landscape. Use when the discovery brain reaches upstream framing, or the question is explicitly about direction (positioning, business model, "how do we win") rather than the next feature. On a cold "what should we even build / who is this for", the product-discovery brain leads and dispatches this. Routes to the right framework via the wiki.
---

# strategy-framing

The most upstream discovery phase: when the question is the *direction*, not the next feature. One skill that selects and applies the right strategy framework, leaning on the wiki for each framework's mechanics. Usually invoked by the `product-discovery` brain.

## What it covers (pick what the question needs)

- **Product vision** — the durable "where are we going" the OKRs ladder to.
- **Value proposition** — jobs/pains/gains; what we do better than alternatives (value curve).
- **Positioning** — for [segment] who [need], we are [category] that [differentiator], unlike [alt].
- **Business model** — how value is created/captured (lean canvas; monetization).
- **Competitive landscape** — who else solves this; structural forces (Porter's Five Forces); where the gap is.

## Method
1. **Place the question** — vision vs value-prop vs positioning vs model vs competition. Ask one plain question if unclear.
2. **Pull the framework from the wiki** (`wiki-lookup`: lean canvas, Porter, value curve, JTBD, Ansoff, PESTLE) — reference it, don't inline it.
3. **Apply it to the actual product**, surfacing assumptions (hand the risky ones to `identify-assumptions`).
4. For a competitive/market scan with breadth, **dispatch `deep-research`** (a dynamic workflow) rather than scanning by hand.

## Output & handoff
- Vision/value-prop/positioning/model → `product/strategy/`; competitive scans → `product/competitive-research/`.
- Hand back to the brain → typically `okrs-north-star` (turn direction into measurable outcomes) then the OST.

## Anti-patterns
- ❌ Jumping to features when the question is direction. ❌ Inlining framework theory instead of referencing the wiki. ❌ A competitor list with no structural read (where's the defensible gap?).

## Related
`product-discovery` · `okrs-north-star` · `opportunity-solution-tree` · `identify-assumptions` · `deep-research` · `wiki-lookup`
