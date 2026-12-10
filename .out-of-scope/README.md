# .out-of-scope — decisions NOT to build (ADRs)

One file per idea we've **deliberately rejected**, written as a short ADR. The `codebase-researcher` / triage reads these first and can **auto-close** an incoming request that matches one — so we don't re-litigate settled decisions (Matt Pocock's `.out-of-scope/` pattern; backlog item B10).

Seeded from the rejection table in `WIKI-COVERAGE.md`. Add one whenever you say "no" to something for a reason worth remembering.

## Index
- [`no-vector-rag-over-wiki.md`](no-vector-rag-over-wiki.md) — use agentic Grep + a subagent, not a vector store.
- [`no-dsl-for-workflows.md`](no-dsl-for-workflows.md) — Linear-ledger + CI give legibility; a DSL is over-engineering.
