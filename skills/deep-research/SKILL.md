---
name: deep-research
description: Operator-layer deep research that survives compaction. Runs a structured pass — frame the research questions, gather from the web + provided docs, synthesize, and write durable findings to a dated file under research/ — and is resumable across sessions because it re-reads its own prior findings first. Use for open-ended exploratory questions ("research the X market", "what's the state of Y", "compare approaches to Z", "deep-dive on this vendor/standard/trend") that need sourced, persistent findings rather than a one-shot answer. Do NOT use for codebase questions (use graphify or the codebase-researcher agent) or real-estate domain term lookups (use the domain-real-estate skill).
---

# deep-research (operator layer · exploratory)

Open-ended research dies on compaction: a session gathers fifteen sources, synthesizes, then context resets and the work is gone. You prevent that. Every run writes durable, sourced findings to a dated file under `research/` and **resumes from that file** on the next session — so research accretes across sessions instead of restarting. This is exploratory, operator-layer work, not a codebase or domain-term lookup.

# Critical rules (read first)

- **Resume before you research.** ALWAYS glob `research/` for an existing file on this topic and read it FIRST. If one exists, continue it — append new findings, never silently restart.
- **The findings file is the deliverable.** A run is not done until findings are written to disk. An in-chat answer that never hits `research/` does NOT count — that is the exact failure (compaction-loss) this skill exists to prevent.
- **Every claim carries a source.** URL, doc path, or "(inference)" tag. No bare assertions. An unsourced finding is a hypothesis, mark it `OPEN`.
- **Stay in your lane (Law 2 boundaries):** codebase/architecture questions → run `graphify query` or the `codebase-researcher` agent, NOT this. Real-estate term definitions (cap rate, IRR, DSCR…) → the `domain-real-estate` skill, NOT this. This skill is for open-ended *external* exploration.
- **Frame questions before gathering.** Write the explicit research questions first; gather against them. No question list → unfocused dumping.
- **Wiki-first, then wiki-back (Knowledge Base OS integration).** BEFORE web-searching, query the wiki: run `wiki-search "<topic>"` (or read `C:\AI Projects\wiki\compiled\index.md`) to reuse what's already known. AFTER writing findings to `research/`, also copy the findings file to `C:\AI Projects\wiki\raw\research\` so compile-wiki folds it into the knowledge base. The project `research/` file is the working copy; the wiki copy is the durable cross-project record. See `plans/2026-06-02-llm-knowledge-base-os.html`.
- **Two-pass for build / roadmap mining (don't stop at the compiled hub).** Compiled `concepts/` articles are *principles* — a synthesis, **lossy by design** (the gold particulars are read at compile time but distilled away). When the goal is implementable specifics (a backlog, "what exactly did they do", a how-to), do **Pass 1** = compiled hubs for breadth + ranking, then **Pass 2** = for each high-value hub, follow its `compiled_from:` pointer into the **raw transcript** and extract the concrete moves (exact steps, numbers, mechanisms). Budget the raw reads, or **fan out one sub-agent per high-value source**. Compiled = recall; `raw/` = the gold. (Articles with a `## Concrete techniques` section already surface the particulars — read that first.) Skipping Pass 2 is the #1 way a wiki-mined roadmap silently overfits to whatever three hubs you happened to read. **And mine difference-first:** even when you *do* read the raw, the subtle misses come from *assimilating* a source into your existing mental model and dropping the distinctions that don't fit (e.g. reading "the retro runs per-issue" but writing it up as your existing *weekly* retro). For each high-value source, explicitly record **what it does DIFFERENTLY than the consumer's current system** — cadence, sequencing, structure, defaults — not just the technique it adds. Fresh sub-agents who don't share that anchoring surface the deltas best; reading it fully is not enough.

# Read first

| Source | Path | What to extract |
|---|---|---|
| Prior findings on this topic | `research/*-<topic-slug>.md` (glob it) | what's already answered, which questions are still `OPEN`, prior sources — to resume not restart |
| User-provided docs / links | whatever the user pasted or pointed at | primary facts, quotes, constraints — these outrank web results |
| The web | `WebSearch` → `WebFetch` the strongest hits | current state, comparisons, primary-source detail to answer each open question |
| Sibling research files | `research/` (other slugs) | cross-references — link related prior research instead of re-deriving it |

# The pass (run in order)

1. **Resume.** Glob `research/` for `*-<topic-slug>.md`. If found, read it; your job is to advance its `OPEN` questions. If not, this is a fresh topic.
2. **Frame.** Write 3–7 explicit research questions. For a resumed topic, carry forward the unanswered ones and add any new ones.
3. **Gather.** Work the questions: ingest user-provided docs first (they outrank the web), then `WebSearch` + `WebFetch` the strongest sources. Capture source URL/path with each fact as you go.
4. **Synthesize.** Per question: a sourced answer, confidence (High/Med/Low), and any contradiction between sources called out explicitly. Don't smooth over disagreement.
5. **Write durable findings.** Write/update `research/YYYY-MM-DD-<topic-slug>.md` using the template below. Dated filename; never overwrite a different topic's file. Update the date in the filename only when starting a genuinely new dated pass — otherwise update the existing file in place and log the new pass under "Session log".
6. **Report.** Surface the findings-file path + a 3-line digest (answered / still open / next step) so the caller knows where the durable artifact lives.

# Output template (the findings file)

Write this shape to `research/YYYY-MM-DD-<topic-slug>.md`:

```markdown
# Research: <topic>
- Status: in-progress | settled
- Last updated: YYYY-MM-DD
- Slug: <topic-slug>

## Research questions
1. <question> — [ANSWERED | OPEN | PARTIAL]
2. ...

## Findings
### Q1: <question>
- **Answer:** <synthesis> — confidence: High/Med/Low
- **Sources:** <url | doc path>; <url>
- **Contradiction:** <if any source disagrees, state it> (omit if none)

### Q2: ...

## Open threads
- <unresolved question or lead to chase next session>

## Sources consulted
- <url | path> — <one-line what-it-gave>

## Session log
- YYYY-MM-DD: <what this pass added / which questions it moved>
```

# Worked example (abridged)

> **Input:** "Deep-research the state of AI-agent 'software factory' orchestration patterns — what do others do for crash-safety and parallelism?"
>
> **Run:**
> 1. *Resume* — glob `research/` → no `*-agent-factory-patterns.md`; fresh topic.
> 2. *Frame* — Q1 how do teams make agent pipelines crash-safe? Q2 how is parallelism bounded? Q3 where's the human gate? Q4 what fails in practice?
> 3. *Gather* — WebSearch the patterns; WebFetch two strong write-ups; ingest the user's pasted thread.
> 4. *Synthesize* — Q1 durable-state-as-ledger (High; two sources agree). Q2 worktree-per-task with a concurrency cap (Med; one source). Q4 OPEN — no good post-mortem data found.
> 5. *Write* — `research/2026-06-02-agent-factory-patterns.md` with Q1–Q3 ANSWERED, Q4 OPEN, sources listed.
> 6. *Report* — "Findings: `research/2026-06-02-agent-factory-patterns.md`. Answered 3/4 (ledger crash-safety, bounded worktree parallelism, plan-level gate). Still open: real-world failure-mode data. Next: find published agent-pipeline post-mortems."
>
> Next session, "continue that factory research" → reads the file, sees Q4 OPEN, picks up there instead of restarting.

# Related
- `codebase-researcher` agent / `graphify query` — for questions answerable from THIS repo's code. deep-research is for external/open-ended topics.
- `domain-real-estate` skill — for real-estate term definitions. deep-research does not define glossary terms.
- This is the first **operator / knowledge-stack** skill (the polydao `research-skill` / `claude-deep-research-skill` pattern — durable research memory that survives compaction). Source archived at `C:\AI Projects\ideas\2026-06-01-agentic-excellence\01-polydao-skills-ecosystem.md`.
