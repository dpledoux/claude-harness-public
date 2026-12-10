---
name: verify-ui
description: Use Playwright MCP (and Chrome DevTools MCP for inspection) to actually open the prototype in a browser and verify a feature works. Required after building any UI change before reporting it done. Counters the "code compiles, ship it" failure mode.
---

# verify-ui

## Philosophy & when to use

A passing TypeScript build + passing unit tests = the code is correct. It does NOT mean the feature works. The most common failure mode in agentic UI work: ship a feature that compiles but doesn't actually function in the browser because nobody opened it.

This skill closes that loop. Playwright + Chrome DevTools MCPs let the agent be its own QA.

**Invoke when:**
- A UI feature has been built and is being reported as done.
- A bug fix needs verification.
- A refactor touched the render path of any component.
- ANY time the user asks "does it actually work?"

**Skip when:**
- The change is purely backend/types/non-UI.
- The user has explicitly said "I'll verify manually."

## Structural rules

A verify-ui session MUST cover:

1. **Boot** — start the dev server (or confirm it's running)
2. **Navigate** — open the relevant route in Playwright
3. **Golden path** — execute the primary user flow end-to-end
4. **Edge cases** — at least 2 (empty state, error state, persona switch, etc.)
5. **Screenshot** — capture at least one screenshot for the conversation
6. **Console check** — assert no errors in the browser console
7. **Report** — pass/fail per check, with evidence

## Workflow

### Step 1: Boot the app

Check if dev server is up; if not, start it.

```bash
# Check
curl -s http://localhost:5173 > /dev/null && echo "running" || echo "not running"

# Start (background)
cd prototype && npm run dev
# Wait for "ready in Xms" — typically <2s
```

### Step 2: Open Playwright session

Use `mcp__playwright__browser_navigate` to open the page.

### Step 3: Execute the flow

For each user story in the PRD or step in the engineering plan:
- Drive the interaction with `mcp__playwright__browser_click`, `_fill`, `_select`.
- After each interaction, `mcp__playwright__browser_snapshot` to confirm expected state.
- Assert against the accessibility tree, NOT pixels (snapshots > screenshots for assertions).

### Step 4: Edge cases

At minimum:
- **Empty state**: data missing or zero results
- **Error state**: API mock returns 500
- **Persona switch**: re-test golden path as a different persona (multi-persona feature)
- **Keyboard nav**: tab through, hit Enter, verify focus/action

### Step 5: Screenshot

Capture `mcp__playwright__browser_take_screenshot` for the canonical "this is what it looks like" image. Save to `engineering/plans/{area}/{feature}-verification.png` or include in the PR.

### Step 6: Console check

`mcp__playwright__browser_console_messages` — assert no errors. Warnings OK, errors not OK.

### Step 7: Report

Report in this format:

```markdown
## Verify-UI Report: {feature}

| Check | Result | Evidence |
|---|---|---|
| Golden path: broker uploads doc | ✅ Pass | Snapshot at step 4 shows file in vault |
| Empty state: no docs | ✅ Pass | "No documents yet" rendered |
| Error state: API 500 | ⚠️ Issue | Page crashes; expected error boundary |
| Persona switch: investor view | ✅ Pass | View loads, badges as read-only |
| Keyboard nav: Tab through doc list | ❌ Fail | Focus skips DocumentRow component |
| Console errors | ⚠️ Issue | One React warning about key prop |

**Status: Issues found — not ready to ship.** Fix the error-boundary case and keyboard focus before re-running.
```

## Chrome DevTools when to use

Playwright is for **scripted assertions**. Chrome DevTools MCP is for **interactive inspection** — when you've found an issue and need to dig:

- Inspect computed CSS to find why a token isn't applying
- Watch network requests in real time
- Examine performance / layout shifts
- Pause execution and step through

Use Playwright first; Chrome DevTools to diagnose what Playwright surfaced.

## Quality checklist

Before declaring a feature verified:

- [ ] Dev server was confirmed running (not assumed).
- [ ] Golden path was executed end-to-end, not just "the page loaded."
- [ ] At least 2 edge cases executed.
- [ ] At least one screenshot captured.
- [ ] Console errors checked — explicitly note "no errors" or list them.
- [ ] Report uses ✅/⚠️/❌ status — no "looks good" without evidence.
- [ ] If multi-persona feature: tested in at least 2 personas.

## Anti-patterns

- ❌ "The Playwright test passes, ship it" — Playwright tests aren't sufficient if they don't cover the actual user flow.
- ❌ Only testing the happy path — empty/error states are where bugs hide.
- ❌ Reporting "verified" without a screenshot — give the user a visual.
- ❌ Verifying in one persona for a multi-persona feature.

## Related

- Agent: `qa-tester` owns this skill; any agent that ships UI should invoke it.
- Composes with: `engineering-plan` (Verification: lines often reference this skill), `bug-investigation` (for reproduction).
- MCPs: `playwright` (primary), `chrome-devtools` (inspection).
