---
name: axi
description: >
  Agent eXperience Interface (AXI) -- the standard for making any agent-facing CLI, script,
  or tool OUTPUT token-cheap: TOON output, minimal default schemas, pre-computed aggregates,
  definitive empty states, content-first no-args, contextual next-steps, structured errors on
  stdout, ambient session context. Use when building, modifying, or reviewing any tool an AGENT
  parses -- our own (graphify, wiki-search, the wiki tools, factory scripts, the heartbeat) or
  a new one -- and when deciding MCP vs CLI vs script for an integration. Do NOT use it for
  human-facing UI (that is governed by the Design System). Trigger phrases users/agents hit:
  "build a CLI / tool", "this tool's output", "agent-ergonomic", "token-efficient output",
  "should this be an MCP", "TOON", "is this output AXI-compliant", "why is this tool so
  expensive". Pairs with factory-evals (measure the interface cost) and skill-security-auditor
  (vet any AXI binary before global install).
---

# Agent eXperience Interface (AXI)

Vendored from [kunchenguid/axi](https://github.com/kunchenguid/axi) (MIT) and kept current by the
[`vendor-skill`](../vendor-skill/SKILL.md) drift-check -- do not hand-edit the vendored file.

**To apply the standard:**

1. Read **`axi.vendored.md`** -- the verbatim upstream 10 principles (authoritative). Pin + source: `axi.vendored.md.provenance.json`.
2. Apply **`axi.overlay.md`** -- our deltas: the agent-vs-human boundary (DS for humans, AXI for agents), the interface-fit rubric (MCP vs CLI vs script), the conformance checker, evidence-not-dogma, and our retrofit priorities.
3. To check a real tool's output, run **`axi-conformance-check.ps1`** (pipe stdout in; `-Strict` to gate). It is itself AXI-compliant -- a worked example.

Local changes go in `axi.overlay.md`, never in `axi.vendored.md`.
