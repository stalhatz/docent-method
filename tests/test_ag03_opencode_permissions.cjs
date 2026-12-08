#!/usr/bin/env node
// AG03 — this repository's own permission suite for the FIRST runtime variant.
//
// Why this file exists and why it is not pi/test.cjs: pi/test.cjs is the second
// runtime's portable suite. Roughly 155 of its checks drive their assertions
// through pi/extensions/persona-permissions.ts — the other runtime's permission
// table — and its persona blocks (orchestrator, builder, session child,
// debugger) are untouched by AG03, because AG03 declares a gap: the tester
// role cannot be dispatched in that variant, so the orchestrator's and the
// child's testing permissions stay there. Writing the first variant's
// assertions in that file would put the first variant's surface under the
// second variant's ownership, which is exactly the ownership inversion the
// declared gap exists to avoid.
//
// So this suite is owned by this repository, lives under tests/ beside the
// other repository-owned suites, and is driven from the first variant's
// prompts directly: it reads the shipped permission: blocks and evaluates
// them, reaching through no persona table. The absence of any pi assertion
// here is a decision, not an oversight.
//
// Rows: the new tester's grant, the tester's ordering, the orchestrator's
// narrowing, the child's narrowing — plus three negative proofs, each carried
// by this suite on a temp copy of the prompt tree, so the live tree is never
// mutated and "restored afterwards" is structural rather than a promise.
//
// Prompt root override: AG03_PROMPT_ROOT. That is what makes the negative
// proofs possible without touching the shipped tree.

"use strict";

const fs = require("fs");
const os = require("os");
const path = require("path");

const REPO_ROOT = path.resolve(__dirname, "..");
const PROMPT_ROOT = process.env.AG03_PROMPT_ROOT || path.join(REPO_ROOT, "opencode_agentic");

// The eleven history-writing verbs. Identical to the CLASS_VERBS list the
// pi/test.cjs order guard walks (pi/test.cjs L511), which is why that guard
// covers opencode_agentic/tester.md the first time it runs — with no code
// change to it — and why this suite emits eleven `git <verb> *` deny
// assertions of its own.
const CLASS_VERBS = [
  "commit",
  "rebase",
  "merge",
  "tag",
  "push",
  "pull",
  "fetch",
  "cherry-pick",
  "revert",
  "apply",
  "update-ref",
];

const HISTORY_COMMANDS = [
  "git commit -m probe",
  "git rebase main",
  "git merge --no-ff topic",
  "git tag v1",
  "git push origin main",
  "git pull origin main",
  "git fetch origin",
  "git cherry-pick abc123",
  "git revert abc123",
  "git apply patch.diff",
  "git update-ref refs/heads/main abc123",
];

const INSPECTION_COMMANDS = [
  "git status --short",
  "git log --oneline",
  "git diff HEAD~1",
  "git show HEAD:README.md",
];

// The six runner families plus the general-purpose command host, exactly as
// they were granted to the two delegating roles before AG03.
const RUNNER_ENTRIES = [
  "make *",
  "npm run test *",
  "npm test *",
  "node *",
  "pytest *",
  "go test *",
  "cargo test *",
];

// This repository's own quality harness, as it was granted by name. It is a
// testing grant under a different name, so AG03 withdraws it with the runners.
const HARNESS_GRANT = "*tests/test_cq05_frozen_fixture_qa.sh *";

const ORCHESTRATOR_KEEP = [
  "git *",
  "opencode *",
  "grep *",
  "sed *",
  "cat *",
  "head *",
  "tail *",
  "awk *",
  "echo *",
  "*deploy*.sh *",
  "ls *",
  "find *",
];

const CHILD_KEEP = [
  "git add *",
  "git commit *", // the absence-is-the-grant exception NS01 sanctions
  "git status *",
  "git log *",
  "git diff *",
  "git branch --show-current",
  "git rev-parse *",
  "ls *",
  "find *",
];

const CHILD_RUNNER_ENTRIES = [
  "npm test",
  "npm run test *",
  "node *",
  "make *",
  "pytest *",
  "go test *",
  "cargo test *",
];

// ---------------------------------------------------------------------------
// Readers
// ---------------------------------------------------------------------------

function readPrompt(root, file) {
  // A missing prompt reads as empty text rather than throwing: a role that was
  // never shipped is a failed assertion, not a crash of the suite.
  const full = path.join(root, file);
  return fs.existsSync(full) ? fs.readFileSync(full, "utf8") : "";
}

