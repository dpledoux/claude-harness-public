# Decision: do NOT build a DSL for verifiable workflows

- **Status:** Rejected for us (2026-06-03)
- **Decision:** No custom workflow DSL (à la Elicit's AshPL). The factory's legibility comes from the **Linear ledger** (state) + **CI gates** + the **machine-readable validator findings** — not from a typed program describing each run.
- **Why:** A DSL is high-rigor but massive over-engineering, justified only for high-stakes provenance (e.g. scientific research). Our crash-safety + auditability needs are already met. The effort would dwarf the benefit at our scale.
- **Auto-close:** a request to "encode the SDLC as a DSL / a typed workflow language" matches this — close it pointing here unless durable-execution needs outgrow the Linear ledger (revisit trigger: coordination-noise becomes a measured retro problem — see B11 watch).
