---
name: triage-requests
description: Turn a pile of feature requests/feedback (support tickets, sales calls, surveys, Slack) into a prioritized, theme-clustered backlog with the need behind each ask. Use when the user pastes/uploads many requests, asks to make sense of feedback, or the discovery brain runs the continuous-feedback loop. For a single idea use brainstorm-ideas; this is for VOLUME.
---

# triage-requests

Convert raw demand into ranked themes tied to strategy, surfacing the *need behind the request*. Usually invoked by the `product-discovery` brain (it's also the feedback loop's entry from setup-metrics). For a large pile, the brain should **dispatch a classify-and-dedupe workflow** (clean context per cluster) rather than reading serially.

## Workflow

1. **Accept** any format (pasted list, CSV, transcript snippets); preserve columns if structured. Parse the core ask, who/when/why, and frequency signals.
2. **Gather context** (conversationally): product stage, current OKRs/strategy, constraints, which segments carry more weight (enterprise, churning, power users).
3. **Cluster into themes** + count per theme; rate **strategic alignment** (High/Med/Low/None); note which segments drive each; capture sentiment (frustration / churn threat).
4. **Find the need behind the ask** — "add dark mode" may mean "reduce eye strain in long sessions." Flag conflicting requests ("simplify UI" vs "more config").
5. **Prioritize** each theme on Impact · alignment · effort (S/M/L) · risk-of-not-doing · revenue signal → ranked list: **Act now / Plan next / Collect more signal / Decline**.

## Output & handoff
- Themes + insights → `product/strategy/` (they feed the OST / roadmap). Individual requests → **Linear** (the tracker is the source of truth; don't file durable request docs).
- Hand back to the brain → top themes route to `brainstorm-ideas` / `design-experiments` / `write-stories` per readiness.

## Consult the wiki
Reference `wiki-lookup` for prioritization frameworks (RICE/ICE/Opportunity-Score) rather than re-deriving them.

## Anti-patterns
- ❌ Building the literal request without finding the underlying need. ❌ Everything "Act now." ❌ Filing requests as markdown instead of into the tracker.

## Related
`product-discovery` · `brainstorm-ideas` · `outcome-roadmap` · `setup-metrics` · `wiki-lookup`