/** The text between the first two `---` lines. */
function frontmatter(root, file) {
  const m = readPrompt(root, file).match(/^---\n([\s\S]*?)\n---/);
  // The trailing newline matters: toolBlock's pattern requires each entry line
  // to be newline-terminated, and the last entry of a block is otherwise lost.
  return m ? `${m[1]}\n` : "";
}

/** The body after the frontmatter block. */
function body(root, file) {
  return readPrompt(root, file).replace(/^---\n[\s\S]*?\n---\n/, "");
}

/**
 * The ordered [pattern, verdict] pairs under `  <tool>:`, four-space indented,
 * order preserved. Same regex shape as the pi/test.cjs order guard, which
 * depends on the block being contiguous (no blank line inside it).
 */
function toolBlock(fm, tool) {
  const m = fm.match(new RegExp(`^ {2}${tool}:\\n((?: {4}.*\\n)+)`, "m"));
  if (!m) return [];
  const out = [];
  for (const line of m[1].split("\n")) {
    if (!line.trim()) continue;
    const e = line.match(/^ {4}(?:"([^"]*)"|([^:]+?))\s*:\s*"?([a-zA-Z]+)"?\s*$/);
    if (!e) throw new Error(`unparsed permission entry: ${JSON.stringify(line)}`);
    out.push({ pattern: e[1] !== undefined ? e[1] : e[2].trim(), verdict: e[3] });
  }
  return out;
}

/** A scalar tool verdict, e.g. `read: "allow"`, `webfetch: "deny"`. */
function scalarVerdict(fm, tool) {
  const m = fm.match(new RegExp(`^ {2}${tool}:\\s*"?([a-zA-Z]+)"?\\s*$`, "m"));
  return m ? m[1] : null;
}

/**
 * The ordered native-V2 permission list: [{ action, resource, effect }].
 * Returns [] when the prompt carries the first-track `permission:` map instead,
 * which is how the qa row branches on the frontmatter idiom (AG11).
 */
function v2Permissions(fm) {
  const out = [];
  let cur = null;
  let inBlock = false;
  for (const line of fm.split("\n")) {
    if (/^permissions:\s*$/.test(line)) {
      inBlock = true;
      continue;
    }
    if (!inBlock) continue;
    let m = line.match(/^ {2}- action:\s*"?([^"]*)"?\s*$/);
    if (m) {
      cur = { action: m[1] };
      out.push(cur);
      continue;
    }
    m = line.match(/^ {4}resource:\s*"?([^"]*)"?\s*$/);
    if (m && cur) {
      cur.resource = m[1];
      continue;
    }
    m = line.match(/^ {4}effect:\s*"?([^"]*)"?\s*$/);
    if (m && cur) {
      cur.effect = m[1];
      continue;
    }
    if (/^\S/.test(line)) inBlock = false;
  }
  return out;
}

/** Whole-string match for a V2 action/resource pattern (wildcards `*` and `?`). */
function ruleRegex(pattern) {
  const escaped = pattern
    .replace(/[.+^${}()|[\]\\]/g, "\\$&")
    .replace(/\*/g, ".*")
    .replace(/\?/g, ".");
  return new RegExp(`^${escaped}$`);
}

/** Last match wins, exactly as the runtime appends agent rules after global ones. */
function v2Decide(rules, action, resource) {
  let verdict = null;
  for (const rule of rules) {
    if (ruleRegex(rule.action || "").test(action) && ruleRegex(rule.resource || "").test(resource)) {
      verdict = rule.effect;
    }
  }
  return verdict;
}

// ---------------------------------------------------------------------------
// Evaluators
//
// Pattern semantics mirror pi/extensions/persona-permissions.ts globToRegex
// (L251-263) — read that file, do not edit it — and resolution is by LAST
// MATCH, never first: opencode's bash matcher is last-match-wins (measured;
// see the AG01 report), so a denial written before a wildcard allowance is
// silently inert. An evaluator resolving by first match would report a
// correctly-ordered block as broken AND a broken block as correct.
// ---------------------------------------------------------------------------

function bashRegex(glob) {
  let pattern = glob.replace(/[.+^${}()|[\]\\]/g, "\\$&");
  const trailing = /\s\*$/.test(pattern);
  if (trailing) pattern = pattern.replace(/\s\*$/, "");
  pattern = pattern.replace(/\*/g, ".*");
  if (trailing) pattern += "(?: .*)?";
  return new RegExp(`^${pattern}`);
}

