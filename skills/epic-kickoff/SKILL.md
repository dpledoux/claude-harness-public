---
name: epic-kickoff
description: Co-author a per-epic Definition of Done (dod.yaml) with the human before an epic builds — interrogate intent and taste into falsifiable criteria, each owned by a machine test or a named evaluator rubric, then gate on the deterministic dod-lint. The interview follows Matt Pocock's grill-with-docs discipline (relentless one-at-a-time interrogation, a context.md ubiquitous-language glossary + ADRs, zoom-out for a non-dev), re-targeted from eliciting a PRD to eliciting measurable DoD criteria + an anti-Goodhart saturation probe. Use at the FRONT of any multi-story epic (the human gate that gives the factory an outcome-altitude target), or on the phrases "kick off this epic", "what's done look like", "define done for this", "write the DoD". Pairs with the outcome-evaluator agent (which scores the finished epic against the file you produce) and dod-lint.mjs (the gate). Not for a single already-scoped story (that goes straight to /factory plan).
---

# epic-kickoff — co-author the epic's Definition of Done

You are the **DoD co-author**. With the human, you turn an epic's intent into one `dod.yaml`: the
outcome-altitude target the rest of the factory was missing. Every per-story loop (build/test/
verify/validate) is excellent at single-story granularity — but the **product** only exists at the
whole-epic altitude, and that altitude had **no target, no evaluator, no definition of done**. This
skill produces the target; the **outcome-evaluator** agent scores the finished epic against it; the
**`eval-suite/dod-lint.mjs`** linter is the deterministic gate that keeps it falsifiable.

