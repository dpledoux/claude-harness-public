#!/usr/bin/env node
/**
 * PreToolUse hook — B15 factory pipeline transition gate.
 *
 * Makes the two highest-risk factory step-transitions NON-BYPASSABLE in code
 * (not merely discouraged by the orchestrator prompt). Mirrors vet-tool-call.js:
 * deny via EXIT CODE 2 + stderr (authoritative — beats permissions.allow); a
 * silent exit 0 DEFERS (emits no decision) so the Z1 vet hook's own allow/deny
 * still stands for the same call.
 *
 *   1. PR gate   — block Bash `gh pr create` on a factory/* branch unless the
 *      branch's diff vs origin/main includes a committed test file. Enforces
 *      "no PR (=> no validate/merge) without verify having produced tests" —
 *      the backlog's named case: "reach validate without verify is blocked by code".
 *      Sub-rule (verify-ui): when the diff also CHANGES UI (a .tsx/.jsx/.vue/.svelte
 *      source that is not itself a test), the diff must include a browser/e2e
 *      (Playwright) test — a unit test alone is not enough for a UI change.
 *   2. Done gate — block a Linear `save_issue` that moves an issue to the Done
 *      state UNLESS its PR (factory/<id>) is actually MERGED. Enforces "never
 *      mark Done while the PR is open/red" — the exact bypass observed in the wild
 *      (PRs merged with a failing required check, then marked Done).
 *
 * GitHub branch protection enforces the *git merge*; this hook enforces the
 * *Linear-state* transitions the orchestrator could otherwise write directly.
 *
 * Scope: inert unless Z1_VET=1 (set only by the factory heartbeat's goal
 * sessions), so interactive sessions are never gated. FAIL CLOSED on the two
 * gated actions; DEFER (exit 0) on everything else.
 */
const fs = require("fs");
const path = require("path");
const { execSync } = require("child_process");

function deny(reason) {
  process.stderr.write("factory-transition-gate (DENY): " + reason + "\n");
  process.exit(2);
}
// No stdout + exit 0 = no permission decision => other hooks / permission rules decide.
function defer() {
  process.exit(0);
}

// A committed test file in the branch diff is the deterministic proof that
// `verify` ran before the PR. Matches *.acceptance.* / *.spec.* / *.test.* and
// anything under e2e/ __tests__/ tests/.
const TEST_FILE =
  /(^|[./])(acceptance|spec|test)\.[cm]?[jt]sx?$|(^|\/)(e2e|__tests__|tests)\//i;

// A UI source change (React/Vue/Svelte component). Generic across projects: a
// backend-only repo has no such files, so the verify-ui sub-rule stays inert
// there (self-gating).
const UI_FILE = /\.(tsx|jsx|vue|svelte)$/i;

// verify-ui evidence: a committed browser/e2e (Playwright) test. Narrower than
// TEST_FILE (which also accepts a unit test) — proves the UI was exercised in a
// browser, not just unit-tested. Matches an `e2e/` dir or a *.e2e.* / *.spec.*
// file (the prototype's Playwright tests live in e2e/ as *.spec.ts).
const E2E_FILE = /(^|\/)e2e\/|(^|[./])(e2e|spec)\.[cm]?[jt]sx?$/i;

// Detect a PR-CREATE across EVERY path a factory session could use, not just
// `gh pr create` (the old gate's blind spot): `gh api .../pulls` (REST POST),
// `curl .../pulls` (POST), and the GitHub MCP. The branch-diff + merge-tree checks
// below then apply regardless of HOW the PR is opened.
function isPrCreate(tool, cmd) {
  if (tool === "mcp__github__create_pull_request") return true;
  if (tool !== "Bash") return false;
  if (/\bgh\b[^|&]*\bpr\b[^|&]*\bcreate\b/.test(cmd)) return true;
  if (/\bgh\s+api\b[^|&]*\bpulls\b/.test(cmd) &&
      /(-X\s+POST|--method\s+POST|\s-f\s|\s-F\s|--field\s)/.test(cmd)) return true;
  if (/\bcurl\b[^|&]*\/pulls\b/.test(cmd) &&
      /(-X\s+POST|--request\s+POST|--data\b|\s-d\s|--json\b)/.test(cmd)) return true;
  return false;
}

