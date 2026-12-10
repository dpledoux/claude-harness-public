---
name: adversarial-gate
description: Stress-test a plan/PRD before it becomes work — red-team its load-bearing claims and run a pre-mortem on its launch. Use before approving a PRD or committing to a bet, or when the discovery brain reaches the convergence gate, or when the user says "poke holes in this", "what could go wrong", "red-team this", "pre-mortem". Sharpens the decision; does not rubber-stamp.
---

# adversarial-gate

The gate a PRD passes through before it becomes a backlog. Two complementary lenses — **red-team** (attack the claims the plan rests on, while there's still time to test them) and **pre-mortem** (imagine it already failed, work backward). Usually invoked by the `product-discovery` brain at convergence; composed by `prd-writer`.

For rigor, the brain should **dispatch this as a dynamic workflow**: one verifier agent per load-bearing claim (attack it independently) + a **skeptic** agent that refutes weak/false-positive findings, then synthesize. Comparative, isolated contexts beat one model grading its own plan. Token-budget it.

## Red-team — attack the load-bearing claims

1. **Find the load-bearing claims** — the assertions that, if false, collapse the plan. (Not a generic risk list.)
2. **Steelman each** — state its strongest version, then attack *that* (no strawmen, no fabricated weaknesses).
3. For each, return: **Fails if** (falsifiable condition) · **Evidence to get this week** · **Kill criterion** (threshold to change course) · **Cheapest test**.
4. **Rank** by impact × likelihood × cost-to-test. If a claim is genuinely sound, say so plainly — manufacturing doubt is as bad as rubber-stamping.

## Pre-mortem — assume it failed

Imagine launch + 14 days; it flopped. What went wrong? Sort every failure into:

- **Tigers** — real risks you personally see (evidence/logic). Then classify each: **launch-blocking** (fix before ship) · **fast-follow** (≤30 days) · **track** (monitor).
- **Paper Tigers** — concerns others raise that you don't buy; document why, to align stakeholders.
- **Elephants** — unspoken things nobody's validating; recommend an investigation. Default to "Tiger" when unsure.

For every **launch-blocking Tiger**: risk · mitigation · owner · decision date.

## Output & handoff

- Append the result to the PRD ("Assumptions & Risks — steelman-attacked") in `product/PRDs/`; route any new leap of faith back to `design-experiments`, any launch-blocker into the backlog.
- Hand back to the brain → if it survives the gate, proceed to **write-stories**.

## Consult the wiki
For the methods (red-team vs pre-mortem distinction, the Tiger/Paper-Tiger/Elephant taxonomy) reference `wiki-lookup`.

## Anti-patterns
- ❌ A generic risk inventory instead of attacking the *load-bearing* claims. ❌ Strawmanning so the plan "passes." ❌ Findings with no kill criterion or cheapest test. ❌ One context grading its own plan when the stakes justify the workflow.

## Related
`product-discovery` · `prd-writer` (composes this) · `design-experiments` · `write-stories` · `wiki-lookup`
