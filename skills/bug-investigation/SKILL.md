---
name: bug-investigation
description: Structured investigation of a reproducible bug. Captures symptom → repro → hypotheses → root cause → fix → regression test. Use when a bug is reported and the cause isn't obvious within 5 minutes.
---

# bug-investigation

## Philosophy & when to use

A bug investigation is a research artifact, not just a fix. Done well, it pays forward — the next time someone hits a bug in the same area, they can read this and skip an hour of context-loading. The team-os pattern treats these as first-class repo content because bugs cluster (same component → same root causes).

**Invoke when:**
- A reproducible bug is reported and the cause needs investigation.
- A flaky test is being chased.
- A production incident needs a postmortem with root cause + prevention.

**Skip when:**
- The fix is a one-line obvious typo.
- The "bug" is actually a feature request.

## Structural rules

Investigation files MUST follow this structure:

1. **Header** — `# Bug: {one-line description}`
2. **Metadata** — reported by, reported at, severity (P0/P1/P2), area, status (Open/Investigating/Fixed/Won't-fix)
3. **Symptom** — what the user observes (their words AND your translation)
4. **Reproduction** — exact steps; environment; data setup
5. **Scope** — who's affected (which personas? which deals? % of traffic?); when did it start?
6. **Hypotheses** — 3+ plausible causes ordered by likelihood, with the disconfirming evidence for the discarded ones
7. **Root cause** — the actual cause, with code/data evidence
8. **Fix** — the change, with rationale (why this fix vs. alternatives)
9. **Regression test** — code or steps that would catch this if it recurs
10. **Related** — link to similar past bugs in the same area

## Hypothesis discipline

The most common failure mode is jumping to the first plausible cause. To prevent this:
- List **at least 3 hypotheses** before investigating.
- For each, explicitly note what evidence would CONFIRM and what would DISCONFIRM it.
- Investigate the cheapest disconfirming test first.
- **Diagnose-don't-trust + repro-first.** Reproduce the bug *yourself* before accepting the reporter's (or a prior agent's) claimed root cause — credulous fixes chase the wrong thing. Write the **failing assertion RED on `main` first**, then fix until green; that red→green IS the proof the fix works (and becomes the regression test). In the factory's bug-lane this is what `test-verifier` runs.

## Naming & storage

- Folder: `engineering/bug-investigations/{product-area}/bug-{MM-DD-YYYY}-{slug}/`
- Files inside the folder:
  - `investigation-plan.md` — the doc itself
  - any screenshots, logs, repro data

## Worked example outline

```markdown
# Bug: Document vault loses sort order after stage filter

| Field | Value |
|---|---|
| Reported by | Sarah (Meridian) |
| Reported at | 2026-08-12 |
| Severity | P1 |
| Area | deal-room/document-vault |
| Status | Investigating |

## Symptom

When the broker filters the vault by stage (e.g., "closing"), the document order changes from "newest first" to "alphabetical." Sarah expected to see her latest closing doc at the top; saw an old one instead and panicked.

## Reproduction

1. Open a deal with 5+ documents across multiple stages
2. Default sort = "newest first"
3. Click stage filter → "closing"
4. Observe: documents reorder alphabetically
5. Expected: documents stay in newest-first order

Repro is 100% in `prototype/`; tested in Chrome and Firefox.

## Scope

- All brokers (primary persona) hit this when they filter — likely most pipeline-page visits.
- Investor view shows same bug but they filter less often (estimated 15% of investor sessions).
- Started: present since the stage filter was added (commit 3f4a2b, 2026-08-09).

## Hypotheses

| # | Hypothesis | Confirming evidence | Disconfirming evidence | Verdict |
|---|---|---|---|---|
| 1 | TanStack Query re-fetch with different sort param | Network tab shows new request on filter | Re-fetch returns same order; sort happens client-side | ❌ |
| 2 | Filter reducer resets sort state | Sort state in DevTools changes from "newest" to "alpha" on filter | — | ✅ |
| 3 | Memo dependency missing in DocumentList | DevTools shows re-render | Re-render correct but sort state already wrong | ❌ |

## Root cause

`DocumentList`'s filter handler calls `setFilters({stage})` which uses an immer producer that **overwrites the entire state object instead of merging**. The sort field gets dropped, falling back to the schema default of "alpha".

File: `prototype/src/components/deal/DocumentList.tsx:42`

## Fix

Change `setFilters(draft => ({stage}))` to `setFilters(draft => { draft.stage = stage })`. Preserves other state.

Rationale: keep the immer producer pattern (used elsewhere) rather than switching to spread-based setter. Smaller diff, consistent with codebase.

## Regression test

```ts
// prototype/src/components/deal/DocumentList.test.tsx
it("preserves sort order when filtering by stage", async () => {
  render(<DocumentList docs={mockDocs} />);
  expect(screen.getAllByTestId("doc-row")[0]).toHaveTextContent("2026-08-12-loi");
  await user.click(screen.getByLabelText("Filter: closing"));
  expect(screen.getAllByTestId("doc-row")[0]).toHaveTextContent("2026-08-12-closing-doc");
});
```

## Related

- Similar pattern bug: `engineering/bug-investigations/pipeline/bug-07-22-2026-filter-loses-search-query/` (also immer overwrite).
- This may indicate a broader codebase pattern to audit — see follow-up: convert immer overwrites to merges across all filter reducers.
```

## Quality checklist

Before closing:

- [ ] Reproduction steps work for someone with NO prior context.
- [ ] Scope answers "who" and "when did it start."
- [ ] At least 3 hypotheses listed, with disconfirming evidence for the rejected ones.
- [ ] Root cause cites specific file + line number.
- [ ] Fix has rationale, not just the patch.
- [ ] Regression test code is included AND links to the file it should live in.
- [ ] Related section searches for similar past bugs.

## Anti-patterns

- ❌ "Root cause: bug in DocumentList" — that's the symptom, not the cause.
- ❌ Fixing the symptom without identifying root cause — invites regression.
- ❌ No regression test — the next refactor will reintroduce it.

## Related

- Agent: `frontend-engineer` investigates; `reviewer` audits the analysis quality.
- Composes with: `verify-ui` (for reproduction confirmation).
- Reference: team-os example bug investigations in `C:\AI Projects\team-os-example-repo\product-development\engineering\bug-investigations\`.