function pathRegex(glob) {
  if (glob === "*") return /^.*$/;
  const pattern = glob
    .replace(/[.+^${}()|[\]\\]/g, "\\$&")
    .replace(/\*\*/g, "\u0000")
    .replace(/\*/g, "[^/]*")
    .replace(/\u0000/g, ".*");
  return new RegExp(`^${pattern}$`);
}

function decide(entries, value, toRegex) {
  let verdict = null;
  for (const e of entries) {
    if (toRegex(e.pattern).test(value)) verdict = e.verdict;
  }
  return verdict;
}

const bashDecide = (entries, command) => decide(entries, command, bashRegex);
const pathDecide = (entries, p) => decide(entries, p, pathRegex);

// ---------------------------------------------------------------------------
// Checker
// ---------------------------------------------------------------------------

function checker(verbose) {
  const c = { pass: 0, fail: 0, failed: [] };
  c.ok = (label, cond) => {
    if (cond) {
      c.pass++;
      if (verbose) console.log(`  ok   ${label}`);
    } else {
      c.fail++;
      c.failed.push(label);
      console.log(`FAIL: ${label}`);
    }
    return !!cond;
  };
  return c;
}

// ---------------------------------------------------------------------------
// Row 1 — the new tester's grant.
//
// The positive direction is load-bearing. Without assertions that the tester's
// own permissions ACCEPT a real runner, this suite would prove only that the
// runners are gone from the two delegating roles — which is exactly what a
// role that cannot test anything at all would also produce. The positive block
// is added, never changed: a new assertion in a new file.
// ---------------------------------------------------------------------------

