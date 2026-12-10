---
name: customer-call-summary
description: Process a customer/user research call or interview transcript into a structured summary — themes, JTBD, pains, validated/invalidated assumptions, requests, quotes, action items. Use when the user pastes a transcript, uploads a call export, or says "summarize this call/interview." This is the synthesis half of customer research (pairs with interview-script for prep); the product-discovery brain routes here for evidence intake.
---

# customer-call-summary

## Philosophy & when to use

The output of a call is rarely valuable in raw transcript form — too long, too noisy, too scattered. The summary is the value. Done consistently, summaries become a corpus: you can ask "what have all five attorneys said about closing checklists?" and get a real answer.

**Invoke when:**
- User pastes a transcript or recording link.
- User says "summarize this call," "process this conversation," "extract action items from X."
- User uploads a Granola/Otter/etc export.

## Structural rules

Summary files MUST follow this exact structure:

1. **File header** — `# {Persona / Company} — Call Summary`
2. **Metadata table** — date, duration, attendees, recording link, persona type, deal stage (if applicable)
3. **Company / persona context** — 2–3 sentences on who they are and why this call mattered
4. **Key themes** — numbered sections; each with a bold header (the theme) and 1–2 paragraphs woven with inline quotes
5. **Feature requests** — table: request | priority (P0/P1/P2) | persona | notes
6. **Verbatim quotes** — strongest 3–5 quotes, attributed, with context
7. **Action items** — table: action | owner | due date | status
8. **Follow-up notes** — anything for next call (tone, risk, NPS signal)

## Discovery use — JTBD, behavior-over-stated, assumptions

When this runs inside discovery (the `product-discovery` brain routes here), add three things on top of the base structure:

- **Jobs to Be Done** — the primary JTBD ("When I…, I want to…, so I can…") + related jobs, in the participant's words.
- **Behavioral over stated** — distinguish what they *did* (last time they hit the problem, the workaround, what it cost) from what they *say* they'd do. Behavioral evidence is the signal; flag stated-intent and in-interview compliments as weak (Mom Test).
- **Assumptions validated / invalidated** — a table mapping each discovery assumption this call touched → status → the quote/behavior that's the evidence. This is what feeds `prioritize-assumptions` / `design-experiments`.

Hand back to the brain: cross-interview patterns → `persona-empathy` / personas; recurring requests → `triage-requests`; a killed or confirmed assumption → the discovery loop.

## Quote format

Inline within paragraphs, italicized, with attribution:

> The vault concept resonated immediately — *"if I could see every doc for a deal in one place, I'd save four hours a week"* — Sarah, broker at Meridian. The challenge is that her team uses three different drives across two M&A entities.

For verbatim section, use blockquotes with full speaker attribution + context:

> "I literally can't find the last version of the LOI because Joe sent it back without changing the filename. We're closing tomorrow." — Sarah, broker at Meridian, March 18 call, on the document-version-confusion incident

## Naming & storage

- File path: `product/customers/{persona-or-account}/calls/{YYYY-MM-DD}.md`
- For synthetic personas (during prototype phase): `product/customers/personas/{persona-name}/calls/{YYYY-MM-DD}-{topic-slug}.md`
- Multi-meeting files (reverse chronological): newest first, separated by `---` divider.

## Feature request rules

- Always tag the persona who made the request.
- Priority is set by the PM during review — leave as P? if uncertain.
- Cross-reference: if this request appears in 2+ calls, note "Also requested by [X, Y]" and consider promoting to a PRD.

## Worked example outline

```markdown
# Meridian Brokerage — Call Summary

| Field | Value |
|---|---|
| Date | 2026-03-18 |
| Duration | 47 min |
| Attendees | Sarah Chen (broker), Donovan (PM) |
| Recording | https://granola.app/.../mer-3-18 |
| Persona | Broker (mid-market commercial) |
| Deal stage discussed | DD → Closing |

## Company context

Meridian is a 12-person commercial brokerage focused on $5–25M mid-market deals. Sarah manages 8 active deals at a time and complained about "death by Slack" — context for every deal lives in a different thread.

## Key themes

### 1. Doc chaos at closing
The single biggest pain — *"closing is just hunting for the latest version of everything"* (Sarah). She described last week's near-miss where the wrong LOI version went to the title company. The vault concept resonated immediately: *"if I could see every doc for a deal in one place, I'd save four hours a week."*

### 2. Lender visibility
Sarah doesn't want lenders to call her for updates — *"if they could see the deal status themselves, that's 30% of my Mondays gone."* This is the strongest signal yet for the read-only lender lens.

## Feature requests

| Request | Priority | Persona | Notes |
|---|---|---|---|
| Document vault grouped by stage | P0 | Broker | Strong signal; also asked by Atlas Realty 3/10 |
| Read-only lender view of deal status | P0 | Broker | Lender quotes-of-interest pending |
| Email-to-vault doc ingest | P1 | Broker | "I don't want to upload, just forward" |

## Verbatim quotes

> "If I could see every doc for a deal in one place, I'd save four hours a week. That's the whole game." — Sarah, March 18

> "Closing is just hunting for the latest version of everything." — Sarah, March 18, on the LOI mishap

## Action items

| Action | Owner | Due | Status |
|---|---|---|---|
| Show vault mockup to Sarah | PM | 2026-04-01 | Open |
| Validate "email-to-vault" with 2 more brokers | Researcher | 2026-04-15 | Open |

## Follow-up notes

Sarah is highly engaged and willing to be a design partner — invite to mockup review. Risk: her enthusiasm may bias us toward broker features over investor needs; balance with investor-side calls before scoping.
```

## Quality checklist

Before publishing:

- [ ] Metadata table is complete (no blanks on date, persona, deal stage).
- [ ] Key themes section weaves quotes inline — does NOT just list bullet points.
- [ ] Feature requests are tagged with persona AND priority.
- [ ] At least 3 verbatim quotes in §6.
- [ ] Every action item has an owner AND a due date.
- [ ] §8 (Follow-up notes) addresses tone / engagement / risk — not just logistics.

## Anti-patterns

- ❌ Summarizing in your own words without quotes — quotes are the value.
- ❌ Listing every utterance — distill to the 5–7 themes that matter.
- ❌ Marking everything P0 — that just means "I don't want to prioritize."

## Related

- Agent: `product-manager` (writes), `researcher` (extracts cross-call themes).
- Composes with: `prd-writer` (downstream — themes become PRDs), `persona-empathy` (the lens for each call).
- Reference: team-os example at `C:\AI Projects\team-os-example-repo\product-development\product\customers\accounts\acme-corp\calls\summaries\`.
