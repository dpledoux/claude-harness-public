---
name: persona-empathy
description: Switch lens — re-evaluate a feature, design, or decision from the perspective of each persona defined in the project's profile (.claude/project-profile.yaml). Catches "we designed for the loudest persona" failure mode common in multi-persona products.
---

# persona-empathy

## Philosophy & when to use

In a multi-persona product, every decision is implicitly made FOR one persona. The dangerous case is when nobody notices that's happening. This skill is a forcing function: walk through each persona's lens and ask "does this still make sense for them?"

The classic failure: a feature feels right because the brokers we talked to loved it; we ship it, and the investors find it confusing because their workflow is different.

**Invoke when:**
- Reviewing a PRD before approval.
- Reviewing a mockup before implementation.
- Reviewing a feature after building — does it hold up across personas?
- The user says "look at this from another angle" or "what would a broker think?"

**Skip when:**
- The change genuinely affects only one persona (rare).
- It's a backend/infra change with no user-visible impact.

## The lenses (one per persona)

Read the **personas** from `.claude/project-profile.yaml` and apply one lens per persona — that list is authoritative (this project currently has five; another project has its own set). The worked example below uses this project's personas as an illustration.

For each persona, the lens has 4 dimensions:

1. **Goal** — what they're trying to accomplish with this feature
2. **Friction** — what would frustrate them about this design
3. **First glance** — what they notice first (and is it the right thing?)
4. **Mental model** — what THEY would call this thing (often different from what we call it)

## Worked example — applying the lens to a Document Vault PRD

### Investor lens
- **Goal:** Verify the deal's docs are in order for DD. Looking for completeness.
- **Friction:** If the vault sorts by upload time, they can't tell at a glance which DD items are done. They want stage-based grouping FIRST, time secondary.
- **First glance:** "Is this deal ready to fund?" — i.e., a completion signal.
- **Mental model:** Calls them "diligence files" not "documents."

### Broker lens
- **Goal:** Get the right doc to the right person without leaving the deal. Speed.
- **Friction:** Any extra click between "I have a doc" and "it's shared." Tagging is OK; categorizing is not.
- **First glance:** Activity — what just changed; who's looking at what.
- **Mental model:** Calls them "docs" or "files." Hates the word "vault" (sounds locked-up).

### Lender lens
- **Goal:** Verify covenants and conditions are documented. Read-only.
- **Friction:** Having to ask the broker for a doc. Wants everything visible without action.
- **First glance:** Loan-relevant docs (term sheet, appraisal, insurance) — even though they're not at the top of the stage list.
- **Mental model:** Thinks in "package" terms — the "lender package."

### Attorney lens
- **Goal:** Confirm closing-stage docs are all signed final versions.
- **Friction:** Version confusion. Needs to see "this is the signed version" prominently.
- **First glance:** Closing checklist — what's outstanding.
- **Mental model:** Calls docs by their legal name (PSA, LOI, escrow agreement) not generic "file."

### Title lens
- **Goal:** Records — has title commitment been delivered? Survey? Tax certs?
- **Friction:** Doesn't care about anything pre-closing. Their world starts late.
- **First glance:** Title-specific docs only — doesn't want to see the PSA.
- **Mental model:** Closing checklist items as binary done/not-done.

### Conclusion from the lens exercise

The vault as initially scoped (chronological, single global view) would have shipped well for brokers and badly for everyone else. Lens exercise produced these requirements that weren't in the original PRD:

- Default sort = stage-grouped, not time-grouped (investor + attorney + title)
- Filter by "loan package" subset (lender mental model)
- "Signed version" visual indicator (attorney critical)
- Title gets a separate "title package" view (their world is different)

## Process

For any review:

1. Read the artifact (PRD/mockup/code).
2. For each of the 5 personas, write the 4-line lens block (Goal / Friction / First glance / Mental model).
3. Compare each lens against what the artifact provides.
4. Surface gaps: where does the artifact assume one persona's mental model?
5. Recommend: feature changes, copy changes, default changes, or new artifacts (e.g., a separate view per persona).

## Quality checklist

- [ ] All 5 personas explicitly addressed (mark N/A if truly out of scope — don't skip).
- [ ] Each lens has all 4 dimensions filled.
- [ ] At least one "mental model" mismatch surfaced (different word, different categorization) — if none, you're not looking hard enough.
- [ ] Recommendations are specific (not "consider broker needs").

## Anti-patterns

- ❌ Doing the lens for one persona because "the others probably feel the same."
- ❌ Stating only generic friction ("any persona would hate a slow page").
- ❌ Producing the lens but not feeding the findings back into the artifact.

## Related

- Agent: `reviewer` (most often), `product-manager` (during PRD writing).
- Composes with: `prd-writer` (cross-persona implications section uses this), `customer-call-summary` (lens informs which themes matter).
- Reference: `docs/domain/personas.md` for canonical persona definitions.
