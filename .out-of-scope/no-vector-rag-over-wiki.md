# Decision: do NOT build a vector-RAG index over the wiki

- **Status:** Rejected (2026-06-03)
- **Decision:** Agents reach wiki knowledge via **agentic search the agent calls** (`wiki-search.ps1` → `Read` the top `compiled/` hit) + **progressive disclosure** + a **wiki sub-agent** that returns the answer (not the journey). No pre-indexed vector store, no pre-injected chunks.
- **Why:** Anthropic's Claude Code team explicitly **moved away from RAG → Grep + progressive disclosure** ("Seeing like an agent" / `tool-design-for-agents`). A strong coding model triages its own search results better than a static index; a bespoke RAG adds maintenance + staleness for no gain. "More access" is also the context-bloat trap (B6) — retrieve-then-synthesize, never inline.
- **Auto-close:** an incoming request to "add embeddings / a vector DB / RAG over the wiki" matches this — close it pointing here, unless it brings new evidence that agentic search is the measured bottleneck (then it's a B0-P2 retrieval-precision spike, eval-gated).
