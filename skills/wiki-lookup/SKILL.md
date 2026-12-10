---
name: wiki-lookup
description: Consult Donovan's global knowledge base at C:\AI Projects\wiki BEFORE answering from your own knowledge or going to the web. Use in ANY project whenever a question touches domain knowledge, prior research, decisions already made, tools/vendors already evaluated, or Donovan's stated preferences - anything he may have captured before. Trigger phrases - "what do we know about", "have we looked at / researched", "what did I decide on", "according to the wiki", "didn't we cover this" - plus any open-domain question where prior findings likely exist. Do NOT use for codebase-structure questions (use graphify), to ingest or compile new material (use compile-wiki / wiki-now), or for real-estate term definitions (use domain-real-estate).
---

# wiki-lookup

The wiki at `C:\AI Projects\wiki\` is the first source of truth for domain knowledge, research findings, decisions, and preferences across ALL projects. This skill is the **read path** - consult it before answering from your own weights or reaching for the web.

This is the medium-reliability tier of the wiki story: the `wiki-before-web.ps1` hook deterministically intercepts `WebSearch`, but the hook only fires once you have *decided* to search the web. This skill fires on the **shape of the question** so the wiki gets consulted even when you would have answered directly.

## When to use

- A question about something Donovan likely researched, decided, or captured before.
- Before any `WebSearch` on an open-domain topic (the hook backs this up, but check here first).
- Before asserting a domain fact you are not certain of - the wiki may already have the sourced answer.

## When NOT to use

- Codebase-structure questions -> use `graphify query`.
- Adding new material to the wiki -> use `wiki-now` (express) or `compile-wiki` (batch).
- Real-estate term definitions -> use `domain-real-estate`.

## The pass

### 1. Search
Run the ranked search over compiled articles:

```
powershell -NoProfile -File "C:\AI Projects\wiki\tools\wiki-search\wiki-search.ps1" "<query>"
```

Use 2-5 content words from the question as the query. It returns the top compiled articles with a score, title, relative path, and a one-line summary.

### 2. Read the hits
`Read` the listed paths (under `C:\AI Projects\wiki\compiled\`) that look relevant. Prefer the wiki's synthesized article over re-deriving the answer. Follow `[[backlinks]]` inside an article if a neighbor is more on-point.

### 3. Decide
- **Wiki answers it** -> answer from the wiki; cite the article path so Donovan can trace it.
- **Wiki is thin / silent** -> fall back to `WebSearch`, then **file the new findings back** to `C:\AI Projects\wiki\raw\research\` (or `raw\_inbox\`) so the next session compounds on it. Per global config, `deep-research` outputs always file to the wiki, not just the project.

## Why this exists

The wiki only compounds if it is actually consulted. Leaving the read path to a soft "wiki-search first" instruction means it gets skipped under context pressure. This skill makes the lookup a first-class, auto-firing step; the `WebSearch` hook makes "wiki before web" non-negotiable for the one case that leaks the most value.
