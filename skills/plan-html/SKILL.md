---
name: plan-html
description: Generate a reviewable HTML plan and open it in Lavish Editor for an annotate-and-iterate review loop (replaces the old static-render flow). Use for any plan substantive enough that the user should actually read it — multi-phase work, cross-cutting changes, or anything referenced later. Output is a standalone HTML file saved to plans/YYYY-MM-DD-{slug}.html, styled to the project's own design system.
---

# plan-html

## Philosophy & when to use

Long markdown plans don't get read. They get skimmed. HTML plans get scrolled, scanned, engaged with — and that engagement raises plan quality, which raises implementation quality.

The artifact is a **review surface**, not a static document. It is opened in **Lavish Editor**, which serves it in a local browser with an annotation layer and a long-poll feedback channel — so the human can click an exact element or select a sentence and the agent iterates against precise targets (no more "which part did you mean?").

**Invoke when:**
- The plan has 3+ phases or 5+ distinct work items.
- The plan needs visual structure (tables, file trees, callouts).
- The user will need to reference this plan in a future session.
- Compute spend is non-trivial (>$5 worth of agent work).

**Skip when:**
- The work is one or two file edits.
- A markdown todo list communicates the same thing in 10 lines.

The cost of HTML is more tokens. The benefit is human engagement. Compute is cheap; user attention is the bottleneck.

## The engine: Lavish Editor (replaces the static msedge render)

The plan is opened and iterated with the `lavish-axi` CLI. The on-disk file stays **byte-identical** — Lavish only appends an SDK `<script>` tag at *serve* time, never to disk — so the artifact remains a portable standalone HTML.

**Hardened invocation (security-gated — these are not optional):**
- Always set `LAVISH_AXI_TELEMETRY=0` (the tool otherwise sends anonymous usage pings).
- Always use the **pinned, vetted version** `lavish-axi@0.1.20`. Bump only after re-running the `skill-security-auditor` over the new version.
- **Never** run `lavish-axi setup hooks` — it installs a global SessionStart hook into `~/.claude` via a transitive dependency; we drive the CLI by name only.

| Step | Command (PowerShell shown; bash: `LAVISH_AXI_TELEMETRY=0 npx -y ...`) |
|---|---|
| Open / resume | `$env:LAVISH_AXI_TELEMETRY=0; npx -y lavish-axi@0.1.20 "plans/<file>.html"` |
| Poll for feedback | `$env:LAVISH_AXI_TELEMETRY=0; npx -y lavish-axi@0.1.20 poll "plans/<file>.html"` |
| Reply + keep looping | `... poll "plans/<file>.html" --agent-reply "<what you changed>"` |
| End the session | `$env:LAVISH_AXI_TELEMETRY=0; npx -y lavish-axi@0.1.20 end "plans/<file>.html"` |

- `poll` **long-polls** until the user sends feedback or ends the session. Run it in the background, or with a shell timeout **above 10 minutes** — never a short one, and never pass `--timeout-ms`.
- `poll` returns each annotation with an exact `selector` + text-range anchors. Apply feedback by **editing the file** — Lavish live-reloads the browser in place (scroll preserved). Then `poll --agent-reply "..."` to post your reply into the browser chat and wait for the next round.

## HARD STOP — never auto-execute

**After generating an HTML plan, do nothing else.** Stop and wait. The whole point is the *pause* — the user reading and annotating, the agent iterating. Auto-executing right after generation destroys that purpose.

1. **Generate the HTML and save it** to `plans/YYYY-MM-DD-{slug}.html`. In an **interactive** session, open it in Lavish and `poll` (above). (Headless: see the fallback below — write only, do **not** open/poll.)
2. **Output a short summary** of what's in the plan (section count, key inventories, top risks, the file path).
3. **STOP.** Do not call TaskCreate for implementation. Do not start writing other files. Do not run installation commands. Do not call ExitPlanMode.
4. **Wait for an explicit execute signal:**
   - The user runs `/execute <plan-file>`.
   - The user fires a Lavish **decision control** or sends feedback — treat as iteration: edit the file, `poll --agent-reply`, stop again.
   - The user explicitly says "implement," "execute," "build it," "ship it," "proceed" — and has reviewed.
5. **If the user says something ambiguous** like "do it" / "go ahead," ask once: *"Have you reviewed the plan in Lavish? Want any edits before I implement?"*

Prior failure mode: generation and execution ran in one continuous flow → the user never got to use the review loop they asked for. Don't repeat.

## Headless / non-interactive fallback

If there is **no human reviewing** — a factory research-lane plan, a scheduled/cron session, or any context with no browser — then **write the HTML to `plans/` with the same conventions and STOP.** Do **not** run `lavish-axi` open or `poll`: the long-poll would block forever with nobody to answer it. The Lavish loop is opt-in to a human being present.

## Structural rules

Every plan-html document MUST include these sections in this order:

