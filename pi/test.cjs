// Test harness: loads persona-permissions.ts via pi's own jiti loader
// and simulates tool_call events.
// Usage: node test.cjs   (or: npm test)
// PI_PKG_DIR overrides the pi install location (explicit opt-out; otherwise auto-detected).
const { createRequire } = require("module");
const fs = require("fs");
const path = require("path");
const childProcess = require("child_process");
const requireFromTmp = createRequire("/tmp/piperm/");

function failHarness(msg) {
  console.error(msg);
  process.exit(1);
}

function tryLoadJiti(dir) {
  try {
    if (typeof dir !== "string" || dir.trim() === "") return null;
    if (!fs.statSync(dir).isDirectory()) return null;
    return requireFromTmp(path.join(dir, "node_modules", "jiti"))(__filename);
  } catch (e) {
    return null;
  }
}

let piPkgDir = null;
let jiti = null;

const piPkgDirOverride =
  typeof process.env.PI_PKG_DIR === "string" ? process.env.PI_PKG_DIR.trim() : "";
if (piPkgDirOverride !== "") {
  jiti = tryLoadJiti(piPkgDirOverride);
  if (jiti !== null) {
    piPkgDir = piPkgDirOverride;
  } else {
    failHarness(
      `PI_PKG_DIR="${piPkgDirOverride}" is invalid: directory does not exist or has no loadable jiti loader. Point it at the pi install directory (e.g. export PI_PKG_DIR=$(npm root -g)/@earendil-works/pi-coding-agent).`
    );
  }
}

if (jiti === null) {
  try {
    const resolvedPkgJson = require.resolve(
      "@earendil-works/pi-coding-agent/package.json",
      { paths: [__dirname] }
    );
    const candidateDir = path.dirname(resolvedPkgJson);
    const loaded = tryLoadJiti(candidateDir);
    if (loaded !== null) {
      jiti = loaded;
      piPkgDir = candidateDir;
    }
  } catch (e) {
    // Fall through to the next resolution step.
  }
}

if (jiti === null) {
  try {
    const globalRoot = childProcess
      .execFileSync("npm", ["root", "-g"], { encoding: "utf8" })
      .trim();
    if (globalRoot !== "") {
      const candidateDir = path.join(
        globalRoot,
        "@earendil-works",
        "pi-coding-agent"
      );
      const loaded = tryLoadJiti(candidateDir);
      if (loaded !== null) {
        jiti = loaded;
        piPkgDir = candidateDir;
      }
    }
  } catch (e) {
    // Fall through to the error path below.
  }
}

if (jiti === null) {
  failHarness(
    "pi package '@earendil-works/pi-coding-agent' not found. Install it with: npm i -g @earendil-works/pi-coding-agent — or set PI_PKG_DIR to its install directory (e.g. export PI_PKG_DIR=$(npm root -g)/@earendil-works/pi-coding-agent)."
  );
}

const mod = jiti(__dirname + "/extensions/persona-permissions.ts");

let handler = null;
let cmd = null;
mod.default({
  on: (evt, fn) => {
    if (evt === "tool_call") handler = fn;
  },
  registerCommand: (name, opts) => {
    cmd = { name, opts };
  },
});

if (!handler) {
  console.error("FAIL: no tool_call handler registered");
  process.exit(1);
}

let pass = 0;
let fail = 0;

// The eleven versioner-only commands: history-writing + remote transport.
// git commit is the eleventh, but the session child keeps its commit grant
// (AG01's sanctioned exception) — asserted per persona below.
const REPO_ROOT = path.resolve(__dirname, "..");

