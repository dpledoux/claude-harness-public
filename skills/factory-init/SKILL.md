---
name: factory-init
description: Stand up the agent factory in any repo using the SHARED harness. Ensures the canonical harness is installed at ~/.claude, then generates only this project's wiring (factory.config.json), product shape (project-profile.yaml), and any project-unique overrides — never copies of the generic agents. Use to stand up the software factory in a new codebase.
---

# factory-init

Stand up the factory in the current repo **by reference, not by copy**. The seven
agents, the orchestrator, build-with-tests, and the hooks are the *shared harness*
([claude-harness](C:\AI Projects\claude-harness)) installed once at `~/.claude/`.
A project does not duplicate them — it inherits them and supplies only what is unique
to it. This is the three-system model: **harness (how agents behave) > wiki
(knowledge) + project (this product's shape)**.

## Steps

1. **Ensure the harness is installed.** If `~/.claude/agents/feature-factory`-class
   files are missing or stale, run the harness installer:
   `powershell -ExecutionPolicy Bypass -File "C:\AI Projects\claude-harness\install-harness.ps1"`.
   Idempotent — re-running is a no-op. The generic agents/skills/commands/hooks now
   resolve at the user level for every project; never copy them into the repo.

2. **Detect the stack.**
   - Languages/build: `package.json` (npm/pnpm scripts), `pyproject.toml`, `go.mod`, `Cargo.toml`, etc.
   - Backend vs. frontend: a real server (Express/Next API/FastAPI/Rails/Go) or client-only (+ a mock layer like MSW)? This sets each package's `backendStyle`.
   - Buildable packages + their UI/data folder conventions.
   - Test runner + typecheck + lint commands (the gate); the VCS host for PRs (`gh`?); the **Linear team**.
   - Personas, if the product has them. A design system / visual source of truth, if any.

3. **Confirm the detected profile** with the human (packages, gate commands, Linear team, personas, design-system gate, concurrency cap). Adjust before writing.

4. **Generate `.claude/factory.config.json`** — the machine wiring the harness reads:
   - `project.name`, `project.root`, `project.worktreeRoot`
   - `linear.team.id`, `linear.states.{Backlog,Todo,InProgress,InReview,Done}`, `linear.labels.{factory,blocked,factory-ready,Bug,Feature}` (create missing labels via the Linear MCP; map the pipeline onto the team's existing workflow states)
   - `safety.telegramBridge` (path to this repo's bridge, if used)

5. **Generate `.claude/project-profile.yaml`** — the product shape the harness reads:
   - `personas:` (the authoritative list; `[]` for a non-persona product)
   - `packages:` each with `role`, `backendStyle` (`msw`|`real`|`none`), `uiDirs`, `dataDirs`
   - `designSystemGate:` true|false (computed-style conformance test required when true)
   - `domain:` `{ skill, docs, lifecycle }`
   - **The generic agents fail loudly if this file is missing** — always generate it.

6. **Write project-only pieces** (NOT the generic agents — those are inherited):
   - the repo's `.claude/hooks/` + `.claude/settings.json` wiring (block-secrets, format-on-edit, typecheck-on-stop, vet-tool-call tuned to this repo's formatter/typechecker), and `.claude/safety/` if using Z1/Telegram
   - the `factory-heartbeat.ps1` runner (reads `factory.config.json`; registered to the scheduler, disabled until billing measured)
   - domain skills + any **local agent overrides** (a same-named `.claude/agents/<role>.md` shadows the harness copy only where this project genuinely differs)

7. **Add a `## The Factory` section** to the repo's root `CLAUDE.md`, plus the layer model + the routing litmus test (see claude-harness `HARNESS-MANIFEST.md`).

8. **Verify** the scaffold: harness resolves from `~/.claude` (agents/skills present), `factory.config.json` + `project-profile.yaml` parse, settings.json valid, hooks `node --check` pass, `/factory` registered, Linear labels exist. Grep the repo `.claude` for hardcoded Linear UUIDs or another project's personas/packages -> expect none (those belong in the two generated files).

## Why by-reference

Copies drift. With the harness at `~/.claude`, a fix to an agent improves **every**
project at once; a project overrides only what it must, in one obvious place. The two
generated files are the entire surface a new project tunes.

## Related
- Harness source of truth: `C:\AI Projects\claude-harness` (+ `install-harness.ps1`, `HARNESS-MANIFEST.md`).
- `plans/2026-06-03-three-systems-decoupling.html` — the decoupling design.
- `plans/2026-05-29-agent-factory.html` — the original factory design.
