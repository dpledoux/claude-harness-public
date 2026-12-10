#!/usr/bin/env node
/**
 * Unit test for factory-transition-gate.js pure predicates (the regex contract).
 * Exercises the verify-ui sub-rule logic without the git-shelling parts.
 * Run: `node hooks/factory-transition-gate.test.js`  (exit 0 = pass, throws = fail).
 */
const assert = require("node:assert");
const {
  isPrCreate,
  TEST_FILE,
  UI_FILE,
  E2E_FILE,
} = require("./factory-transition-gate.js");

let n = 0;
const ok = (cond, msg) => {
  assert.ok(cond, msg);
  n++;
};

// --- isPrCreate detects the PR-create paths (regression guard) ---
ok(isPrCreate("Bash", "gh pr create --fill --base main"), "gh pr create");
ok(isPrCreate("mcp__github__create_pull_request", ""), "github MCP create");
ok(!isPrCreate("Bash", "gh pr view 12"), "gh pr view is not create");

// --- UI_FILE: components yes; plain logic / tests no ---
ok(UI_FILE.test("prototype/src/pages/DealPage.tsx"), "tsx is UI");
ok(UI_FILE.test("src/App.jsx"), "jsx is UI");
ok(!UI_FILE.test("prototype/src/lib/format.ts"), "plain .ts is not UI");

// --- E2E_FILE: the project's REAL Playwright tests must match (gate is satisfiable) ---
ok(E2E_FILE.test("prototype/e2e/smoke/routes.smoke.spec.ts"), "e2e/ smoke spec");
ok(E2E_FILE.test("prototype/e2e/journeys/critical-journeys.spec.ts"), "e2e/ journeys spec");
ok(E2E_FILE.test("prototype/e2e/rea-38-dealpage-ds-conformance.spec.ts"), "e2e/ acceptance spec");
ok(!E2E_FILE.test("prototype/src/lib/format.test.ts"), "a unit .test.ts is NOT e2e evidence");

// --- composed sub-rule: UI changed + only a unit test => would DENY ---
const onlyUnit = ["prototype/src/pages/DealPage.tsx", "prototype/src/pages/DealPage.test.ts"];
const uiOnlyUnit = onlyUnit.some((f) => UI_FILE.test(f) && !TEST_FILE.test(f));
ok(uiOnlyUnit && !onlyUnit.some((f) => E2E_FILE.test(f)), "UI + unit-only => denied");

// --- UI changed + an e2e test => allowed ---
const withE2e = ["prototype/src/pages/DealPage.tsx", "prototype/e2e/deal.spec.ts"];
const uiWithE2e = withE2e.some((f) => UI_FILE.test(f) && !TEST_FILE.test(f));
ok(uiWithE2e && withE2e.some((f) => E2E_FILE.test(f)), "UI + e2e => allowed");

// --- non-UI diff (backend only) => sub-rule inert (no UI changed) ---
const backend = ["src/services/deal.ts", "src/services/deal.test.ts"];
ok(!backend.some((f) => UI_FILE.test(f) && !TEST_FILE.test(f)), "no UI change => sub-rule inert");

console.log("ok - " + n + " assertions passed");