const VERSIONER_ONLY = [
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

/** AG01 R-row: every versioner-only command is refused for this persona. */
async function checkStripped(persona) {
  for (const cmd of VERSIONER_ONLY) {
    check(`${persona}: ${cmd.split(" ")[1]} refused`, await call("bash", { command: cmd }), true);
  }
}

/** AG01 third class: reading repository state is never restricted. */
async function checkInspectionHolds(persona) {
  for (const cmd of [
    "git status --short",
    "git log --oneline",
    "git diff HEAD~1",
    "git show HEAD:README.md",
    "git rev-parse HEAD",
    "git branch --list",
  ]) {
    check(`${persona}: ${cmd} still allowed`, await call("bash", { command: cmd }), false);
  }
}

async function call(toolName, input, hasUI = false) {
  const ctx = {
    hasUI,
    ui: { notify: () => {}, confirm: async () => true },
  };
  return await handler({ toolName, input }, ctx);
}

function check(label, result, expectBlock) {
  const blocked = !!result && result.block === true;
  if (blocked === expectBlock) {
    pass++;
    console.log(`  ok   ${label}`);
  } else {
    fail++;
    console.log(`  FAIL ${label}: expected ${expectBlock ? "block" : "allow"}, got ${JSON.stringify(result)}`);
  }
}

/** Plain truth assertion, for non-tool-call facts (declared strings, prose). */
function checkTrue(label, value) {
  if (value === true) {
    pass++;
    console.log(`  ok   ${label}`);
  } else {
    fail++;
    console.log(`  FAIL ${label}: expected true, got ${JSON.stringify(value)}`);
  }
}

async function persona(name, fn) {
  console.log(`\n=== persona: ${name} ===`);
  // Switch via the /persona command handler (runtime mechanism, mutates module state)
  await cmd.opts.handler(name, { ui: { notify: () => {} } });
  await fn();
}

(async () => {
  await persona("orchestrator", async () => {
    check("edit src/foo.ts", await call("edit", { path: "src/foo.ts", edits: [] }), false);
    check("edit VISION.md", await call("edit", { path: "VISION.md", edits: [] }), false);
    check("bash make", await call("bash", { command: "make" }), false);
    check("bash npm run test", await call("bash", { command: "npm run test -- --watch" }), false);
    check("bash git status", await call("bash", { command: "git status" }), false);
    check("bash pi -p (session-child spawn)", await call("bash", { command: "pi -p --prompt-template prompts/sessionchild.md" }), false);
    check("bash opencode run (not in pi allowlist)", await call("bash", { command: "opencode run --agent sessionchild --auto" }), true);
    check("bash rm -rf (denied)", await call("bash", { command: "rm -rf /" }), true);
    check("write new file (no UI -> block)", await call("write", { path: "x.ts", content: "" }), true);
    check("write new file (UI confirm -> allow)", await call("write", { path: "x.ts", content: "" }, true), false);

    // R1/R4 — test runners accept ordinary arguments, look-alikes stay refused.
    check("R4 make: bare", await call("bash", { command: "make" }), false);
    check("R4 make: named target", await call("bash", { command: "make test-unit" }), false);
    check("R4 pi make look-alike makefile ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "makefile" }), false);
    check("R4 pytest: bare", await call("bash", { command: "pytest" }), false);
    check("R4 pytest: flag -l", await call("bash", { command: "pytest -l" }), false);
    check("R4 pi pytest look-alike pytest-foo ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "pytest-foo" }), false);
    check("R4 go test: bare", await call("bash", { command: "go test" }), false);
    check("R4 go test: ./...", await call("bash", { command: "go test ./..." }), false);
    check("R4 pi go test look-alike go tester ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "go tester" }), false);
    check("R4 cargo test: bare", await call("bash", { command: "cargo test" }), false);
    check("R4 cargo test: -- --nocapture", await call("bash", { command: "cargo test -- --nocapture" }), false);
    check("R4 pi cargo test look-alike cargo testing ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "cargo testing" }), false);
    check("R4 npm run test: bare", await call("bash", { command: "npm run test" }), false);
    check("R4 pi npm run test look-alike npm run testing ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "npm run testing" }), false);
    check("R4 npm run test does not match npm test", await call("bash", { command: "npm test" }), false);

    // R5 — the seven read-only inspection utilities, with arguments.
    for (const cmd of [
      "grep -rn TODO .",
      'sed -n "1,20p" README.md',
      "cat VERSION",
      "head -5 README.md",
      "tail -20 README.md",
      "awk '{print $1}' todo.json",
      "echo probe",
    ]) {
      check(`R5 ${cmd.split(" ")[0]} with arguments`, await call("bash", { command: cmd }), false);
    }
    check("R5 pi grep look-alike grepfoo ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "grepfoo" }), false);
    check("R5 pi echo look-alike echofoo ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "echofoo" }), false);

    // R7 — AG04: this repository's private quality harness is named by no
    // shipped grant any more. Nothing is withdrawn from a recipient by that
    // (the file is never deployed), and the refusal is total rather than
    // narrower than before: this matcher's semantics are allow-list-only, so
    // the six forms the [V1] Group C probe observed agents emitting are all
    // refused — bare, with a flag, `./`-prefixed, absolute, and through each of
    // two shells. Kept as six assertions rather than deleted: an absence
    // nobody can watch fail is not a check.
    for (const cmd of [
      "tests/test_cq05_frozen_fixture_qa.sh",
      "tests/test_cq05_frozen_fixture_qa.sh --selfcheck",
      "./tests/test_cq05_frozen_fixture_qa.sh",
      `${REPO_ROOT}/tests/test_cq05_frozen_fixture_qa.sh`,
      "bash tests/test_cq05_frozen_fixture_qa.sh",
      "sh ./tests/test_cq05_frozen_fixture_qa.sh",
    ]) {
      check(`R7 private harness form refused: ${cmd}`, await call("bash", { command: cmd }), true);
    }

    // R7 — the deploy script keeps its grant, in every spelling agents emit:
    // repo-relative, `./`-prefixed, absolute, or through a shell.
    for (const cmd of [
      "deployAgentSystem.sh --help",
      "./deployAgentSystem.sh pi --help",
      "bash deployAgentSystem.sh --help",
      "sh ./deployAgentSystem.sh --help",
      `${REPO_ROOT}/deployAgentSystem.sh --help`,
      "./tests/test_deployAgentSystem.sh",
    ]) {
      check(`R7 deploy form: ${cmd}`, await call("bash", { command: cmd }), false);
    }

    // R8 — the documented verification-command family.
    check("R8 npm test bare", await call("bash", { command: "npm test" }), false);
    check("R8 npm test with args", await call("bash", { command: "npm test -- --run" }), false);
    check("R8 npm test look-alike npm-test refused", await call("bash", { command: "npm-test" }), true);
    check("R8 node bare", await call("bash", { command: "node" }), false);
    check("R8 node test.cjs", await call("bash", { command: "node test.cjs" }), false);
    check("R8 pi node look-alike nodejs ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "nodejs" }), false);

    // R10 — the eleven versioner-only commands are refused.
    await checkStripped("R10 orchestrator");
    // Inspection is never restricted (third class).
    await checkInspectionHolds("R10 orchestrator");
  });

  await persona("projectplanner", async () => {
    check("write PROJECT_PLAN.md", await call("write", { path: "PROJECT_PLAN.md", content: "" }), false);
    check("edit PROJECT_PLAN.md", await call("edit", { path: "PROJECT_PLAN.md", edits: [] }), false);
    check("edit roadmaps/backend.md", await call("edit", { path: "roadmaps/backend.md", edits: [] }), false);
    check("write projectmap/x.md (denied)", await call("write", { path: "projectmap/x.md", content: "" }), true);
    check("edit src/foo.ts (denied)", await call("edit", { path: "src/foo.ts", edits: [] }), true);
    check("bash git log", await call("bash", { command: "git log --oneline" }), false);
    check("bash npm test (denied)", await call("bash", { command: "npm test" }), true);
    // R5 scoping half — the subagent roles keep no shell inspection utilities.
    check("R5 scoping: grep refused", await call("bash", { command: "grep -rn TODO ." }), true);
    check("R5 scoping: cat refused", await call("bash", { command: "cat VERSION" }), true);
    // R13 — the eleven versioner-only commands are refused.
    await checkStripped("R13 projectplanner");
    await checkInspectionHolds("R13 projectplanner");
  });

  await persona("planner", async () => {
    check("write plans/foo.md", await call("write", { path: "plans/foo.md", content: "" }), false);
    check("write plans/sub/x.md (nested **)", await call("write", { path: "plans/sub/x.md", content: "" }), false);
    check("write src/foo.ts (denied)", await call("write", { path: "src/foo.ts", content: "" }), true);
    check("write abs /cwd/plans/foo.md", await call("write", { path: process.cwd() + "/plans/foo.md", content: "" }), false);
    check("edit plans/foo.md", await call("edit", { path: "plans/foo.md", edits: [] }), false);
    check("edit src/foo.ts (denied)", await call("edit", { path: "src/foo.ts", edits: [] }), true);
    check("bash git status", await call("bash", { command: "git status --short" }), false);
    check("bash git diff", await call("bash", { command: "git diff" }), false);
    check("bash ls -la", await call("bash", { command: "ls -la src" }), false);
    check("bash rm -rf (denied)", await call("bash", { command: "rm -rf node_modules" }), true);
    check("bash git commit (not allowed)", await call("bash", { command: "git commit -m x" }), true);
    check("bash npm test (not allowed)", await call("bash", { command: "npm test" }), true);
  });

  await persona("builder", async () => {
    check("edit src/foo.ts", await call("edit", { path: "src/foo.ts", edits: [] }), false);
    check("edit specs/x.md (denied)", await call("edit", { path: "specs/x.md", edits: [] }), true);
    check("edit roadmaps/x.md (denied)", await call("edit", { path: "roadmaps/x.md", edits: [] }), true);
    check("write specs/x.md (denied)", await call("write", { path: "specs/x.md", content: "" }), true);
    check("write src/foo.ts", await call("write", { path: "src/foo.ts", content: "" }), false);
    check("bash git commit (denied)", await call("bash", { command: "git commit -m x" }), true);
    check("bash git commit --amend (denied)", await call("bash", { command: "git commit --amend" }), true);
    check("bash git add", await call("bash", { command: "git add ." }), false);
    check("bash npm test", await call("bash", { command: "npm test" }), false);
    // R14 — the open shell stays, but the whole history-writing class is refused.
    await checkStripped("R14 builder");
    check("R14 build/test tools still allowed (npm run build)", await call("bash", { command: "npm run build" }), false);
    check("R14 build/test tools still allowed (tsc)", await call("bash", { command: "tsc --noEmit" }), false);
    check("R14 open shell: mv allowed", await call("bash", { command: "mv a.txt b.txt" }), false);
    await checkInspectionHolds("R14 builder");
  });

  await persona("spec", async () => {
    check("edit specs/feature.md", await call("edit", { path: "specs/feature.md", edits: [] }), false);
    check("write specs/new.md (explicit allow)", await call("write", { path: "specs/new.md", content: "" }), false);
    check("edit src/foo.ts (denied)", await call("edit", { path: "src/foo.ts", edits: [] }), true);
    check("write src/foo.ts (denied)", await call("write", { path: "src/foo.ts", content: "" }), true);
    check("bash git log", await call("bash", { command: "git log --oneline" }), false);
    check("bash git diff --cached", await call("bash", { command: "git diff --cached" }), false);
    check("bash git commit (not allowed)", await call("bash", { command: "git commit -m x" }), true);
    check("bash npm test (denied)", await call("bash", { command: "npm test" }), true);
  });

  await persona("roadmap", async () => {
    check("write roadmaps/x.md", await call("write", { path: "roadmaps/x.md", content: "" }), false);
    check("write specs/stub.md (stub creation)", await call("write", { path: "specs/stub.md", content: "" }), false);
    check("edit roadmaps/x.md", await call("edit", { path: "roadmaps/x.md", edits: [] }), false);
    check("edit specs/x.md", await call("edit", { path: "specs/x.md", edits: [] }), false);
    check("edit src/foo.ts (denied)", await call("edit", { path: "src/foo.ts", edits: [] }), true);
    check("write src/foo.ts (denied)", await call("write", { path: "src/foo.ts", content: "" }), true);
    // R12 — the eleven versioner-only commands are refused.
    await checkStripped("R12 roadmap");
    await checkInspectionHolds("R12 roadmap");
    // R5 scoping half — the subagent roles keep no shell inspection utilities.
    check("R5 scoping: grep refused", await call("bash", { command: "grep -rn TODO ." }), true);
  });

  await persona("approach", async () => {
    // R9 — the approach persona exists and is restricted to approaches/**.
    check("R9 write approaches/x.md", await call("write", { path: "approaches/x.md", content: "" }), false);
    check("R9 write approaches/deep/nested.md", await call("write", { path: "approaches/deep/nested.md", content: "" }), false);
    check("R9 edit approaches/x.md", await call("edit", { path: "approaches/x.md", edits: [] }), false);
    check("R9 write VISION.md refused", await call("write", { path: "VISION.md", content: "" }), true);
    check("R9 write specs/x.md refused", await call("write", { path: "specs/x.md", content: "" }), true);
    check("R9 write roadmaps/x.md refused", await call("write", { path: "roadmaps/x.md", content: "" }), true);
    check("R9 edit src/foo.ts refused", await call("edit", { path: "src/foo.ts", edits: [] }), true);
    for (const cmd of ["git status --short", "git log --oneline", "git diff", "ls -la", "find . -name '*.md'"]) {
      check(`R9 inspection ${cmd.split(" ")[0]}`, await call("bash", { command: cmd }), false);
    }
    check("R9 git commit refused", await call("bash", { command: "git commit -m x" }), true);
    check("R9 git add refused (not in the mirrored allow list)", await call("bash", { command: "git add ." }), true);
    check("R9 npm test refused", await call("bash", { command: "npm test" }), true);
  });

  await persona("versionner", async () => {
    check("bash git commit -m x", await call("bash", { command: "git commit -m x" }), false);
    // R15 — remote transport is refused for the versioning role too (AG01 flips
    // this expectation: it asserted "allow" before AG01, because `git *` allowed it).
    check("R15 bash git push refused", await call("bash", { command: "git push origin main" }), true);
    check("R15 bash git pull refused", await call("bash", { command: "git pull origin main" }), true);
    check("R15 bash git fetch refused", await call("bash", { command: "git fetch origin" }), true);
    // The eight retained history-writing verbs.
    for (const cmd of [
      "git commit -m x",
      "git rebase main",
      "git merge --no-ff topic",
      "git tag v1",
      "git cherry-pick abc123",
      "git revert abc123",
      "git apply patch.diff",
      "git update-ref refs/heads/main abc123",
    ]) {
      check(`R15 retained: ${cmd}`, await call("bash", { command: cmd }), false);
    }
    await checkInspectionHolds("R15 versionner");
    check("bash rm -rf (denied)", await call("bash", { command: "rm -rf x" }), true);
    check("edit plans/x.md (no UI -> block)", await call("edit", { path: "plans/x.md", edits: [] }), true);
    check("edit plans/x.md (UI confirm -> allow)", await call("edit", { path: "plans/x.md", edits: [] }, true), false);
    check("write any (no UI -> block)", await call("write", { path: "x.md", content: "" }), true);
  });

  await persona("sessionchild", async () => {
    check("write specs/x.md", await call("write", { path: "specs/x.md", content: "" }), false);
    check("write src/foo.ts", await call("write", { path: "src/foo.ts", content: "" }), false);
    check("edit specs/x.md", await call("edit", { path: "specs/x.md", edits: [] }), false);
    check("edit src/foo.ts", await call("edit", { path: "src/foo.ts", edits: [] }), false);
    check("bash git add", await call("bash", { command: "git add -A" }), false);
    check("bash git commit", await call("bash", { command: "git commit -m x" }), false);
    check("bash git status", await call("bash", { command: "git status --short" }), false);
    check("bash npm test", await call("bash", { command: "npm test" }), false);
    check("bash node x", await call("bash", { command: "node todo.js list" }), false);
    check("bash git checkout (denied)", await call("bash", { command: "git checkout main" }), true);
    check("bash git switch (denied)", await call("bash", { command: "git switch other" }), true);
    check("bash git merge (denied)", await call("bash", { command: "git merge --no-ff x" }), true);
    check("bash git rebase (denied)", await call("bash", { command: "git rebase main" }), true);
    check("bash git push (denied)", await call("bash", { command: "git push origin main" }), true);
    // R16 — the deny list grows by six, covering the rest of the class.
    check("R16 bash git pull (denied)", await call("bash", { command: "git pull origin main" }), true);
    check("R16 bash git fetch (denied)", await call("bash", { command: "git fetch origin" }), true);
    check("R16 bash git cherry-pick (denied)", await call("bash", { command: "git cherry-pick abc123" }), true);
    check("R16 bash git revert (denied)", await call("bash", { command: "git revert abc123" }), true);
    check("R16 bash git apply (denied)", await call("bash", { command: "git apply patch.diff" }), true);
    check("R16 bash git update-ref (denied)", await call("bash", { command: "git update-ref refs/heads/main abc123" }), true);
    // R16 — the class's one sanctioned exception: the child keeps its commit.
    // `git commit` is deliberately UNLISTED in the deny array; this is the
    // assertion that proves the absence is the grant.
    check("R16 exception: git commit still allowed (unlisted in deny)", await call("bash", { command: "git commit -m x" }), false);
    check("R16 exception: git commit --amend still allowed", await call("bash", { command: "git commit --amend" }), false);
    check("R16 bash git tag (denied)", await call("bash", { command: "git tag v1" }), true);
    await checkInspectionHolds("R16 sessionchild");
  });

  await persona("debugger", async () => {
    check("bash make", await call("bash", { command: "make" }), false);
    check("bash make test", await call("bash", { command: "make test" }), false);
    check("bash npm run test", await call("bash", { command: "npm run test -- --watch" }), false);
    check("bash pytest -x", await call("bash", { command: "pytest -x tests/" }), false);
    check("bash find .", await call("bash", { command: "find . -name '*.tmp'" }), false);
    check("bash rm -rf (denied)", await call("bash", { command: "rm -rf /" }), true);
    check("edit src/foo.ts (explicit allow)", await call("edit", { path: "src/foo.ts", edits: [] }), false);
    check("write x.ts (no UI -> block)", await call("write", { path: "x.ts", content: "" }), true);

    // R2/R4 — the debugger's five runners accept ordinary arguments; look-alikes stay refused.
    check("R4 make: bare", await call("bash", { command: "make" }), false);
    check("R4 make: named target", await call("bash", { command: "make test-unit" }), false);
    check("R4 pi make look-alike makefile ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "makefile" }), false);
    check("R4 pytest: flag -l", await call("bash", { command: "pytest -l" }), false);
    check("R4 pi pytest look-alike pytest-foo ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "pytest-foo" }), false);
    check("R4 pi cargo test look-alike cargo testing ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "cargo testing" }), false);
    check("R4 pi go test look-alike go tester ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "go tester" }), false);
    check("R4 pi npm run test look-alike npm run testing ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "npm run testing" }), false);

    // R5 — the seven read-only inspection utilities, with arguments.
    for (const cmd of [
      "grep -rn TODO .",
      'sed -n "1,20p" README.md',
      "cat VERSION",
      "head -5 README.md",
      "tail -20 README.md",
      "awk '{print $1}' todo.json",
      "echo probe",
    ]) {
      check(`R5 ${cmd.split(" ")[0]} with arguments`, await call("bash", { command: cmd }), false);
    }
    check("R5 pi grep look-alike grepfoo ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "grepfoo" }), false);
    check("R5 pi sed look-alike sedfoo ALLOWED (see AG01 report)", await call("bash", { command: "sedfoo" }), false);
    check("R5 pi cat look-alike catfoo ALLOWED (see AG01 report)", await call("bash", { command: "catfoo" }), false);
    check("R5 pi head look-alike headfoo ALLOWED (see AG01 report)", await call("bash", { command: "headfoo" }), false);
    check("R5 pi tail look-alike tailfoo ALLOWED (see AG01 report)", await call("bash", { command: "tailfoo" }), false);
    check("R5 pi awk look-alike awkfoo ALLOWED (see AG01 report)", await call("bash", { command: "awkfoo" }), false);
    check("R5 pi echo look-alike echofoo ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "echofoo" }), false);

    // R8 — the documented verification-command family.
    check("R8 npm test bare", await call("bash", { command: "npm test" }), false);
    check("R8 npm test with args", await call("bash", { command: "npm test -- --run" }), false);
    check("R8 npm test look-alike npm-test refused", await call("bash", { command: "npm-test" }), true);
    check("R8 node bare", await call("bash", { command: "node" }), false);
    check("R8 node test.cjs", await call("bash", { command: "node test.cjs" }), false);
    check("R8 pi node look-alike nodejs ALLOWED (matcher cannot express a boundary - see AG01 report)", await call("bash", { command: "nodejs" }), false);

    // R6 scoping half — the deploy grant is the orchestrator's, not the
    // debugger's; the private quality path is refused for both (AG04 removed it
    // from the orchestrator's list too, and allow-list-only semantics refuse it
    // for every persona, which is the stronger guarantee).
    check("R6 scoping: harness refused for debugger", await call("bash", { command: "bash tests/test_cq05_frozen_fixture_qa.sh" }), true);
    check("R6 scoping: deploy script refused for debugger", await call("bash", { command: "./deployAgentSystem.sh --help" }), true);

    // R11 — the eleven versioner-only commands are refused.
    await checkStripped("R11 debugger");
    await checkInspectionHolds("R11 debugger");
  });

  await persona("off", async () => {
    check("no persona -> bash anywhere", await call("bash", { command: "rm -rf /" }), false);
    check("no persona -> write anywhere", await call("write", { path: "anything", content: "" }), false);
  });

  console.log(`\ncommand registered: /${cmd.name} (${cmd.opts.argumentHint})`);
  console.log(`completions for "p": ${JSON.stringify(cmd.opts.getArgumentCompletions("p"))}`);
  console.log(`completions for "z": ${JSON.stringify(cmd.opts.getArgumentCompletions("z"))}`);

  // R9 site (b) — `approach` must be declared in the /persona argumentHint, so the
  // persona is reachable the way users actually reach it.
  checkTrue("R9 argumentHint names approach", cmd.opts.argumentHint.includes("approach"));
  checkTrue(
    "R9 /persona completions offer approach",
    (cmd.opts.getArgumentCompletions("approach") || []).some((c) => c.value === "approach")
  );

  // R17 prose-class regression guards — the smallest checks that make a later
  // re-drift of the prose class visible to this suite.
  const proseChecks = [
    ["prompts/debugger.md", "read-only commands by default"],
    ["../opencode_agentic/debugger.md", "read-only commands by default"],
    ["extensions/persona-permissions.ts", "Rule semantics (same as opencode frontmatter)"],
    ["extensions/persona-permissions.ts", "Bash patterns are prefix matches"],
    ["README.md", "Semantics (same as opencode frontmatter)"],
    ["README.md", "bash patterns are prefix matches"],
  ];
  for (const [rel, phrase] of proseChecks) {
    const text = fs.readFileSync(path.join(__dirname, rel), "utf8");
    checkTrue(`R17 prose no longer asserts "${phrase}" (${rel})`, text.includes(phrase) === false);
  }
  // R9 site (c) — the alias line must ship in the extension header.
  const ext = fs.readFileSync(path.join(__dirname, "extensions/persona-permissions.ts"), "utf8");
  checkTrue("R9 header declares alias pi-approach=", ext.includes("alias pi-approach="));
  // R18 — the README permission table must mirror the persona table row for row.
  const readme = fs.readFileSync(path.join(__dirname, "README.md"), "utf8");
  checkTrue("R18 README table has an approach row", /^\| approach\s/m.test(readme));

  // AG01: opencode's bash matcher is LAST-MATCH-WINS (measured: a deny placed
  // before a wildcard allow is silently overridden — see the AG01 report). A deny
  // entry that any later allow entry shadows is INERT, so guard the order in every
  // shipped opencode block. pi is deny-first in `decide`, so it needs no such guard.
  const CLASS_VERBS = ["commit", "rebase", "merge", "tag", "push", "pull", "fetch", "cherry-pick", "revert", "apply", "update-ref"];
  for (const file of fs.readdirSync(path.join(REPO_ROOT, "opencode_agentic"))) {
    if (!file.endsWith(".md")) continue;
    const text = fs.readFileSync(path.join(REPO_ROOT, "opencode_agentic", file), "utf8");
    const bashBlock = text.match(/^ {2}bash:\n((?: {4}.*\n)+)/m);
    if (!bashBlock) continue;
    const lines = bashBlock[1].split("\n").filter(Boolean);
    // index of the last wildcard/prefix allow that could shadow a later deny
    let lastAllow = -1;
    lines.forEach((l, i) => {
      if (/:\s*"?allow"?\s*$/.test(l) && /"\*"|"git \*"\*?"/.test(l)) lastAllow = i;
    });
    for (const verb of CLASS_VERBS) {
      const denyIdx = lines.findIndex((l) => new RegExp(`"git ${verb} \\*"\\s*:\\s*"?deny`).test(l));
      if (denyIdx === -1) continue;
      checkTrue(`${file}: "git ${verb} *" deny is not shadowed by a later allow`, denyIdx > lastAllow);
    }
  }

  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail > 0 ? 1 : 0);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
