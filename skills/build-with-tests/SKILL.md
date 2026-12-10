---
name: build-with-tests
description: The conventions every factory builder follows — how this repo builds, tests, and verifies. Auto-invoke when backend-builder or frontend-builder implements a brief, or whenever writing prototype code. Encodes Zod-first, tests-in-the-same-step, TanStack/shadcn, MSW real-shape, persona-visibility, and the run-before-done gate.
---

# build-with-tests

The shared build discipline for the factory's builders. Match existing patterns; write tests alongside code; never declare done without running the gate.

## Target package (which package you build in)

The buildable packages, each with its `uiDirs`/`dataDirs`, `backendStyle`, and whether the **design-system gate** applies, are defined in **`.claude/project-profile.yaml`** — that file is authoritative; read it first. The packages below are this project's *current* set (not an assumption baked into the harness); another project supplies a different profile and you adapt to it.

Every issue has a **TARGET PACKAGE** named in the spec's "Files that will change" — for this project, one of two buildable React/TS/Vite/Tailwind v4/shadcn/Radix/Vitest/TypeScript-strict packages:

- **prototype** (the app) — has the MSW data layer (`src/lib` Zod + `src/mocks`) + TanStack Router/Query/Form/Table; UI in `src/components|features|pages`.
- **design-system** (the component library) — **UI-only, no MSW**: utilities in `src/lib`, UI in `src/patterns|ui|pages`, Playwright e2e under `design-system/e2e`. A UI-only design-system story has **no backend work** — backend-builder reports "no backend work for this target" and hands off.

Everything below applies to whichever package the spec named; the paths flex to that package.

## Order of construction (TDD, non-negotiable)

1. **Zod schema** for any new entity → derive the TypeScript type (`z.infer`). Never hand-write the type.
2. **Mock/handler/service** (backend) or **component/hook** (frontend) that uses the type.
3. **Test in the same step** — unit test for logic, component test for UI. Not "later."
4. **Run the gate** (below). Fix until green before moving to the next numbered step.

## Conventions

- **TypeScript strict, no `any`.** Reaching for `any` means a Zod schema is missing.
- **No magic strings** — routes, query keys, persona IDs from central constants/enums.
- **TanStack is the baseline** — Router (routing), Query (fetches), Form (forms), Table (tables). Don't reach for alternatives without a reason in the brief.
- **shadcn is the component baseline** — pull primitives via the shadcn MCP into the target package's primitives dir (`prototype/src/components/ui/` or `design-system/src/ui/`), then style against `design/design-system.html` tokens.
- **MSW handlers mirror real API shapes** — design as if a real backend will replace them. *(prototype only — design-system is UI-only and has no MSW.)*
- **Persona-visibility is first-class** — data carries visibility arrays; UI renders only what the current persona may see. Every async surface has loading / empty / error states.
- **Consult the wiki for accumulated gotchas before building** — `powershell -File "C:\AI Projects\wiki\tools\wiki-search\wiki-search.ps1" "<stack/topic>"` → `Read` the top `compiled/` hit (and any `## Concrete techniques` section it has). The wiki is the cross-project record of landmines already hit; check it before re-discovering one. Reference it — never inline its text into code or a skill (it goes stale).
- **Context hygiene (stay in the smart zone).** A model holds only ~300–400 standing instructions before compliance drops, and dulls past ~120k tokens — so don't load what you won't use: backend work doesn't need the browser MCPs; prefer skills (on-demand) over always-on context; reference docs, don't inline them; run `/context` if a session feels sluggish, `/clear` (not `/compact`) when starting a fresh issue.
- **Semantic commits, one logical change each.** `type(scope): summary` (`feat`/`fix`/`test`/`refactor`/`chore`); take the scope from the spec's task/area. Commit **per numbered construction step**, each landing with its own green gate (e.g. `feat(activity): persona-filtered feed`, then `test(activity): empty-state acceptance`) — not one giant end-of-issue commit. Each commit states its own *expected* observable outcome; if you can't name what the step makes true, the step isn't done.

## Styling rules (design-system integrity — enforced)