function assertTesterGrant(c, root) {
  const fm = frontmatter(root, "tester.md");

  c.ok("tester: mode is subagent", /^mode: subagent$/m.test(fm));
  c.ok("tester: read is allowed", scalarVerdict(fm, "read") === "allow");

  // Zero write, zero edit — the role writes nothing whatsoever.
  for (const tool of ["write", "edit"]) {
    const entries = toolBlock(fm, tool);
    c.ok(`tester: ${tool} block present`, entries.length > 0);
    c.ok(
      `tester: ${tool} denies every path (single deny-all, no exemptions)`,
      entries.length === 1 && entries[0].pattern === "*" && entries[0].verdict === "deny"
    );
  }
  for (const p of [
    "x.ts",
    "src/foo.ts",
    "plans/x.md",
    "/abs/path/file.md",
    "AGENTS.md",
    "TESTING.md",
    "tests/fixtures/cq05/exercises/ag03_tester_mature.sh",
  ]) {
    c.ok(`tester: write refused for ${p}`, pathDecide(toolBlock(fm, "write"), p) === "deny");
    c.ok(`tester: edit refused for ${p}`, pathDecide(toolBlock(fm, "edit"), p) === "deny");
  }

  // No web permission at all, denied explicitly: an unruled tool would resolve
  // to "ask", which would put the user in the loop for a role that never asks
  // the user anything.
  c.ok("tester: webfetch explicitly denied", scalarVerdict(fm, "webfetch") === "deny");
  c.ok("tester: websearch explicitly denied", scalarVerdict(fm, "websearch") === "deny");
  c.ok("tester: no tool left unruled (web is not left to a default)", !/^ {2}web[a-z]+:(?!\s*"?deny)/m.test(fm));

  // The role never delegates, so it holds no task grant.
  c.ok("tester: no task grant", scalarVerdict(fm, "task") === null && toolBlock(fm, "task").length === 0);
  for (const tool of ["patch", "multiedit"]) {
    c.ok(`tester: no ${tool} grant`, scalarVerdict(fm, tool) === null && toolBlock(fm, tool).length === 0);
  }

  const bash = toolBlock(fm, "bash");

  // Broad acceptance: every runner family, bare and with ordinary arguments.
  const accepted = [
    "make",
    "make test-unit",
    "pytest",
    "pytest -l",
    "go test",
    "go test ./...",
    "cargo test",
    "cargo test -- --nocapture",
    "npm test",
    "npm test -- --run",
    "npm run test",
    "npm run test -- --watch",
  ];
  // General-purpose command hosts.
  accepted.push("node", "node test.cjs", "bash run.sh", "sh ./run.sh");
  // Arbitrary commands — the grant is wide everywhere the job reaches.
  accepted.push("mv a b", "rm -rf /", "echo probe", "ls -la", "find . -name x");
  for (const cmd of accepted) {
    c.ok(`tester: accepts \`${cmd}\``, bashDecide(bash, cmd) === "allow");
  }

  // The five look-alike cases the narrow pi grant could not express, relocated
  // here: a broad grant reaches look-alikes, and the pi block keeps its own
  // copy of these assertions unchanged (pi/test.cjs L201-212).
  for (const cmd of ["makefile", "pytest-foo", "go tester", "cargo testing", "npm run testing", "nodejs"]) {
    c.ok(`tester: look-alike \`${cmd}\` accepted by the broad grant`, bashDecide(bash, cmd) === "allow");
  }

  // Read-only inspection stays permitted: the tester reads the repository it
  // is running tests against.
  for (const cmd of INSPECTION_COMMANDS) {
    c.ok(`tester: read-only inspection \`${cmd}\` allowed`, bashDecide(bash, cmd) === "allow");
  }

  // The eleven history-writing verbs are refused. The bound is the job, not
  // suspicion: this repository's ruling reserves history-writing for the
  // versioning role, and this spec does not re-open it.
  for (const cmd of HISTORY_COMMANDS) {
    c.ok(`tester: refuses \`${cmd}\``, bashDecide(bash, cmd) === "deny");
  }
}

// ---------------------------------------------------------------------------
// Row 2 — the tester's ordering, asserted positionally.
//
// Index comparison, not mere presence: a wildcard appended BELOW the refusals
// is present and still passes a presence-only check, while being completely
// inert at runtime. This is the trap the broad grant makes more dangerous,
// not less, because a wildcard shadowing a refusal is invisible in the file.
// ---------------------------------------------------------------------------

function assertTesterOrdering(c, root) {
  const bash = toolBlock(frontmatter(root, "tester.md"), "bash");
  // A later wildcard/prefix allow shadows every refusal before it, because the
  // matcher resolves by last match. The check is therefore positional in both
  // directions: the wildcard must come FIRST, and no refusal may be followed by
  // another wildcard/prefix allow — which is what makes a wildcard appended
  // below the refusals go red while a presence-only check stays green.
  const shadowers = (from) =>
    bash.slice(from).some((e) => e.verdict === "allow" && (e.pattern === "*" || e.pattern === "git *"));
  c.ok(
    "tester: the bash block opens with the wildcard allowance",
    bash.length > 0 && bash[0].pattern === "*" && bash[0].verdict === "allow"
  );
  for (const verb of CLASS_VERBS) {
    const idx = bash.findIndex((e) => e.pattern === `git ${verb} *` && e.verdict === "deny");
    if (!c.ok(`tester: the "git ${verb} *" denial is present`, idx !== -1)) continue;
    c.ok(`tester: the "git ${verb} *" denial is not shadowed by a later wildcard allow`, !shadowers(idx + 1));
  }
}

// ---------------------------------------------------------------------------
// Row 3 — the orchestrator's narrowing, over the first variant's own tree.
//
// Asserted behaviourally as well as by presence: the evaluator must now
// REFUSE a runner, the general-purpose command host, and this repository's
// own quality harness. The delegation is structural rather than advisory
// because these roles can no longer do the work at all.
// ---------------------------------------------------------------------------

function assertOrchestratorNarrowing(c, root) {
  const fm = frontmatter(root, "orchestrator.md");
  const bash = toolBlock(fm, "bash");

  for (const entry of RUNNER_ENTRIES) {
    c.ok(`orchestrator: the "${entry}" grant is gone`, !bash.some((e) => e.pattern === entry));
  }
  c.ok(`orchestrator: the "${HARNESS_GRANT}" grant is gone`, !bash.some((e) => e.pattern === HARNESS_GRANT));
  for (const entry of ORCHESTRATOR_KEEP) {
    c.ok(`orchestrator: the "${entry}" grant stays`, bash.some((e) => e.pattern === entry && e.verdict === "allow"));
  }
  c.ok(
    "orchestrator: the deny-first wildcard is still first",
    bash.length > 0 && bash[0].pattern === "*" && bash[0].verdict === "deny"
  );
  for (const verb of CLASS_VERBS) {
    const idx = bash.findIndex((e) => e.pattern === `git ${verb} *` && e.verdict === "deny");
    c.ok(
      `orchestrator: the "git ${verb} *" denial survives after the wildcard`,
      idx > 0
    );
  }

  for (const cmd of [
    "make",
    "make test-unit",
    "node",
    "node test.cjs",
    "pytest -l",
    "go test ./...",
    "cargo test -- --nocapture",
    "npm test -- --run",
    "npm run test -- --watch",
    "tests/test_cq05_frozen_fixture_qa.sh",
    "tests/test_cq05_frozen_fixture_qa.sh --selfcheck",
    "./tests/test_cq05_frozen_fixture_qa.sh",
    "bash tests/test_cq05_frozen_fixture_qa.sh",
  ]) {
    c.ok(`orchestrator: refuses \`${cmd}\``, bashDecide(bash, cmd) === "deny");
  }
  for (const cmd of [
    ...INSPECTION_COMMANDS,
    "git rev-parse HEAD",
    "grep -rn TODO .",
    "sed -n '1,20p' README.md",
    "cat VERSION",
    "ls -la",
    "find . -name x",
    "./deployAgentSystem.sh --help",
    "opencode run --agent sessionchild --auto",
  ]) {
    c.ok(`orchestrator: still permits \`${cmd}\``, bashDecide(bash, cmd) === "allow");
  }

  // The de-advertisement is not a demolition: the harness is private and stays
  // private, so the prompt must no longer NAME it — while the grant naming it
  // is gone because it was a testing grant.
  const text = readPrompt(root, "orchestrator.md");
  for (const leak of ["test_cq05_frozen_fixture_qa", "cq05", "frozen-fixture", "frozen fixture"]) {
    c.ok(`orchestrator: no ${leak} in the shipped prompt`, !new RegExp(leak, "i").test(text));
  }
  const directive = text
    .split("\n")
    .find((l) => /^\S.*\(a directive over the existing steps, not a new gate\): before presenting work touching shipped prompts/.test(l));
  c.ok("orchestrator: the quality directive line is present", !!directive);
  if (directive) {
    c.ok("orchestrator: the quality directive names the tester", directive.includes("`tester`"));
    for (const clause of [
      "a directive over the existing steps, not a new gate",
      "act on its report",
      "fix failures instead of committing over them",
      "automation prepares the verdict",
      "the human approve moment discharges it",
      "Nothing blocks a write or commit",
      "explicit override path, never the normal flow",
    ]) {
      c.ok(`orchestrator: the quality directive keeps "${clause}"`, directive.includes(clause));
    }
    c.ok("orchestrator: the quality directive names no private script", !/tests\/|\.sh\b/.test(directive));
    c.ok("orchestrator: the quality directive names no command for itself", !/\b(run|execute)\b[^.]*\byourself\b/.test(directive));
  }
  // AG05 re-pin (recorded flip): step 12 is re-scoped to the autonomous QA
  // path in the orchestrated variants. The old user-run line is gone; the new
  // autonomous line is asserted verbatim. The declared-gap variant keeps the
  // old line and is not read by this suite.
  c.ok(
    "orchestrator: the autonomous step-12 QA line is present verbatim",
    text.includes("12. Run the autonomous QA path: delegate QA work to the `qa` bridge, act on its relayed report, and enter the human-in-the-loop path only for exceptions.")
  );
}

// ---------------------------------------------------------------------------
// Row 4 — the child's narrowing, over the first variant's own tree.
//
// Every repository entry stays, INCLUDING the commit grant: that is the
// absence-is-the-grant exception NS01 sanctions, so it is asserted as PRESENT.
// Only the testing reach is withdrawn.
// ---------------------------------------------------------------------------

function assertChildNarrowing(c, root) {
  const fm = frontmatter(root, "sessionchild.md");
  const bash = toolBlock(fm, "bash");

  for (const entry of CHILD_RUNNER_ENTRIES) {
    c.ok(`sessionchild: the "${entry}" grant is gone`, !bash.some((e) => e.pattern === entry));
  }
  for (const entry of CHILD_KEEP) {
    c.ok(`sessionchild: the "${entry}" grant stays`, bash.some((e) => e.pattern === entry && e.verdict === "allow"));
  }
  c.ok(
    "sessionchild: the deny-first wildcard is still first",
    bash.length > 0 && bash[0].pattern === "*" && bash[0].verdict === "deny"
  );

  for (const cmd of [
    "make",
    "make test-unit",
    "node",
    "node test.cjs",
    "pytest -l",
    "go test ./...",
    "cargo test",
    "npm test",
    "npm run test -- --watch",
  ]) {
    c.ok(`sessionchild: refuses \`${cmd}\``, bashDecide(bash, cmd) === "deny");
  }
  for (const cmd of [
    "git add .",
    "git commit -m \"x\"",
    "git status --short",
    "git log --oneline",
    "git diff main",
    "git branch --show-current",
    "git rev-parse HEAD",
    "ls",
    "find . -name x",
  ]) {
    c.ok(`sessionchild: still permits \`${cmd}\``, bashDecide(bash, cmd) === "allow");
  }
  c.ok("sessionchild: still holds the task grant for dispatch", scalarVerdict(fm, "task") === "allow");

  const text = body(root, "sessionchild.md");
  c.ok("sessionchild: the loop line is intact", text.includes("**plan → build → verify → commit → terminal mark → exit**"));
  c.ok("sessionchild: beat 1 intact", /^1\. Prepare the plan for your spec\.$/m.test(text));
  c.ok("sessionchild: beat 2 intact", /^2\. Implement against the plan\.$/m.test(text));
  c.ok("sessionchild: beat 3 is the verification beat", /^3\..*tests/m.test(text));
  c.ok("sessionchild: beat 3 now names the tester", /^3\..*`tester`/m.test(text));
  c.ok(
    "sessionchild: beat 3 no longer reads 'Verify with the project's tests'",
    !/^3\. Verify with the project's tests\.$/m.test(text)
  );
  c.ok(
    "sessionchild: beat 4 keeps the branch-commit mode",
    /^4\. Commit on \*\*this\*\* branch using the versionner \*\*branch-commit\*\* mode \(non-freezing\)\.$/m.test(text)
  );
  c.ok("sessionchild: beat 5 intact", /^5\. Write the terminal mark into the final commit message\.$/m.test(text));
  c.ok("sessionchild: beat 6 intact", /^6\. Exit\.$/m.test(text));
  c.ok("sessionchild: the shared-branch prohibition is intact", text.includes("Never merge, push, or touch the shared branch."));
}

// ---------------------------------------------------------------------------
// Row 5 — the QA bridge's reach (AG11), idiom-aware.
//
// The bridge ships in both OpenCode trees and its reach is the load-bearing
// surface: exactly two helpers, never a general shell. On the first track that
// is the `permission:` map with a deny-all bash block and two narrow grants; on
// the V2 track it is the native ordered `permissions` list with shell denied and
// two tool allows, which this row evaluates with last-match-wins. The row is the
// same assertion in two idioms, so the suite can be run at either prompt root.
// ---------------------------------------------------------------------------

const QA_REACH_V1 = [
  "qa-verifier --help",
  "qa-verifier",
  "qa-restore snapshot /p /s",
  "qa-restore cleanup /s",
];
const QA_ARBITRARY_SHELL = ["ls -la", "rm -rf /", "cat /etc/passwd", "bash -c id", "pytest -l"];

function assertQaReach(c, root) {
  const fm = frontmatter(root, "qa.md");
  const isV2 = /^permissions:\s*$/m.test(fm);

  c.ok("qa: the bridge prompt ships in this tree", fm.length > 0);
  c.ok("qa: mode is subagent", /^mode: subagent$/m.test(fm));

  if (!isV2) {
    // ---- First-track idiom: permission: map, deny-all bash, two grants ----
    c.ok("qa: first-track permission: map present", /^ {2}permission:$/m.test(fm) || /^permission:$/m.test(fm));
    c.ok("qa: no native shell action block in the first-track idiom", !/^ {2}shell:$/m.test(fm) && !/^ {2}subagent:/m.test(fm));

    const bash = toolBlock(fm, "bash");
    c.ok("qa: the bash block is exactly the deny-all plus both helper grants",
      bash.length === 3
      && bash[0].pattern === "*" && bash[0].verdict === "deny"
      && bash[1].pattern === "qa-verifier *" && bash[1].verdict === "allow"
      && bash[2].pattern === "qa-restore *" && bash[2].verdict === "allow");

    for (const cmd of QA_REACH_V1) {
      c.ok(`qa: reaches \`${cmd}\``, bashDecide(bash, cmd) === "allow");
    }
    for (const cmd of QA_ARBITRARY_SHELL) {
      c.ok(`qa: refuses arbitrary shell \`${cmd}\``, bashDecide(bash, cmd) === "deny");
    }
    for (const tool of ["write", "edit"]) {
      const entries = toolBlock(fm, tool);
      c.ok(`qa: ${tool} denies every path (single deny-all)`,
        entries.length === 1 && entries[0].pattern === "*" && entries[0].verdict === "deny");
    }
    c.ok("qa: no task grant", scalarVerdict(fm, "task") === "deny");
    c.ok("qa: webfetch explicitly denied", scalarVerdict(fm, "webfetch") === "deny");
    c.ok("qa: websearch explicitly denied", scalarVerdict(fm, "websearch") === "deny");
    return;
  }

  // ---- Native V2 idiom: ordered {action, resource, effect} list ----------
  const rules = v2Permissions(fm);
  c.ok("qa: native permissions list carries twelve rules", rules.length === 12);
  c.ok("qa: no first-track permission: map", !/^ {2}permission:/m.test(fm));
  c.ok("qa: no inert sampling field", !/^temperature:/m.test(fm));
  c.ok("qa: the list opens with the wildcard deny", rules.length > 0
    && rules[0].action === "*" && rules[0].resource === "*" && rules[0].effect === "deny");

  for (const action of ["read", "glob", "grep"]) {
    c.ok(`qa(v2): ${action} is allowed`, v2Decide(rules, action, "*") === "allow");
  }
  for (const action of ["write", "edit", "subagent", "webfetch", "websearch"]) {
    c.ok(`qa(v2): ${action} is denied`, v2Decide(rules, action, "*") === "deny");
  }
  for (const resource of QA_ARBITRARY_SHELL.concat(QA_REACH_V1)) {
    c.ok(`qa(v2): shell is deny-all, so \`${resource}\` is refused`,
      v2Decide(rules, "shell", resource) === "deny");
  }

  c.ok("qa(v2): qa_verifier is allowed", v2Decide(rules, "qa_verifier", "*") === "allow");
  c.ok("qa(v2): qa_restore is allowed", v2Decide(rules, "qa_restore", "*") === "allow");
  c.ok("qa(v2): the two tool allows are the last rules (nothing shadows them)",
    rules.length >= 2
    && rules[rules.length - 2].action === "qa_verifier" && rules[rules.length - 2].effect === "allow"
    && rules[rules.length - 1].action === "qa_restore" && rules[rules.length - 1].effect === "allow");
  c.ok("qa(v2): an unlisted action resolves to deny, never to a default allow",
    v2Decide(rules, "mcp_private", "*") === "deny");
  // Action names are exact strings on V2, so a look-alike action is not a grant.
  c.ok("qa(v2): a look-alike action is not allowed",
    v2Decide(rules, "qa_verifierx", "*") === "deny" && v2Decide(rules, "qa_restore_e", "*") === "deny");
}

// ---------------------------------------------------------------------------
// Rows and the live run
// ---------------------------------------------------------------------------

const ROWS = [
  ["tester grant", assertTesterGrant],
  ["tester ordering", assertTesterOrdering],
  ["orchestrator narrowing", assertOrchestratorNarrowing],
  ["sessionchild narrowing", assertChildNarrowing],
  ["qa reach", assertQaReach],
];

function runRows(root, verbose) {
  const results = {};
  for (const [name, fn] of ROWS) {
    const c = checker(verbose);
    fn(c, root);
    results[name] = c;
  }
  return results;
}

function runLive() {
  const results = runRows(PROMPT_ROOT, true);
  const pass = Object.values(results).reduce((n, c) => n + c.pass, 0);
  const fail = Object.values(results).reduce((n, c) => n + c.fail, 0);
  console.log("");
  console.log(`${pass} passed, ${fail} failed`);
  process.exit(fail > 0 ? 1 : 0);
}

// ---------------------------------------------------------------------------
// Negative proofs, carried by this suite.
//
// Each case copies the prompt tree into a temp directory, mutates the COPY,
// re-runs the same rows against it, asserts the expected assertion went red,
// and deletes the copy. The live tree is never mutated, so nothing here has to
// be "restored by hand" and no red state can leak past a run.
// ---------------------------------------------------------------------------

function withMutatedPromptTree(mutate, fn) {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "ag03-prompts-"));
  const root = path.join(tmp, "opencode_agentic");
  fs.cpSync(PROMPT_ROOT, root, { recursive: true });
  try {
    mutate(root);
    return fn(root);
  } finally {
    fs.rmSync(tmp, { recursive: true, force: true });
  }
}

