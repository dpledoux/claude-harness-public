# claude-harness

The generic **agent harness** behind my Claude Code projects: the agents, orchestrator, skills, hooks and
safety layer that decide *how* AI agents behave, independent of what they're building.

It installs into the user-level Claude config (`~/.claude`), so every project on the machine inherits it.
A fix made here improves every project at once, and no project carries its own drifting copy.

> **About this copy.** Public snapshot of a private working repo, with history squashed. It is the generic
> layer of a three-repo system; the product it was extracted from is
> [real-estate-deal-ecosystem](https://github.com/dpledoux/real-estate-deal-ecosystem-public).

---

## Why this exists (the intent)

I built a software factory in which Claude Code agents take a Linear issue all the way to a merged PR without
a human in the loop. At first every agent, skill and hook lived inside that one product repo. Two problems
showed up quickly:

1. **Improvements didn't compound.** A better validator or a new safety rule helped one project, and a second
   project meant copying files that would immediately drift apart.
2. **Product assumptions leaked into generic behavior.** Agents hardcoded "five personas" or "a `prototype/`
   package," so they couldn't build anything else.

The harness is the answer: **behavior is written once and kept generic; each project supplies only its shape.**

## The thinking

- **Separate behavior, knowledge and product.** Behavior lives here. Knowledge lives in a wiki that agents
  query. Product specifics live in each project. The routing test for any change: *Would I want this verbatim
  in an unrelated project?* If yes, it goes here. See [`HARNESS-MANIFEST.md`](HARNESS-MANIFEST.md).
- **Generic agents read a project profile instead of assuming.** Each project provides
  `factory.config.json` (tracker IDs, paths) and `project-profile.yaml` (personas, buildable packages and
  their layer conventions, design-system gate). The same agents build a different product by reading a
  different profile.
- **Override, don't fork.** A project can replace any harness file by putting a same-named file in its own
  `.claude/` (Claude Code resolves project-first). The harness itself never gets a one-project tweak.
- **Specialists with restricted tools and fixed output contracts.** The researcher and validator are
  read-only. The backend builder never touches UI, and the frontend builder never touches schemas or mocks.
  The test verifier edits only tests. Narrow tools make each agent's failures smaller and easier to diagnose.
- **Deterministic gates over polite instructions.** Anything that *must* hold is enforced by a hook, not just
  a prompt: secrets can't be written, typecheck runs on stop, issues can't move to `Done` without a merged
  PR or a PR be opened without tests, and every risky tool call is vetted.
- **Autonomy with a safety envelope.** `vet-tool-call` sorts tool calls into tiers: obviously safe calls run
  instantly, ambiguous ones go to a model reviewer, and high-risk, task-irrelevant ones (credential access,
  exfiltration, destructive git) are auto-denied or escalated to my phone through the Telegram approval
  bridge. Escalations feed a self-tuning loop, so recurring safe asks stop interrupting.
- **The system improves itself, under review.** `factory-retro` mines loop-backs, blocked issues and
  vetting decisions, then *proposes* rule, skill and agent edits. Proposals go to a log for review and are
  never auto-applied. `factory-evals` measures whether a harness change actually helped.
- **Say no on purpose.** [`.out-of-scope/`](.out-of-scope/) records ideas I evaluated and deliberately
  rejected (e.g. a workflow DSL, vector RAG over the wiki) and why, so they don't get re-litigated.

## How the three repos fit together

```
                 ┌──────────────────────────────────────────────┐
                 │  claude-harness       HOW agents behave      │
                 │  (this repo → ~/.claude)                     │
                 └───────────────┬──────────────────────────────┘
                     installs into / governs every project
            ┌────────────────────┴─────────────────────┐
            ▼                                          ▼
┌────────────────────────────────┐      ┌────────────────────────────────┐
│  real-estate-deal-ecosystem    │ ◀──▶ │  llm-wiki-engine               │
│  WHAT gets built               │ asks │  WHAT agents know              │
│  product + config + profile    │ files│  ingest → compile → recall     │
└────────────────────────────────┘ back └────────────────────────────────┘
```

- **This repo** depends on neither of the others.
- **[real-estate-deal-ecosystem](https://github.com/dpledoux/real-estate-deal-ecosystem-public)** is the first
  project built on it. It holds only its domain skills, its two config files, and the factory's operational
  scripts (heartbeat, health checks, gate daemon). It's where you can see the harness running for real:
  80+ issues taken from story to merged PR.
- **[llm-wiki-engine](https://github.com/dpledoux/llm-wiki-engine)** is the knowledge service. The harness
  ships the *call path* to it (the `wiki-lookup` skill and the `wiki-before-web` hook, so agents check
  accumulated knowledge before searching the web). The wiki's own build machinery lives in that repo.
- [`WIKI-COVERAGE.md`](WIKI-COVERAGE.md) closes the loop: it tracks which ideas from the wiki were
  implemented in the harness, backlogged, rejected or are being watched, with pointers to where each landed.

## What's inside

| Dir | What |
|---|---|
| [`agents/`](agents/) | The factory specialists: `codebase-researcher`, `story-writer`, `spec-writer`, `backend-builder`, `frontend-builder`, `test-verifier`, `implementation-validator`, plus the epic-level `outcome-evaluator` |
| [`skills/feature-factory`](skills/feature-factory/) | The orchestrator: goal → Linear stories (one human gate) → each story driven one idempotent step at a time to a merged PR. All state lives in Linear, so a crash just resumes |
| [`skills/factory-*`](skills/) | `factory-heartbeat` (the unattended scheduler), `factory-inbox` (drop a Markdown file, get Linear work), `factory-init` (stand the factory up in a new repo), `factory-retro`, `factory-evals` |
| [`skills/epic-kickoff`](skills/epic-kickoff/) | Co-authors a falsifiable Definition of Done for an epic before it builds, which the `outcome-evaluator` scores after merge (the anti-Goodhart loop) |
| [`skills/product-discovery`](skills/product-discovery/) + 13 more | A context-triggered discovery "brain" (assumptions, experiments, opportunity trees, OKRs, interview scripts, adversarial pre-mortems) that turns a fuzzy idea into a factory-ready backlog |
| [`skills/`](skills/) (rest) | Methodology: `build-with-tests`, `verify-ui`, `bug-investigation`, `deep-research`, `plan-html`, `skill-auditor`, `skill-security-auditor`, `axi` (agent-ergonomic CLI output), `vendor-skill` |
| [`hooks/`](hooks/) | `vet-tool-call`, `block-secrets`, `factory-transition-gate` (+ tests), `typecheck-on-stop`, `format-on-edit`, `wiki-before-web` |
| [`safety/`](safety/) | Risk policy and the Telegram human-approval bridge |
| [`commands/`](commands/) | `/factory`, `/epic-kickoff`, `/plan`, `/execute`, `/factory-queue`, … |

## Start here (for humans and agents)

1. [`HARNESS-MANIFEST.md`](HARNESS-MANIFEST.md): what belongs here and why.
2. [`skills/feature-factory/SKILL.md`](skills/feature-factory/SKILL.md): the orchestrator, end to end.
3. [`hooks/vet-tool-call.js`](hooks/vet-tool-call.js): how autonomy is kept safe.
4. [`agents/implementation-validator.md`](agents/implementation-validator.md): the independent check that replaces human PR review.
5. [`WIKI-COVERAGE.md`](WIKI-COVERAGE.md): how research turned into the decisions here.

## Install

```powershell
powershell -ExecutionPolicy Bypass -File .\install-harness.ps1            # install/update into ~/.claude
powershell -ExecutionPolicy Bypass -File .\install-harness.ps1 -WhatIf    # dry run
```

Idempotent: only changed files are copied. Windows-first (PowerShell), built for Claude Code. Some skills
expect a Linear workspace and a project `factory.config.json`; `factory-init` generates that.

## Credits

- `skills/doc-author`: vendored verbatim from [mintlify/docs](https://github.com/mintlify/docs) (MIT), with
  local changes in a sibling overlay file; see its `provenance.json`.
- The product-discovery skills are adapted from [phuryn/pm-skills](https://github.com/phuryn/pm-skills) (MIT, © Pawel Huryn).

## License

MIT, see [LICENSE](LICENSE).
