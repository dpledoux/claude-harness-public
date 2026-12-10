---
name: engineering-plan
description: Translate an approved PRD into a code-ready implementation plan. Numbered steps an engineer (or frontend-engineer agent) can execute sequentially, each with a verification signal. Use after a PRD is approved and before any code is written.
---

# engineering-plan

## Philosophy & when to use

An engineering plan is the contract between "what" (PRD) and "how" (code). Its job is to make implementation boring — no surprises, no judgment calls left to the IDE. If the plan is good, the code follows mechanically.

**Invoke when:**
- A PRD has been approved and the next step is to build.
- A feature is being broken down for parallel execution (multiple agents).
- A refactor crosses 3+ files or introduces new patterns.

**Skip when:**
- The change is one file under 50 lines.
- The work is exploratory ("let's see if X works") — use a notebook session instead.

## Structural rules

Engineering plan files MUST include these sections in this order:

1. **Frontmatter (markdown links)** — cross-refs to PRD, RFC, mockup
2. **Overview** — 1–2 sentences on what's being built and why (recap of PRD problem)
3. **Affected files** — list of paths that will be touched, with `(new)` / `(modified)` annotations
4. **Data model changes** — Zod schemas added/modified, with rationale
5. **Steps** — numbered, code-ready; each step has a "Verification:" line
6. **Tests** — what gets a Vitest test, what gets a Playwright test, with names
7. **Out of scope** — explicit, even if PRD already says it (engineering catches things PM didn't)

## Step granularity

Each step should be:
- **Atomic** — one logical change that compiles/passes alone
- **Verifiable** — has a concrete check ("Verification: `npm test schemas/Deal.test.ts` passes")
- **Reviewable** — would be a sensible diff in a PR

If a step is more than ~50 lines of code mentally, split it.

## Verification rules

Every step's "Verification:" line MUST be one of:
- A command (`npm run test foo`, `playwright test bar`)
- An assertion against running app (`/deals/123 renders DealHeader`)
- A type-check (`tsc --noEmit` passes)
- An MCP-driven check (`verify-ui` skill via Playwright MCP)

Avoid soft verification like "the code looks right." Verification = a thing that's true or false.

## Naming & storage

- File path: `engineering/plans/{product-area}/{feature-name}.md`
- Slug matches the PRD slug exactly.

## Worked example outline

```markdown
---
**Related PRD:** [`product/PRDs/deal-room/document-vault-prd.md`](...)
**Related RFC:** [`engineering/rfcs/deal-room/document-vault-rfc.md`](...)
---

# Document Vault — Implementation Plan

## Overview
Build a per-deal document vault with stage-grouped views and tag-based filtering. Powered by a mocked API via MSW; real upload deferred to v2.

## Affected files
- `prototype/src/schemas/Document.ts` (new)
- `prototype/src/mocks/handlers/documents.ts` (new)
- `prototype/src/routes/deals/$dealId/vault.tsx` (new)
- `prototype/src/components/deal/DocumentList.tsx` (new)
- `prototype/src/components/deal/DocumentRow.tsx` (new)
- `prototype/src/routes/deals/$dealId/index.tsx` (modified — add tab)

## Data model changes
```ts
// prototype/src/schemas/Document.ts
import { z } from "zod";
export const DocumentSchema = z.object({
  id: z.string().uuid(),
  dealId: z.string().uuid(),
  stage: z.enum(["sourcing", "loi", "dd", "closing", "asset-mgmt"]),
  visibility: z.array(z.enum(["investor","broker","lender","attorney","title"])),
  // ...
});
export type Document = z.infer<typeof DocumentSchema>;
```

## Steps

### 1. Create Zod schema for Document
File: `prototype/src/schemas/Document.ts`
... (code)
**Verification:** `tsc --noEmit` passes; importing `Document` type in a scratch file works.

### 2. Add MSW handler for `GET /api/deals/:id/documents`
File: `prototype/src/mocks/handlers/documents.ts`
... (code)
**Verification:** `curl localhost:5173/api/deals/test/documents` (or browser fetch) returns mocked array.

### 3. Build DocumentRow component
File: `prototype/src/components/deal/DocumentRow.tsx`
... (code)
**Verification:** Storybook story `DocumentRow/Default` renders; matches mockup.

### 4. Build DocumentList with stage grouping
... (continues)

## Tests

| File | Test name | Type |
|---|---|---|
| `Document.test.ts` | `DocumentSchema rejects invalid stage` | Vitest |
| `DocumentRow.stories.tsx` | `Default, WithTag, ReadOnly` | Storybook |
| `vault.spec.ts` | `loads documents grouped by stage`, `filters by tag` | Playwright |

## Out of scope
- Real file upload (mocked only).
- Version history.
- Permission editing UI (visibility is preset; editing in v2).
```

## Quality checklist

Before publishing:

- [ ] Every step has a verifiable "Verification:" line — no soft checks.
- [ ] §3 (Affected files) is complete — running through the plan in your head, do you touch any file NOT listed? If yes, add it.
- [ ] §4 (Data model changes) has actual Zod code, not prose.
- [ ] Test names in §6 are concrete enough to grep for in the codebase later.
- [ ] §7 (Out of scope) covers at least one thing the engineer might assume IS in scope.
- [ ] Plan reads top-to-bottom with no dependencies on un-stated tribal knowledge.

## Anti-patterns

- ❌ "Step 5: build the rest of the feature" — split it.
- ❌ Verification: "code review" — that's not verification, that's a meeting.
- ❌ Skipping the data model section because "it's obvious" — schemas are the cross-section everyone references.

## Related

- Agent: `architect` writes; `frontend-engineer` executes.
- Composes with: `prd-writer` (upstream), `verify-ui` (during step verification).
- Reference: team-os example repo at `C:\AI Projects\team-os-example-repo\product-development\engineering\plans\`.