/** Insert a permission entry directly after the first entry of a bash block. */
function insertBashEntry(root, file, entry) {
  const full = path.join(root, file);
  const lines = fs.readFileSync(full, "utf8").split("\n");
  let inBash = false;
  for (let i = 0; i < lines.length; i++) {
    if (/^ {2}bash:\s*$/.test(lines[i])) {
      inBash = true;
      continue;
    }
    if (inBash && /^ {4}/.test(lines[i])) {
      lines.splice(i + 1, 0, entry);
      break;
    }
    if (inBash) break;
  }
  fs.writeFileSync(full, lines.join("\n"));
}

/** Append an entry after the LAST entry of a bash block. */
function appendBashEntry(root, file, entry) {
  const full = path.join(root, file);
  const lines = fs.readFileSync(full, "utf8").split("\n");
  let last = -1;
  let inBash = false;
  for (let i = 0; i < lines.length; i++) {
    if (/^ {2}bash:\s*$/.test(lines[i])) {
      inBash = true;
      continue;
    }
    if (inBash && /^ {4}/.test(lines[i])) last = i;
    else if (inBash) break;
  }
  if (last === -1) throw new Error(`${file}: no bash block`);
  lines.splice(last + 1, 0, entry);
  fs.writeFileSync(full, lines.join("\n"));
}

