---
name: interview-script
description: Prepare a customer-interview script that gets honest signal — Mom Test discipline (ask about their life and past behavior, never pitch the idea, no leading questions). Use when the user is about to talk to customers/users, wants interview questions, or the discovery brain needs evidence intake. Synthesis of the resulting transcript is handled by customer-call-summary, not here.
---

# interview-script

Prep a script that surfaces real behavior, not politeness. Built on **The Mom Test**: ask about their life and past actions, never about your idea; behavioral evidence ("what did you do") beats stated intent ("would you use this"). Usually invoked by the `product-discovery` brain.

## Workflow

1. **Pin the research goal** — what decision will this inform? who are you talking to? how long? Ask these first.
2. **Generate the script** in sections, each question annotated with *why you're asking*:
   - **Warm-up** (3–5 min) — rapport, role/context.
   - **Core exploration** (15–40 min) — JTBD probing, current workflow, last time they hit the problem, workarounds, what it cost them. Past behavior, concrete instances.
   - **Specific topics** (5–10 min, optional) — targeted hypotheses to test.
   - **Wrap-up** — open close, referral ask, next steps.
   - **Note-taking template** + **red flags** (compliments, hypotheticals, "I would always…").
3. **De-bias** — flag any leading questions; cut pitching; convert "would you" → "when did you last".

## Output & handoff
- Save the script to `product/customers/` (per-account or per-persona). After the interview, hand the transcript to **customer-call-summary** for synthesis (JTBD, pains, validated/invalidated assumptions); cross-interview patterns → **persona-empathy** / personas.

## Consult the wiki
Reference `wiki-lookup` for The Mom Test and JTBD interviewing.

## Anti-patterns
- ❌ Pitching the idea mid-interview. ❌ Leading/hypothetical questions. ❌ Treating "I'd totally use that" as evidence.

## Related
`product-discovery` · `customer-call-summary` (synthesis) · `persona-empathy` · `triage-requests` · `wiki-lookup`