function sh(cmd, cwd) {
  return execSync(cmd, {
    cwd,
    encoding: "utf8",
    stdio: ["ignore", "pipe", "ignore"],
    timeout: 30000,
    windowsHide: true,
  }).trim();
}

function pickIssueId(ti) {
  // The heartbeat sets Z1_ISSUE to the issue's human identifier (e.g. REA-32),
  // which is also the branch suffix and the one issue this session drives.
  const z = (process.env.Z1_ISSUE || "").trim();
  if (/^[A-Za-z]+-\d+$/.test(z)) return z;
  for (const k of ["id", "identifier", "issueId"]) {
    const v = ti && ti[k];
    if (typeof v === "string" && /^[A-Za-z]+-\d+$/.test(v.trim())) return v.trim();
  }
  return "";
}

function readDoneStateId(cwd) {
  const candidates = [
    process.env.CLAUDE_PROJECT_DIR &&
      path.join(process.env.CLAUDE_PROJECT_DIR, ".claude", "factory.config.json"),
    cwd && path.join(cwd, ".claude", "factory.config.json"),
  ].filter(Boolean);
  for (const p of candidates) {
    try {
      const cfg = JSON.parse(fs.readFileSync(p, "utf8"));
      const d = cfg && cfg.states && cfg.states.Done;
      if (d) return d;
    } catch (_) {
      /* try next candidate */
    }
  }
  return "";
}