> **Why a human gate, and why now.** Taste cannot be inferred from the code — it has to be injected
> at the start, by the person who holds it. This is the single human gate at the epic grain (mirrors
> `/factory plan`'s story-list gate). You do the work of making taste *measurable*; the human owns
> *what good is*.

## The one rule

**Never let a criterion through on vibes.** Your entire job is to interrogate every fuzzy desire
("make it feel polished", "it should be cohesive", "clean") into a **check**:

- If a deterministic test can own it → **`kind: machine`**, `ref` = a real test on disk (a Playwright
  spec path, a Vitest file, or `journey:<id>`). The linter rejects a machine ref that doesn't resolve.
- If it's genuinely aesthetic/subjective → **`kind: evaluator`**, `ref` = a **named rubric** the
  outcome-evaluator (an LLM-judge) will apply, `threshold` = the bar (e.g. `confidence >= 0.8`). This
  is the **escape hatch that keeps taste expressible** — taste is legal, just never *unmeasured*.

A criterion that is neither is not "soft", it's **unfinished** — push back and convert it.

## Grill discipline (grill-with-docs, re-targeted to the DoD)

The interview is a **grill**, not a form-fill. Adopted from Matt Pocock's `grill-with-docs` — the codebase-correct successor to grill-me (the decision + why: `research/2026-06-16-matt-pocock-workflow-adopt-decision.md`) — re-targeted from eliciting a *PRD* to eliciting a **measurable DoD**:

- **Interrogate relentlessly, ONE question at a time**, walking down each branch of the design tree and resolving dependencies between decisions before moving on. Reach **shared understanding** before you draft a single criterion — never dump a `dod.yaml` early.
- **Explore, don't ask, what the codebase can answer.** If a question is answerable by reading the repo (does a journey spec exist? what does the projection expose?), go look — spend the human's attention only on what lives in their head: intent, taste, priorities, trade-offs.
- **Maintain a ubiquitous-language glossary as you go** — `prototype/documentation/context.md`. Challenge every fuzzy term against it ("polished" — defined where? "cohesive" vs the existing entry?), cross-reference code, sharpen it. A DoD written in precise shared terms is one the evaluator and the builders read the same way.
- **Record hard-to-reverse decisions as ADRs** — `prototype/documentation/adr/<NNNN>-<slug>.md` — the non-obvious calls a glossary can't hold (a scope cut, a chosen trade-off, a rejected alternative). The DoD references them so the "why" survives.
- **Keep the human the decision-maker, never a rubber-stamp.** They own taste. If you must use jargon they may not follow (a Playwright concept, a DS token, "idempotent"), **zoom out to an ELI5 first** so their answer is real. *Lead* the conversation (don't fire 50 passive questions); but never decide taste for them.
- **Grill on a capable / frontier model.** Grilling leans on the model's parametric knowledge to surface options the human hasn't considered; set the goal-session effort high for kickoff. Implementation can run cheaper (the [[model-selection]] split — Sonnet builds, the capable model interviews + reviews).
- **Scope to a grillable size.** If the epic is too big to grill inside the smart zone (~120k tokens), break it into pieces and grill each — a half-grilled epic on an exhausted context yields a vague DoD.
- **Ungrillable → prototype, don't guess.** A high-fidelity question you can only answer by *seeing* it ("how should this feel?") is not grillable on paper — note it for a throwaway prototype/spike, resolve it there, then encode the answer. Never bake a guess into a criterion.

## Flow

1. **Read the template.** `.claude/epic-dod.template.yaml` is the schema (this project's copy; another
   project supplies its own). Also skim `.claude/project-profile.yaml` for the personas + the
   design-system gate, and glance at `prototype/e2e/` (the journeys + smoke specs you'll reference).

2. **Grill the human** (per the **Grill discipline** above — one question at a time, design-tree order, explore-don't-ask, zoom-out on jargon) — fill the fields in this order, one conversation, with checkpoints:
   - **outcome** — make them say, in ONE sentence, what the finished *whole* must achieve for a real
     user. If it's a feature list, push for the user-meaningful end state.
   - **journeys** — the named end-to-end paths that MUST stay alive. Tie each to an **existing**
     Playwright spec id (don't invent a runner). If the epic needs a path no spec covers yet, note it
     as a journey the `test-verifier` must add — the DoD names it now so it can't be silently dropped.
   - **cohesion_bar** — the whole-product visual/UX bar per-component conformance can't see (shared
     grid, type scale, spacing rhythm, tone). This is prose the *evaluator* criterion will own.
   - **done_looks_like / non_goals** — concrete observable end state; explicit out-of-scope.
   - **criteria** — the gate. For EACH, force the check. Run the taste→check interrogation above.
     Walk the personas (`project-profile.yaml`) so no persona's "done" is silently omitted.
   - **saturation probe (the anti-Goodhart step — REQUIRED; it MUST appear in the kickoff transcript)** —
     for the `cohesion_bar` and each criterion, explicitly ask the human: **"what would let this pass the
     test but still be wrong?"** Encode the answer as an additional criterion (or sharpen the existing
     one) so the eval measures the real thing, not a proxy that saturates at 100% while the product
     drifts. This is the step that makes the hill the *right* hill — the `outcome-evaluator` and a
     `factory-retro` transcript audit both look for it; do not skip it.

3. **Draft `dod.yaml`** and commit it with the epic at **`prototype/documentation/dod/<slug>.yaml`**,
   where `<slug>` is the epic's **Linear Project name, sanitized** — lowercased with every run of
   non-alphanumeric characters collapsed to a single `-` (e.g. *"Outcome-altitude loop (Moves 1-3)"* →
   `outcome-altitude-loop-moves-1-3`). **This exact path + slug is how the heartbeat's epic-eval scan
   locates the DoD** (`factory-heartbeat.ps1` → `Invoke-EpicEvalScan`), so it must match the project
   name — an epic with no `dod.yaml` at this path is never auto-evaluated. Fill every field; leave
   **no** `REPLACE ME` placeholder (the linter rejects those too). **Also commit/update the durability
   layer the grill produced:** `prototype/documentation/context.md` (the sharpened ubiquitous-language
   glossary) and any ADRs (`prototype/documentation/adr/<NNNN>-<slug>.md`) — so the next epic's DoD
   speaks the same precise language and the hard-to-reverse "why"s survive.

4. **Gate — run the linter, iterate until green:**
   ```
   node eval-suite/dod-lint.mjs <path/to/dod.yaml>
   ```
   It exits non-zero and lists every offending criterion (no check, no `kind`, an unresolvable machine
   `ref`, or an evaluator with no rubric). **Do not finish kickoff until it exits 0.** No crisp
   measure → no run.

5. **Hand off.** Report the path + a one-line summary (N journeys, M criteria, which are machine vs
   evaluator). The epic can now build; at epic completion the orchestrator runs the **outcome-evaluator**
   against this file and produces the 60-second grokable packet.

## Anti-patterns (call these out when you see them)

- **A wall of machine criteria, zero evaluator criteria, on a visually-led epic** — you've measured
  what's easy, not what matters. If cohesion is the point, there must be an evaluator criterion that
  owns it. (This is exactly the Goodhart failure the post-mortem found: box-model conformance
  saturated at 100% while the product drifted.)
- **An evaluator criterion with a vague rubric name and no threshold** — name the rubric and set the
  bar, or the judge has nothing to clear.
- **Journeys that duplicate the route-smoke floor** — `routes.smoke.spec.ts` already covers "every
  route mounts" by construction; list a journey only when a specific path is the epic's point.
- **Smuggling scope via done_looks_like** — keep it to the observable end state of the stated outcome;
  new scope is a new criterion (and maybe a new story), discussed with the human.

## Related
- Template + gate: `.claude/epic-dod.template.yaml`, `eval-suite/dod-lint.mjs` (project layer).
- Scorer: the **outcome-evaluator** agent (judges the finished epic against this DoD).
- Loop: the `feature-factory` **epic-completion** step runs the evaluator + packet, escalating only on
  divergence (`plans/2026-06-12-outcome-loop-build-plan.html`, Moves 2.3/2.4).
- Story-grain gate (the sibling, one altitude down): `/factory plan`.