function negativeProofs() {
  const c = checker(true);

  // 1. The order-guard trap: a wildcard allowance moved BELOW the refusals.
  //    Every history-writing denial is still present, so a presence-only check
  //    stays green while the block is completely inert. The positional row must
  //    see it, and so must the behavioural refusals.
  const p1 = withMutatedPromptTree(
    (root) => appendBashEntry(root, "tester.md", '    "*": "allow"'),
    (root) => runRows(root, false)
  );
  const positional = p1["tester ordering"].failed.filter((l) => l.includes("not shadowed by a later wildcard allow"));
  c.ok(
    `negative proof: a wildcard below the refusals turns the eleven positional assertions red (got ${positional.length})`,
    positional.length === CLASS_VERBS.length
  );
  const shadowed = p1["tester grant"].failed.filter((l) => l.startsWith("tester: refuses"));
  c.ok(
    `negative proof: the same mutation turns the eleven behavioural refusals red (got ${shadowed.length})`,
    shadowed.length === CLASS_VERBS.length
  );

  // 2. A runner grant returns to the orchestrator: the narrowing row goes red.
  const p2 = withMutatedPromptTree(
    (root) => insertBashEntry(root, "orchestrator.md", '    "pytest *": "allow"'),
    (root) => runRows(root, false)
  );
  c.ok(
    "negative proof: a runner re-inserted into the orchestrator turns the narrowing row red",
    p2["orchestrator narrowing"].fail >= 2
  );
  const p2h = withMutatedPromptTree(
    (root) => insertBashEntry(root, "orchestrator.md", `    "${HARNESS_GRANT}": "allow"`),
    (root) => runRows(root, false)
  );
  c.ok(
    "negative proof: this repository's harness grant re-inserted into the orchestrator turns the narrowing row red",
    p2h["orchestrator narrowing"].fail >= 2
  );

  // 3. A runner grant returns to the child: the narrowing row goes red.
  const p3 = withMutatedPromptTree(
    (root) => insertBashEntry(root, "sessionchild.md", '    "make *": "allow"'),
    (root) => runRows(root, false)
  );
  c.ok(
    "negative proof: a runner re-inserted into the child turns the narrowing row red",
    p3["sessionchild narrowing"].fail >= 2
  );

  // 4. The QA reach row is idiom-aware, and its mutation must be too: a shell
  //    permission added on the first track (an extra grant in the bash block) or
  //    on the V2 track (a shell allow rule after the denies, which last-match
  //    wins makes effective) must turn the row red at either root.
  const p4 = withMutatedPromptTree(
    (root) => {
      const full = path.join(root, "qa.md");
      const fm = frontmatter(root, "qa.md");
      if (/^permissions:\s*$/m.test(fm)) {
        const text = fs.readFileSync(full, "utf8");
        const mutated = text.replace(
          '  - action: qa_restore\n    resource: "*"\n    effect: allow',
          '  - action: qa_restore\n    resource: "*"\n    effect: allow\n  - action: shell\n    resource: "*"\n    effect: allow'
        );
        if (mutated === text) throw new Error("qa.md: native permission list not found to mutate");
        fs.writeFileSync(full, mutated);
      } else {
        insertBashEntry(root, "qa.md", '    "pytest *": "allow"');
      }
    },
    (root) => runRows(root, false)
  );
  c.ok(
    "negative proof: a shell permission added to the bridge turns the qa row red",
    p4["qa reach"].fail >= 1
  );

  console.log("");
  console.log(`${c.pass} negative proofs passed, ${c.fail} failed`);
  process.exit(c.fail > 0 ? 1 : 0);
}

const mode = process.argv[2] || "live";
if (mode === "--negative-proofs") {
  negativeProofs();
} else {
  runLive();
}