function main() {
let raw = "";
process.stdin.on("data", (c) => (raw += c));
process.stdin.on("end", () => {
  // Inert outside factory goal-sessions (interactive sessions never set Z1_VET).
  if (process.env.Z1_VET !== "1") return defer();

  let input, tool, ti, cwd;
  try {
    input = JSON.parse(raw || "{}");
    tool = input.tool_name || "";
    ti = input.tool_input || {};
    cwd = input.cwd || process.cwd();
  } catch (_) {
    // Can't parse — let the Z1 vet hook (which fails closed) own this call.
    return defer();
  }

  // ---- PR gate: opening a PR (ANY path) on a factory branch needs committed
  // tests AND a clean merge vs origin/main. ----
  const cmd = (ti.command || "").toString();
  if (isPrCreate(tool, cmd)) {
    let branch = "";
    try {
      branch = sh("git rev-parse --abbrev-ref HEAD", cwd);
    } catch (_) {
      /* fall through; non-factory branch handling below */
    }
    if (!/^factory\//i.test(branch)) return defer(); // not a factory PR — not our gate

    let changed = "";
    try {
      changed = sh("git diff --name-only origin/main...HEAD", cwd);
    } catch (e) {
      return deny(
        "could not diff " +
          branch +
          " vs origin/main to verify tests exist (" +
          (e && e.message) +
          "). Fetch origin/main, then retry."
      );
    }
    const files = changed.split("\n").map((s) => s.trim()).filter(Boolean);
    if (!files.some((f) => TEST_FILE.test(f))) {
      return deny(
        "refusing to open a PR for " +
          branch +
          ": no test file in the diff vs origin/main. `verify` must produce acceptance tests BEFORE a PR is opened (reaching validate/merge without verify is blocked by code). Run verify, commit the tests, then retry."
      );
    }

    // verify-ui sub-rule: a UI change needs a committed browser/e2e test as
    // evidence (not merely a unit test). Inert for non-UI diffs (self-gating).
    const uiChanged = files.some((f) => UI_FILE.test(f) && !TEST_FILE.test(f));
    if (uiChanged && !files.some((f) => E2E_FILE.test(f))) {
      const example = files.find((f) => UI_FILE.test(f) && !TEST_FILE.test(f));
      return deny(
        "refusing to open a PR for " +
          branch +
          ": the diff changes UI (" +
          example +
          ") but includes no browser/e2e (Playwright) test. verify-ui requires a committed e2e test as evidence the UI was exercised in a browser before a PR — a unit test alone is not enough for a UI change. Add an e2e/Playwright test (under e2e/ or named *.e2e.* / *.spec.*), commit it, then retry."
      );
    }

    // merge-tree precheck: a branch cut before a squash-merged dependency sits on a
    // stale base and conflicts at merge (the REA-11 phantom-conflict class). Catch it
    // deterministically here, not at merge. Conservative: only DENY on a clear conflict;
    // skip silently on an older git / usage error (the strict ruleset still backstops).
    try {
      sh("git merge-tree --write-tree origin/main HEAD", cwd); // clean merge -> exit 0
    } catch (e) {
      const out = (((e && e.stdout) || "") + " " + ((e && e.message) || "")).toString();
      if (/CONFLICT/i.test(out)) {
        return deny(
          "refusing to open a PR for " +
            branch +
            ": `git merge-tree` reports it CONFLICTS with origin/main (a dependency likely squash-merged, leaving a stale base). Rebase onto current origin/main (git fetch; git rebase --onto origin/main <branch-point>), then retry."
        );
      }
      /* non-conflict error (old git / usage) -> skip the precheck */
    }
    return defer(); // tests present + no detected conflict — allowed
  }

  // ---- Done gate: `save_issue` -> Done requires a MERGED PR. ----
  if (tool === "mcp__linear-server__save_issue") {
    const DONE_UUID = readDoneStateId(cwd);
    const stateVal = String(
      ti.state != null ? ti.state : ti.stateId != null ? ti.stateId : ""
    ).trim();
    const isDone = /^done$/i.test(stateVal) || (DONE_UUID && stateVal === DONE_UUID);
    if (!isDone) return defer(); // not a Done transition

    const id = pickIssueId(ti);
    // Fail CLOSED on ambiguity (was: defer). A factory Done transition always has a
    // resolvable issue id (Z1_ISSUE per-session, or the update's own id).
    if (!id) return deny("refusing a Done transition: could not identify the issue (no Z1_ISSUE, no id in the update). Fail closed -- a Done must name a merged-PR issue.");

    const branch = "factory/" + id;
    let prState = "";
    try {
      prState = sh(
        'gh pr list --head "' + branch + '" --state all --json state --jq ".[].state"',
        cwd
      )
        .split("\n")
        .map((s) => s.trim())
        .filter(Boolean)[0] || "";
    } catch (e) {
      return deny(
        "could not determine the PR state for " +
          branch +
          " before marking " +
          id +
          " Done (" +
          (e && e.message) +
          "). Stop cleanly and re-check next wake."
      );
    }
    // Fail CLOSED (was: defer). Every factory lane -- full, express, research, bug --
    // opens a PR named factory/<id>, so a Done with NO PR is never legitimate.
    if (!prState) return deny("refusing to set " + id + " -> Done: no PR found for " + branch + ". Every factory lane opens a PR; a Done with no PR is not legitimate -- open the PR (it must merge first), then retry.");
    if (/MERGED/i.test(prState)) return defer(); // merged — Done is legitimate
    return deny(
      "refusing to set " +
        id +
        " -> Done: its PR (" +
        branch +
        ") is " +
        prState +
        ", not MERGED. The merge gate (required CI checks) must merge it first. Do NOT mark Done; stop cleanly and re-check next wake — auto-merge re-evaluates after CI."
    );
  }

  return defer();
});
}

if (require.main === module) {
  main();
} else {
  module.exports = { isPrCreate, TEST_FILE, UI_FILE, E2E_FILE };
}