- **No inline styles.** Never `style={{ padding: 16, color: '#...' }}`. All visual styling comes from the design system: Tailwind utilities (which map to tokens) or token-driven classes / `var(--ds-*)` via classes. **Only permitted inline style:** binding a *dynamic runtime value* to a CSS custom property (e.g. `style={{ '--progress': pct }}`) — never a literal design value. Enforce with an eslint guard (e.g. `react/forbid-dom-props` for `style`, with a documented escape hatch for the CSS-var case).
- **No hand-rolled components.** Build on shadcn/Radix primitives + the token theme. **Composing** existing primitives into higher-level/domain patterns is expected (that is NOT hand-rolling). Inventing a new primitive in the app IS.
- **Extend the design system FIRST — never force-fit.** If the work needs a component, variant, or pattern the `design-system` package does NOT yet have, **STOP and add it to `design-system` first** (its own change/story), then consume it from the app. The design system — not the app — is where new visual patterns are designed. Improvising an off-system component in a DS-consuming package is a **Critical** for the validator. "No design component yet" is a signal to grow the design system, not to bypass it. When a builder leaves an `it.fails()` *forward-sensor* for a DS gap (a token/primitive not yet shipped — e.g. display-scale fonts, a `Dialog`), it must **also enqueue a tracked DS-extension card** via `factory-enqueue.ps1 -Label from-retro` (see `frontend-builder`) — the gap belongs on the board, not only in a test comment (sensor → actuator).
- **Dogfood the system.** Any gallery/showcase/docs surface must itself be built from the system's own primitives + utilities — if it needs inline styles to look right, the system has a gap to fix, not to paper over.
- **Design-system conformance is a HARD, TESTED gate** (for any DS-consuming package, e.g. `prototype`). A UI component must render with the design system's *actual* values — write a computed-style test that asserts the component's box-model against the design system's known token values (the `design-system` package's own box-model e2e asserts exact px, e.g. a card's row-gap = `--ds-space-4` = 16px; assert the same). **Assert the real DS value — NEVER a heuristic like `padding ≠ 0`.** `0` passes only where the DS specifies `0`; `16px` is required where the DS specifies it; a stray `1px` fails. This is what catches "tests pass but the component renders unstyled" (e.g. a misconfigured Tailwind scale → 0 padding everywhere): the conformance test fails because computed ≠ DS. **But box-model conformance is a SECONDARY check, never the *only* one** — a test that asserts *only* the box-model is the saturable proxy the post-mortem caught (Goodhart): it hit 100% while the product drifted. See **Gates encode intent** below — every story's tests lead with a *behavioral* + *visual* assertion and keep conformance alongside.

## Gates encode intent (behavioral + visual first; box-model is secondary) — Move 5

The post-mortem's root cause was an **altitude bug in the tests themselves**: per-story tests encoded a
**saturable proxy** (box-model conformance) instead of the story's real intent, so the proxy read 100%
(Goodhart) while the *product* drifted. The fix is a test contract, applied **by default** when the
build thread (or `test-verifier`) writes a story's acceptance tests:

- **Lead with a BEHAVIORAL outcome.** At least one test must drive or assert a **user-meaningful
  behavior** — an interaction (`userEvent.click` a real `getByRole('button'|'tab'|…)`), a navigation, a
  content/state assertion (`toBeVisible`, `toHaveTextContent`), or a named **journey** (`journey:<id>`).
  "The component renders" is not a behavioral outcome; "the user opens the panel and sees the price" is.
- **Assert VISUAL coherence.** Generalize what P1c proved (the outcome loop must be **theme-aware +
  full-page**): the behavioral test should exercise the visual axis the box-model can't see — render in
  **both themes** (`['dark','light']`), in a full-page/themed container (`data-ds-root`), or a
  screenshot for an e2e — so a theme-blind break (the P1a miss) can't slip through a green proxy.
- **Keep box-model conformance ALONGSIDE, as a SECONDARY check.** Conformance is still a hard gate
  (above) — it just may never be a story's *only* assertion. A behavioral test that also asserts the DS
  box-model is the ideal shape; a conformance-only test is incomplete.

**This is sensed, not just asked (sensor → actuator).** The project ships
`eval-suite/intent-gate.mjs`: it scans a story's changed test files and **flags any that assert only
box-model/computed-style conformance with no behavioral assertion** (`--changed` derives them from
`git diff origin/main...HEAD`; `--json` for machine use). A flag routes back to the build thread to add
the missing behavioral/visual assertion — it is the falsifiable floor behind this contract. The
**`outcome-evaluator`** applies the same lens at the epic grain (a criterion claiming `met` purely on a
saturable proxy is a divergence, not a pass).

