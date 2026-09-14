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
  });

  await persona("projectplanner", async () => {
    check("write PROJECT_PLAN.md", await call("write", { path: "PROJECT_PLAN.md", content: "" }), false);
    check("edit PROJECT_PLAN.md", await call("edit", { path: "PROJECT_PLAN.md", edits: [] }), false);
    check("edit roadmaps/backend.md", await call("edit", { path: "roadmaps/backend.md", edits: [] }), false);
    check("write projectmap/x.md (denied)", await call("write", { path: "projectmap/x.md", content: "" }), true);
    check("edit src/foo.ts (denied)", await call("edit", { path: "src/foo.ts", edits: [] }), true);
    check("bash git log", await call("bash", { command: "git log --oneline" }), false);
    check("bash npm test (denied)", await call("bash", { command: "npm test" }), true);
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
  });

  await persona("versionner", async () => {
    check("bash git commit -m x", await call("bash", { command: "git commit -m x" }), false);
    check("bash git push", await call("bash", { command: "git push origin main" }), false);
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
  });

  await persona("off", async () => {
    check("no persona -> bash anywhere", await call("bash", { command: "rm -rf /" }), false);
    check("no persona -> write anywhere", await call("write", { path: "anything", content: "" }), false);
  });

  console.log(`\ncommand registered: /${cmd.name} (${cmd.opts.argumentHint})`);
  console.log(`completions for "p": ${JSON.stringify(cmd.opts.getArgumentCompletions("p"))}`);
  console.log(`completions for "z": ${JSON.stringify(cmd.opts.getArgumentCompletions("z"))}`);

  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail > 0 ? 1 : 0);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