1. **Hero** — eyebrow (date, status), title, lede (≤2 sentences), meta strip (owner, workspace, stack)
2. **Sticky TOC** — chip-style nav linking to each section
3. **§01 Context** — why this work; today's reality, the destination, the gap; ≥1 quote if applicable
4. **§02 Goals & success criteria** — checklist format; what "done" looks like
5. **§03 Implementation phases** — numbered P1/P2/…; each with a checkpoint (verifiable signal)
6. **§04 Folder structure / file tree** — if structural changes
7. **§05 MCPs / packages / dependencies** — if any new tools added
8. **§06+ Inventory sections** — skills, agents, commands, components, etc. as tables
9. **Decision section (optional)** — when the plan needs the user to pick options/scope, use **Lavish input-playbook native controls** (checkboxes, radios, option cards) whose handlers call `window.lavish.queuePrompt(prompt, {tag, text})`, guarded with `window.lavish && ...` so the file still renders standalone when opened directly. Do **NOT** use the old "toggle rows + Generate-summary button that emits markdown to paste back" hack — Lavish annotations and native controls replace it.
10. **Verification** — concrete checks; how each piece is known to work
11. **Risks & open questions** — table with a mitigation column
12. **Next session** — what to do once the plan ships

## Design system / styling (defer to the project)

Choose the look in this **priority order** (this mirrors Lavish's own design guidance — Lavish injects no design system of its own):

1. **A look the user named** — if the user asked for a specific style or design system, follow that.
2. **The project's design system** — if the project ships one (a `design-system.html`, a DS package, documented tokens, or an established `plans/` aesthetic), **match it**. Inline its tokens into the file's `<style>` so the plan stays self-contained. This is the default for any project that has a DS — dogfood it; don't impose a foreign look.
3. **Fallback** — only when the project has no design system: a clean dark theme, or Lavish's recommended Tailwind v4 + DaisyUI v5 (run `npx -y lavish-axi@0.1.20 design` for a copy-pasteable CDN snippet).

Styling rules regardless of source:
- **Single self-contained HTML file.** Inline `<style>` and `<script>`; inline DS tokens rather than linking remote CSS, so it renders identically opened directly. (The DaisyUI CDN fallback in #3 is the one allowed exception, used only when there is no project DS.)
- **Semantic HTML.** `<section>`, `<header>`, `<nav>`, `<details>`/`<summary>` for collapsibles.
- **Responsive**, single column on narrow screens. System font stack for sans; mono for code.
- **No screenshots / no remote images.** Draw imagery as CSS or inline SVG.

## Storage convention

- Save to `plans/YYYY-MM-DD-{slug}.html` in the workspace (NOT `~/.claude/plans/`).
- If invoked during plan-mode, write to the system-assigned plan file first; include "save to workspace" as P1 of the plan.
- Update `plans/CLAUDE.md` to list the new plan in "Currently saved."
- If the plan corresponds to a feature, add an entry to `feature-index.yaml`.

## Lavish decision-control pattern (replaces the old editable block)

When the plan needs structured input, build native controls that queue prompts straight to the agent — no copy-paste step:

```html
<label>
  <input type="checkbox" checked
         onchange="window.lavish && window.lavish.queuePrompt(
           (this.checked ? 'Include: ' : 'Drop: ') + 'P1 — build the thing',
           { tag: 'choice', text: 'P1' })">
  P1 — build the thing
</label>
<!-- one button to flush the queued prompts -->
<button onclick="window.lavish && window.lavish.sendQueuedPrompts()">Send selections to agent →</button>
```

Native controls (`input`, `select`, `textarea`, `button`, `label`, contenteditable) are interactive automatically in Lavish — no `data-lavish-action` needed. Guard every call with `window.lavish && ...` so the artifact still renders when opened directly in a browser.

## Quality checklist

Before saving:

- [ ] Hero includes eyebrow with date + status (Draft / Approved / Implemented).
- [ ] Sticky TOC has chips for every section.
- [ ] Context section has at least one quote with a cite where applicable.
- [ ] Each phase has a "Checkpoint:" line — a concrete signal that phase succeeded.
- [ ] Folder/file tree highlights new paths.
- [ ] Inventory tables include a Priority column (P0/P1/P2) so the reader sees what's load-bearing.
- [ ] Any decision controls use guarded `window.lavish.queuePrompt()` — **no** generateSummary/paste hack.
- [ ] Styling matches the project's design system (tokens inlined, self-contained).
- [ ] Verification section has ≥3 specific checks per major area.
- [ ] Risks table has a Mitigation column — no naked risks.
- [ ] File ends with a Next-session block that includes a concrete first prompt.
- [ ] Total file is one self-contained `.html` — opens directly in a browser with no dependencies.
- [ ] Interactive session: opened in Lavish (`LAVISH_AXI_TELEMETRY=0`, pinned version, no `setup hooks`). Headless session: written only, not opened.

## Related

- Opened/iterated via the `lavish-axi` CLI (Lavish Editor). Pinned + telemetry-off + never `setup hooks` (see the security notes above).
- Commands: `/plan` invokes this skill and runs the Lavish open/poll loop; `/execute` is the implementation gate.
- When in doubt about structure, mirror an existing plan in the project's `plans/` folder.
