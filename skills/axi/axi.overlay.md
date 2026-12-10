# AXI overlay -- our deltas

Upstream prose (`axi.vendored.md`) is authoritative; the items below override or extend it only where our environment needs more. (Never re-copy upstream prose here.)

## When this skill fires (routing)

Use whenever you are building, modifying, or reviewing any agent-facing CLI, script, or tool OUTPUT that an agent parses -- our own (graphify, `wiki-search`, the wiki tools, the factory scripts, the heartbeat) or any new tool -- and when deciding how to integrate a service (MCP vs CLI vs script). Do NOT apply it to human-facing UI.

## The boundary: who consumes the output?

The unit is the surface's CONSUMER, not the repo:

- **Agent-facing surface** (an agent parses it) -> AXI governs it (this skill).
- **Human-facing surface** (a person reads it) -> the project **Design System** governs it; do NOT apply AXI. Token-minimal, help-suppressed output is the wrong thing for a human.

Two symmetric source-of-truth gates: **Design System for humans, AXI for agents.**

## Interface-fit rubric (before reaching for an MCP)

Match the interface to the access pattern, not to habit:

- High-frequency, read-heavy, CLI-amenable path -> a CLI / AXI. (MCP tool schemas cost ~2-3x; evidence: the kunchenguid/axi benchmark, 915 graded runs -- GitHub MCP 87% @ $0.148 vs gh-axi 100% @ $0.050.)
- Rare, stateful, or no-good-CLI service -> an MCP earns its schema tax.
- Always question a reflexive MCP default; flag redundant MCPs to consolidate.

## Enforce, do not just instruct

Conformance is checked deterministically by **`axi-conformance-check.ps1`** (this skill dir). Pipe an agent-facing tool's stdout to it for a per-principle scorecard:

```
<tool> ... | powershell -NoProfile -File axi-conformance-check.ps1 -Name <tool> -Strict
```

Advisory by default; `-Strict` exits non-zero only on the two unambiguous gaps (ambiguous blank output, leaked dependency stack traces). Promote more principles to blocking only after a soak proves their precision (see the integration roadmap R1).

## Held to evidence, not dogma

AXI is a foundational lens but a single-author, Sonnet-era standard. Keep it accountable through the interface-cost eval (`factory-evals`): if a retrofit does not measurably cut tokens/turns, do not ship it. Foundational is not unfalsifiable.

## Our retrofit priority (grounded 2026-06-08)

graphify is the #1 retrofit target (highest parse-frequency x lowest conformance: no content-first home, no next-steps, no truncation, `[EXTRACTED]` boilerplate). graphify's `query` should also be measured against plain Grep/Glob -- do not assume the precomputed index beats agentic search. `wiki-search` needs only an N-of-M total + results-path hints. The factory `overall: ... (pass= healed= ...)` summary line is already exemplary -- copy it.
