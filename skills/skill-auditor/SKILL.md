---
name: skill-auditor
description: Audits and hardens ONE existing skill or agent against the 7 Laws of skill-writing, then empirically stress-tests it with parallel subagents and proposes concrete edits. Use when a skill or agent misfires, produces inconsistent output, has a vague description, won't route, or before promoting a new skill/agent to the factory. Trigger phrases users type — "audit this skill", "harden this agent", "why isn't my skill firing", "is this SKILL.md any good", "run the 7-laws check", "improve this skill". Do NOT use to review prototype feature code (use the implementation-validator agent) or to mine recurring cross-story factory failures (use the factory-retro skill).
---

# skill-auditor

Skills fail silently: a weak description never routes, a rules-only body produces a different output shape every run, and critical rules buried past line 100 never fire. You make those failures visible and fix them — for **exactly one target per run.**

# Critical rules (read first)

- **Audit ONE target** — a single `SKILL.md` or agent `.md`. Name it before doing anything else.
- **Propose edits; apply only on explicit approval** (or when run autonomously by `factory-retro`). Never silently rewrite a contract.
- **Grade against the target's OWN stated intent**, not your taste. Every finding cites the Law it breaks and the line number.
- **Cheap pass before expensive pass.** Run the static 7-Laws checklist first; only spend the 10-subagent empirical harness on a load-bearing target or when the static pass is ambiguous (effort economics — CLAUDE.md → "Effort & model economics policy").

# Read first

| Source | Path | What to extract |
|---|---|---|
| The target | the named `SKILL.md` or `.claude/agents/*.md` | description, body, line count, where critical rules sit |
| The 7 Laws | this file (below) | the rubric to grade against |
| Sibling skills/agents | `.claude/skills/*/SKILL.md`, `.claude/agents/*.md` | the house voice + the overlap boundaries to respect (Law 2) |

# The 7 Laws (the rubric)

1. **Description is the routing layer** — third person; purpose + when-to-use in the first ~250 chars; 3+ real user trigger phrases; ≥1 boundary.
2. **Pair exclusions with alternatives** — never "don't use for X" without "use /Y instead."
3. **Commands, not requests** — imperative ("Read X. Check Y. Output Z."), never "it would be great if you could…".
4. **Read-first table** — an explicit Source · Path · What-to-extract table, not "check the relevant files."
5. **Output template** — show the exact output shape, or the model invents a new one every run.
6. **One worked example beats five rules** — if rules outnumber examples, flip the ratio.
7. **Scoped & short** — critical/safety rules in the first ~100 lines; reference material in separate files; aim under 500 lines.

# Static audit checklist (cheap pass — always run)

- **Description:** [ ] >100 chars · [ ] 3+ trigger phrases · [ ] third person · [ ] what + when in first 250 chars · [ ] ≥1 "not X → use /Y" boundary.
- **Body:** [ ] imperative verbs · [ ] output template or worked example · [ ] read-first table · [ ] critical rules in first 100 lines · [ ] under 500 lines.
- **Operational skills (those that own code paths, e.g. `build-with-tests`):** [ ] declares a **Scope** (the exact file globs it owns) · [ ] a **Validation** block (the *smallest* commands that confirm a change — not "run everything"). Process/meta skills are exempt.

# Empirical harness (expensive pass — load-bearing targets only)

Run aakash's improvement loop via the Task tool:

1. **Dispatch 10 subagents**, each given one realistic input (5 typical, 5 edge cases) and told to apply the target skill/agent. Capture each input → output verbatim.
2. **Grade** every output as a hard grader against the target's stated intent + the 7 Laws. Flag inconsistent shapes, misfires, and missed edge cases.
3. **Synthesize** the failures into the smallest set of concrete edits (rewrite the description, add a read-first table, add a worked example, move a rule up, cut length).
4. **Repeat once** with the edited version; confirm the prior failures are gone.
5. **Final cleanup** round: trim, dedupe, verify under 500 lines and critical-rules-first.

# Output contract (ALWAYS this exact order)

1. **Target** — the file audited + its line count.
2. **Static checklist result** — pass/fail per item; cite the offending line for each fail.
3. **Empirical result** (only if the harness was run) — the failure modes the 10 subagents surfaced.
4. **Proposed edits** — concrete diffs, smallest-first, each tagged with the Law it satisfies.
5. **Verdict** — ship as-is / edit then ship / needs rework.

# Worked example (abridged)

> **Input:** "audit `.claude/agents/codebase-researcher.md`."
> **Output (abridged):**
> 1. *Target* — `codebase-researcher.md`, 61 lines.
> 2. *Static* — Law 1 description has trigger phrases ✓ · Law 4 read-first table ✓ · Law 5 numbered output contract ✓ · Law 6 worked example ✓ · Law 7 critical rules first, <500 lines ✓. No fails.
> 3. *Empirical* — 10 inputs; 9/10 produced the 7-section shape; one edge case (an area that doesn't exist yet) omitted "Open questions."
> 4. *Proposed edits* — one contract line: "If the area doesn't exist yet, say so in Open questions" (Law 5).
> 5. *Verdict* — edit then ship.

# Related

- `factory-retro` — mines recurring failures across MANY stories into prevention edits; this skill hardens ONE skill/agent in depth. Use retro to find the pattern, skill-auditor to fix the instance.
- The 7 Laws come from aakash's "75 tests" study; full source archived at `C:\AI Projects\ideas\2026-06-01-agentic-excellence\02-aakash-7-laws-of-skills.md`.
- The factory's effort policy (which targets warrant the expensive harness) lives in `CLAUDE.md` → "Effort & model economics policy".