## Lane discipline (the order that makes the build safe)

> **Lean topology (default, Wave 3): one shared-context build thread does both lanes in one context.** The lane **order** (data/logic layer first, UI second) and the **file-scope** discipline below still hold — they are now *phases of one thread*, not separate fresh-context agents, so no API contract is shed across a hand-off. Under `factoryTopology: chain` the same two lanes are the two builder agents (`backend-builder` then `frontend-builder`).

- **Data/logic layer first** — the target package's data layer: prototype `src/lib/**` (schemas, services, projections) + `src/mocks/**` (MSW), or design-system `src/lib/**` (utilities only). For a UI-only design-system story there is no data-layer work — go straight to UI.
- **UI layer second** — the target package's UI: prototype `src/components|features|pages/**` (consuming the data layer's API contract exactly), or design-system `src/patterns|ui|pages/**`. Build it after the layer it consumes exists.
- Stay inside the spec's "Files that will change," in the named target package. Out-of-package edits are a Critical for the evaluator.

## The gate (run before reporting done)

From the target package dir (`prototype/` or `design-system/`):

```bash
npm run typecheck   # or: npx tsc --noEmit
npm run lint
npm test            # vitest
```

Report real pass/fail with output. Never claim green without the run. For UI behavior, add a Playwright golden-path check (see `verify-ui`) — in design-system that's a Playwright e2e under `design-system/e2e`.

**Gate hygiene:** only **deterministic** tests (unit + integration with local/mocked deps) belong in this default gate; **guarded-live** (real external services, behind explicit flags) and **manual** checks stay out of it. `test-verifier` maintains the system-wide `prototype/documentation/tests.md` register tracking which load-bearing rules are actually covered (existing/proposed/none); wiring/enforcement (auth guards, `visibleTo` filters) needs an integration test against the real path, not just a pure-helper unit test.

## Acceptance-test authoring discipline (the two e2e patterns that loop)

When you (or `test-verifier`) write acceptance / e2e tests, two recurring patterns cost real CI loops in this repo. Apply them by default — they are not optional polish:

- **Scope role/heading queries to a container — never document-wide.** Use `within(screen.getByRole('tabpanel')).getByRole('heading')` (or scope to the dialog/region/listitem that owns the element), not a bare `getByRole('heading')` against the whole document. Page-level chrome (the app header, a section title) makes a Testing-Library *strict-mode* query match `>1` element and fail — the test author's element was fine; the query was just too wide. *(Learned from REA-68: a DS-conformed `<h3>` plus the page heading made a document-wide `getByRole('heading')` resolve two nodes and loop the issue at CI.)*
- **Settle the DOM before interacting (Playwright).** Before clicking a tab, accordion, or panel-toggle, call `await locator.scrollIntoViewIfNeeded()` (or click with `{ force: true }` when the obscuring element is intentional) and `await page.waitForLoadState()`. A partially-obscured or not-yet-settled element throws *"element click intercepted"* / *"element is not stable"* — a flake that reads like a product bug but is a timing/visibility bug in the test. *(Learned from REA-53.)*

## Proof over trust — the evidence gate (agents lie)

Asked to run tests, an agent can claim a pass it didn't earn (the classic `touch tested` lie). So **"done" requires non-fakeable evidence, not a report:**

- **Hash the real test output.** Capture the actual `npm test` output and write its SHA-256 into an evidence record (`.claude/logs/factory-evidence/<issue>.json` → `{cmd, sha256, passed, ts}`). A claimed pass whose hash doesn't match a re-run is rejected — "it stopped lying because I made it prove it."
- **UI stories attach a Playwright before/after artifact** (screenshot/short video via `verify-ui`) showing the behavior works in a real browser — not just that the unit test renders the component.
- **The closer step:** before an issue is marked done, assemble the evidence bundle (test-output hash + any UI artifact + the design-system conformance result). The validator does not vouch for code until the non-code evidence exists. Replace trust with evidence.

## Related

- `verify-ui` — browser verification for persona-facing behavior (test-verifier + frontend-builder).
- `mock-data-real-estate` — realistic fixtures when seeding MSW handlers.
- `domain-real-estate` — correct terms/ranges in schemas.
- Builders suggest additions to root `CLAUDE.md` whenever a missing rule would have prevented a mistake — that feeds the self-improvement engine.
