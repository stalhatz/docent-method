#!/usr/bin/env node
// AG11 — unit test for the QA tools plugin (opencode_v2_plugin/tools.js).
//
// Why this file exists: the V2 bridge reaches the provisioned `qa-verifier`
// wrapper and the `qa-restore` helper through two typed plugin tools instead
// of two shell grants. The runtime itself cannot run here, so this suite drives
// the tool adapters directly against faithful bash stubs of the two provisioned
// programs, prepended to PATH. What is exercised is the adapter's side of the
// contract: the permission assertion first, argv construction as data (never a
// shell), the report/classified/unavailable outcome discriminators with the full
// structured field family, streamed session/fact observation, abort forwarding,
// the session identifier parsed from the wrapper's stderr, and the guards that
// stop a direct call before any program runs.
//
// Standalone by design: it is wired into no other harness (the AG10 precedent).
// It imports opencode_v2_plugin/tools.js dynamically, which is why tools.js is
// plain ESM importing only Node built-ins — no runtime SDK is needed here.
//
// The negative proofs at the end keep the checks honest: a scratch copy of the
// tool with `shell: true` must be seen to let a metacharacter reach the shell,
// and a static scan pins that the shipped tool never composes a shell command,
// never reimplements the pin guard/profile/deny-list, and never copies trees.
//
// Usage: node tests/test_ag11_qa_tools_plugin.cjs
// Exit: 0 if every case passes, 1 otherwise.

"use strict";

const fs = require("fs");
const os = require("os");
const path = require("path");
const { execFileSync } = require("child_process");
const { pathToFileURL } = require("url");

const REPO_ROOT = path.resolve(__dirname, "..");
const TOOLS_PATH = path.join(REPO_ROOT, "opencode_v2_plugin", "tools.js");

const VERIFIER_SCHEMA = {
  type: "object",
  properties: {
    request: {
      type: "string",
      minLength: 1,
      description: "The bounded numbered list plus the single line 'this is a QA session'.",
    },
    resume: {
      type: "string",
      description: "The verifier session identifier returned by an earlier call in this delegation.",
    },
    project: {
      type: "string",
      description: "The folder under review; defaults to the session working directory.",
    },
  },
  required: ["request"],
  additionalProperties: false,
};

const RESTORE_SCHEMA = {
  type: "object",
  properties: {
    command: { type: "string", enum: ["snapshot", "compare", "restore", "cleanup"] },
    project: {
      type: "string",
      description: "The project folder; required for snapshot, compare and restore.",
    },
    snapshot: {
      type: "string",
      minLength: 1,
      description: "The snapshot directory outside the project.",
    },
  },
  required: ["command", "snapshot"],
  additionalProperties: false,
};

const PASS = { n: 0 };
const FAIL = { n: 0, labels: [] };

function check(label, cond, detail) {
  if (cond) {
    PASS.n++;
    console.log(`PASS: ${label}`);
  } else {
    FAIL.n++;
    FAIL.labels.push(label);
    console.log(`FAIL: ${label}${detail === undefined ? "" : ` — ${detail}`}`);
  }
}

function same(a, b) {
  return JSON.stringify(a) === JSON.stringify(b);
}

// ---------------------------------------------------------------------------
// Stubs. Faithful to the provisioned programs' observable contract: the
// verifier accepts --project/--resume/-- and the request as data, prints a
// detailed finding grounded in an observation (never a verdict) on stdout and
// the session id on stderr; the restore helper performs the four operations
// over a throwaway project and snapshot and can be made to report an
// incomplete cleanup. Each stub records its argv NUL-separated for the test.
// ---------------------------------------------------------------------------

const VERIFIER_STUB = `#!/usr/bin/env bash
set -u
LOG="\${QA_STUB_LOG:?}"
: > "$LOG"
printf '%s\\0' "$@" >> "$LOG"
project=""
resume=""
request=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project)
      project="\${2:-}"
      shift 2
      ;;
    --resume)
      resume="\${2:-}"
      shift 2
      ;;
    --)
      shift
      request="\${1:-}"
      shift
      if [[ $# -gt 0 ]]; then
        echo "qa-verifier: unexpected trailing arguments" >&2
        exit 2
      fi
      ;;
    *)
      echo "qa-verifier: unknown argument: $1" >&2
      exit 2
      ;;
  esac
done
if [[ -z "$request" ]]; then
  echo "qa-verifier: empty request" >&2
  exit 2
fi
MODE="\${QA_STUB_MODE:-ok}"
case "$MODE" in
  fail)
    echo "qa-verifier: pin guard refused the run: approvals bypass not permitted" >&2
    exit 7
    ;;
  exit127)
    echo "qa-verifier: verifier backend not on PATH" >&2
    exit 127
    ;;
  exit3)
    echo "qa-verifier: approvals.mode is not pinned - refusing to run" >&2
    exit 3
    ;;
  exit2)
    echo "qa-verifier: empty request" >&2
    exit 2
    ;;
  exit2-profile)
    echo "qa-verifier: profile config missing" >&2
    exit 2
    ;;
  hang-session-partial)
    printf 'session_id: local-stub-hang\n' >&2
    echo "partial finding line 1"
    echo "partial finding line 2"
    trap 'echo "qa_verifier_class: signalled" >&2; echo "qa_verifier_signal: SIGTERM" >&2; echo "qa_verifier_elapsed_s: 1" >&2; exit 71' TERM
    while true; do sleep 5 >/dev/null 2>&1 & wait $!; done
    ;;
  hang-session-partial-notrap)
    printf 'session_id: local-stub-hang\n' >&2
    echo "partial finding line 1"
    echo "partial finding line 2"
    while true; do sleep 5 >/dev/null 2>&1 & wait $!; done
    ;;
  fact-no-progress)
    echo "partial finding before stall"
    echo "qa_verifier_class: no-progress-terminated" >&2
    echo "qa_verifier_evidence_age_s: 901" >&2
    echo "qa_verifier_elapsed_s: 905" >&2
    exit 70
    ;;
  big-partial)
    python3 -c 'import sys; sys.stdout.write("x" * 17000000); sys.stdout.flush()'
    echo "qa_verifier_class: no-progress-terminated" >&2
    echo "qa_verifier_evidence_age_s: 901" >&2
    echo "qa_verifier_elapsed_s: 905" >&2
    echo "session_id: local-stub-big" >&2
    exit 70
    ;;
  fact-dead-session)
    echo "qa_verifier_class: dead-session" >&2
    echo "qa_verifier_elapsed_s: 2" >&2
    exit 74
    ;;
  fact-unreachable)
    echo "qa_verifier_class: backend-unreachable" >&2
    echo "qa_verifier_elapsed_s: 2" >&2
    exit 72
    ;;
  fact-restarting)
    echo "qa_verifier_class: backend-restarting-or-draining" >&2
    echo "qa_verifier_elapsed_s: 2" >&2
    exit 73
    ;;
  long-activity)
    printf 'session_id: local-stub-long\n' >&2
    for i in 1 2 3 4 5 6; do
      echo "long activity line $i"
      sleep 0.5
    done
    echo "Detailed finding 1: long activity completed."
    exit 0
    ;;
esac
sid="local-stub-0001"
if [[ -n "$resume" ]]; then
  sid="$resume"
fi
echo "Detailed finding 1: read the live endpoint at localhost:9090 and observed status healthy."
echo "Detailed finding 2: the configured port 9090 differs from the declared 8080."
echo "Request received with \${#request} characters; project=\${project:-default}."
printf 'session_id: %s\\n' "$sid" >&2
env | grep -E '^(QA_VERIFIER|QA_STUB_)' >> "$LOG" || true
exit 0
`;

const RESTORE_STUB = `#!/usr/bin/env bash
set -u
LOG="\${QA_STUB_LOG:?}"
: > "$LOG"
printf '%s\\0' "$@" >> "$LOG"
cmd="\${1:-}"
shift || true
case "$cmd" in
  snapshot)
    project="\${1:-}"
    snapshot="\${2:-}"
    if [[ -z "$project" || -z "$snapshot" ]]; then
      echo "usage: qa-restore snapshot <project> <snapshot>" >&2
      exit 2
    fi
    mkdir -p "$snapshot/tree"
    cp -a "$project/." "$snapshot/tree/"
    echo "snapshot: captured $project into $snapshot"
    ;;
  compare)
    project="\${1:-}"
    snapshot="\${2:-}"
    if [[ -z "$project" || -z "$snapshot" ]]; then
      echo "usage: qa-restore compare <project> <snapshot>" >&2
      exit 2
    fi
    if diff -r "$snapshot/tree" "$project" > "$snapshot/report.txt" 2>&1; then
      echo "compare: no differences"
    else
      echo "compare: differences found"
      sed 's/^/  /' "$snapshot/report.txt"
    fi
    ;;
  restore)
    project="\${1:-}"
    snapshot="\${2:-}"
    if [[ -z "$project" || -z "$snapshot" ]]; then
      echo "usage: qa-restore restore <project> <snapshot>" >&2
      exit 2
    fi
    rm -rf "$project"
    mkdir -p "$project"
    cp -a "$snapshot/tree/." "$project/"
    echo "restore: returned $project to the captured baseline"
    ;;
  cleanup)
    snapshot="\${1:-}"
    if [[ -z "$snapshot" ]]; then
      echo "usage: qa-restore cleanup <snapshot>" >&2
      exit 2
    fi
    rm -rf "$snapshot"
    echo "cleanup: removed $snapshot"
    ;;
  *)
    echo "usage: qa-restore {snapshot|compare|restore|cleanup} ..." >&2
    exit 2
    ;;
esac
mode="\${QA_STUB_MODE:-ok}"
case "$mode" in
  incomplete)
    echo "outstanding: modified file in the project was not reverted"
    echo "project-state cleanup incomplete"
    exit 1
    ;;
  named-zero)
    echo "project-state cleanup incomplete"
    exit 0
    ;;
esac
exit 0
`;

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

const CONTEXT = {
  sessionID: "ses_ag11_test_1",
  agent: "qa",
  messageID: "msg_ag11_test_1",
  id: "call_ag11_test_1",
  signal: undefined,
  progress: undefined,
};

function makeFakeAbortSignal() {
  const listeners = new Set();
  return {
    aborted: false,
    addEventListener(type, fn) {
      if (type === "abort" && typeof fn === "function") listeners.add(fn);
    },
    removeEventListener(type, fn) {
      listeners.delete(fn);
    },
    fire() {
      this.aborted = true;
      for (const fn of [...listeners]) fn();
    },
  };
}

function backendBatteryHits(text) {
  const tokens = ["hermes", ".hermes", "gateway_state", "state.db", "agent.log", "gateway.pid", "setsid"];
  return tokens.filter((token) => text.includes(token));
}

// Test-harness-only outer guard: bounds a hung case so the suite reports a
// failure instead of hanging. This is never a product ceiling.
async function settleWithHarnessGuard(promise) {
  let timer = null;
  const guard = new Promise((_, reject) => {
    timer = setTimeout(() => reject(new Error("harness-only outer guard fired")), 10000);
  });
  try {
    return await Promise.race([promise, guard]);
  } finally {
    clearTimeout(timer);
  }
}

async function waitForStubRunning() {
  for (let i = 0; i < 200; i++) {
    if (fs.existsSync(LOG)) return true;
    await new Promise((resolve) => setTimeout(resolve, 25));
  }
  return false;
}

let WORK;
let STUB_DIR;
let SESSION_DIR;
let PROJECT;
let SNAP;
let LOG;
let ORIGINAL_PATH;
let NEUTRAL_PATH;
let mod;

/** The executable a program name resolves to on the ambient PATH, or null. */
function findOnPath(program, pathValue) {
  for (const dir of (pathValue === undefined ? ORIGINAL_PATH || "" : pathValue).split(":")) {
    if (!dir) continue;
    const candidate = path.join(dir, program);
    try {
      fs.accessSync(candidate, fs.constants.X_OK);
      return candidate;
    } catch {
      // not here
    }
  }
  return null;
}

function realDir(dir) {
  try {
    return fs.realpathSync(dir);
  } catch {
    return path.resolve(dir);
  }
}

function makeCtx(opts = {}) {
  const calls = [];
  const ctx = {
    location: { directory: SESSION_DIR },
    permission: {
      assert: async (req) => {
        calls.push({ kind: "assert", req });
        if (opts.deny) throw new Error(`permission denied: ${req.action}`);
      },
    },
    session: {
      get: async (arg) => {
        calls.push({ kind: "session", arg });
        return { location: { directory: SESSION_DIR } };
      },
    },
    calls,
  };
  return ctx;
}

function clearLog() {
  fs.rmSync(LOG, { force: true });
}

function argvOfLastCall() {
  if (!fs.existsSync(LOG)) return null;
  const raw = fs.readFileSync(LOG, "utf8");
  return raw.split("\0").slice(0, -1);
}

function firstLine(text) {
  const idx = text.indexOf("\n");
  return idx === -1 ? text : text.slice(0, idx);
}

function remainder(text) {
  const idx = text.indexOf("\n");
  return idx === -1 ? "" : text.slice(idx + 1);
}

function payloadOf(result) {
  return result.content.map((part) => part.text).join("");
}

function writeFixture() {
  WORK = fs.mkdtempSync(path.join(os.tmpdir(), "ag11-qa-tools-"));
  STUB_DIR = path.join(WORK, "bin");
  SESSION_DIR = path.join(WORK, "session");
  PROJECT = path.join(WORK, "project");
  SNAP = path.join(WORK, "snapshots", "s1");
  LOG = path.join(WORK, "argv.log");

  fs.mkdirSync(STUB_DIR, { recursive: true });
  fs.mkdirSync(SESSION_DIR, { recursive: true });
  fs.mkdirSync(PROJECT, { recursive: true });
  fs.writeFileSync(path.join(PROJECT, "notes.txt"), "baseline content\n");

  const verifier = path.join(STUB_DIR, "qa-verifier");
  const restore = path.join(STUB_DIR, "qa-restore");
  fs.writeFileSync(verifier, VERIFIER_STUB, { mode: 0o755 });
  fs.writeFileSync(restore, RESTORE_STUB, { mode: 0o755 });

  ORIGINAL_PATH = process.env.PATH || "";
  // The ambient PATH may carry the machine's really-provisioned qa-verifier and
  // qa-restore. This suite must drive its stubs only, never those programs, so
  // every invocation uses a PATH with the stub directory first and the real
  // tools' directories removed; the "missing program" cases use NEUTRAL_PATH.
  const excluded = new Set(
    [findOnPath("qa-verifier"), findOnPath("qa-restore")]
      .filter(Boolean)
      .map((p) => realDir(path.dirname(p)))
  );
  NEUTRAL_PATH = ORIGINAL_PATH
    .split(":")
    .filter((dir) => dir && !excluded.has(realDir(dir)))
    .join(":");
  if (findOnPath("qa-verifier", NEUTRAL_PATH) || findOnPath("qa-restore", NEUTRAL_PATH)) {
    // Belt and braces: a duplicate entry survived the filter, so fall back to
    // the system directories, which never carry the provisioned tools.
    NEUTRAL_PATH = "/usr/local/bin:/usr/bin:/bin";
  }

  process.env.PATH = `${STUB_DIR}:${NEUTRAL_PATH}`;
  process.env.QA_STUB_LOG = LOG;
  delete process.env.QA_STUB_MODE;
}

function resetProject() {
  fs.rmSync(PROJECT, { recursive: true, force: true });
  fs.mkdirSync(PROJECT, { recursive: true });
  fs.writeFileSync(path.join(PROJECT, "notes.txt"), "baseline content\n");
}

async function main() {
  console.log("AG11 — QA tools plugin unit test");
  console.log(`repo: ${REPO_ROOT}`);
  console.log("");

  writeFixture();
  try {
    mod = await import(pathToFileURL(TOOLS_PATH).href);
    await runCases();
    await negativeProofs();
  } finally {
    process.env.PATH = ORIGINAL_PATH;
    delete process.env.QA_STUB_LOG;
    delete process.env.QA_STUB_MODE;
    delete process.env.QA_VERIFIER_TEST_SEAM;
    delete process.env.QA_VERIFIER_WATCHDOG_TEST;
    fs.rmSync(WORK, { recursive: true, force: true });
  }

  console.log("");
  console.log(`summary: ${PASS.n} passed, ${FAIL.n} failed`);
  if (FAIL.n > 0) {
    console.log("failed cases:");
    for (const label of FAIL.labels) console.log(`  - ${label}`);
    process.exit(1);
  }
}

async function runCases() {
  // -------------------------------------------------------------------------
  // Registration — exactly two tools with the pinned schemas.
  // -------------------------------------------------------------------------
  check("exports: registerQaTools, makeQaVerifierTool, makeQaRestoreTool, parseSessionId",
    typeof mod.registerQaTools === "function"
    && typeof mod.makeQaVerifierTool === "function"
    && typeof mod.makeQaRestoreTool === "function"
    && typeof mod.parseSessionId === "function");

  const editor = {
    tools: [],
    add(tool) {
      this.tools.push(tool);
    },
  };
  mod.registerQaTools(editor, makeCtx());
  check("registration: exactly two tools registered", editor.tools.length === 2, String(editor.tools.length));
  check("registration: tool names are qa_verifier and qa_restore",
    same(editor.tools.map((t) => t.name), ["qa_verifier", "qa_restore"]));

  const verifierTool = editor.tools[0];
  const restoreTool = editor.tools[1];
  check("registration: qa_verifier schema is the pinned JSON schema",
    same(verifierTool.input, VERIFIER_SCHEMA), JSON.stringify(verifierTool.input));
  check("registration: qa_restore schema is the pinned JSON schema",
    same(restoreTool.input, RESTORE_SCHEMA), JSON.stringify(restoreTool.input));
  check("registration: both tools carry a description and an execute function",
    typeof verifierTool.description === "string" && verifierTool.description.length > 0
    && typeof restoreTool.description === "string" && restoreTool.description.length > 0
    && typeof verifierTool.execute === "function"
    && typeof restoreTool.execute === "function");
  const EXPECTED_VERIFIER_DESCRIPTION = "Invoke the provisioned qa-verifier wrapper with the bridge's request as data. Returns the verifier's report, or a named classified outcome — unavailable only for a genuinely absent verifier, otherwise the specific class (pin-refused, usage-config-missing, backend-unreachable, backend-restarting-or-draining, no-progress-terminated, dead-session, signalled, transport-failed) — with labelled partial output where present and the verifier session identifier when the transport reported one, for bridge-side resume within the same delegation.";
  check("registration: qa_verifier description is the pinned classified-outcome string",
    verifierTool.description === EXPECTED_VERIFIER_DESCRIPTION, verifierTool.description);
  check("registration: qa_verifier description names the classified contract",
    verifierTool.description.includes("named classified outcome")
    && verifierTool.description.includes("pin-refused")
    && !verifierTool.description.includes("separates a report from an unavailable transport"));

  // -------------------------------------------------------------------------
  // Permission assertion first; a denial propagates untouched and no program
  // runs. The assertion is the first await in the executor.
  // -------------------------------------------------------------------------
  const denyCtx = makeCtx({ deny: true });
  const deniedVerifier = mod.makeQaVerifierTool(denyCtx);
  const deniedRestore = mod.makeQaRestoreTool(denyCtx);

  clearLog();
  let denial = null;
  try {
    await deniedVerifier.execute({ request: "1. probe\nthis is a QA session" }, CONTEXT);
  } catch (err) {
    denial = err;
  }
  check("permission: a denied qa_verifier call rejects", denial !== null);
  check("permission: the denial message propagates unchanged",
    denial !== null && /permission denied: qa_verifier/.test(denial.message));
  check("permission: the assertion is the first thing the executor does",
    denyCtx.calls.length === 1 && denyCtx.calls[0].kind === "assert");
  check("permission: a denied call never invokes qa-verifier", !fs.existsSync(LOG));
  check("permission: the assertion carries the caller's session, agent and source",
    denyCtx.calls.length > 0
    && denyCtx.calls[0].req.sessionID === CONTEXT.sessionID
    && denyCtx.calls[0].req.agent === CONTEXT.agent
    && same(denyCtx.calls[0].req.source, { type: "tool", messageID: CONTEXT.messageID, id: CONTEXT.id }));
  check("permission: qa_verifier asserts its own action over all resources",
    denyCtx.calls.length > 0
    && denyCtx.calls[0].req.action === "qa_verifier"
    && same(denyCtx.calls[0].req.resources, ["*"]));
  check("permission: no save entry is passed to the assertion",
    denyCtx.calls.length > 0 && denyCtx.calls[0].req.save === undefined);

  denial = null;
  try {
    await deniedRestore.execute({ command: "cleanup", snapshot: SNAP }, CONTEXT);
  } catch (err) {
    denial = err;
  }
  check("permission: a denied qa_restore call rejects with the propagated denial",
    denial !== null && /permission denied: qa_restore/.test(denial.message));
  check("permission: a denied qa_restore call never invokes qa-restore", !fs.existsSync(LOG));

  // With permission granted, the assertion still comes before project lookup.
  const allowCtx = makeCtx();
  const verifier = mod.makeQaVerifierTool(allowCtx);
  const restore = mod.makeQaRestoreTool(allowCtx);
  clearLog();
  await verifier.execute({ request: "1. probe\nthis is a QA session" }, CONTEXT);
  check("permission: on an allowed call the assertion runs before the session lookup",
    allowCtx.calls.length >= 2
    && allowCtx.calls[0].kind === "assert"
    && allowCtx.calls[1].kind === "session");

  // -------------------------------------------------------------------------
  // Shell punctuation arrives as one argv element, never interpreted.
  // -------------------------------------------------------------------------
  const sentinel = path.join(WORK, "sentinel");
  const sentinel2 = path.join(WORK, "sentinel2");
  const metacharRequest = [
    `1. touch ${sentinel} with $(touch ${sentinel})`,
    `2. run \`touch ${sentinel2}\` and then: echo ok; rm -rf ${path.join(WORK, "nothing")} | cat > ${path.join(WORK, "redirect")}`,
    "3. finish",
    "this is a QA session",
  ].join("\n");
  clearLog();
  const metaResult = await verifier.execute({ request: metacharRequest, project: PROJECT }, CONTEXT);
  const metaArgv = argvOfLastCall() || [];
  check("data: the request arrives as exactly one argv element", metaArgv[metaArgv.length - 1] === metacharRequest);
  check("data: the project arrives as data beside it",
    same(metaArgv.slice(0, metaArgv.length - 1), ["--project", PROJECT, "--"]));
  check("data: no shell sentinel is created by the request", !fs.existsSync(sentinel));
  check("data: no second shell sentinel is created by the request", !fs.existsSync(sentinel2));
  check("data: the verbatim-length line proves the bytes reached the program",
    payloadOf(metaResult).includes(`Request received with ${metacharRequest.length} characters`));

  // -------------------------------------------------------------------------
  // Report payload, session id, and resume.
  // -------------------------------------------------------------------------
  const reportArgv = ["--project", PROJECT, "--", "1. probe\nthis is a QA session"];
  clearLog();
  const reportResult = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
  const reference = execFileSync(path.join(STUB_DIR, "qa-verifier"), reportArgv, {
    encoding: "utf8",
    stdio: ["ignore", "pipe", "ignore"],
  });
  const reportText = payloadOf(reportResult);
  const reportMeta = JSON.parse(firstLine(reportText));
  check("report: outcome is report", reportMeta.outcome === "report");
  check("report: class is report", reportMeta.class === "report");
  check("report: full field family present on report",
    reportMeta.exit_code === 0 && reportMeta.signal === null
    && Number.isInteger(reportMeta.elapsed_ms) && reportMeta.elapsed_ms >= 0
    && reportMeta.partial === false && reportMeta.truncated === false
    && reportMeta.evidence_age_s === null,
    JSON.stringify(reportMeta));
  check("report: the report text equals the program's stdout exactly", remainder(reportText) === reference);
  check("report: the session id is returned in structured form", reportMeta.session_id === "local-stub-0001");
  check("report: a detailed finding is carried, not a verdict",
    remainder(reportText).includes("Detailed finding 1") && remainder(reportText).includes("Detailed finding 2"));

  clearLog();
  const resumeResult = await verifier.execute(
    { request: "1. probe again\nthis is a QA session", resume: "local-stub-0002", project: PROJECT },
    CONTEXT
  );
  const resumeArgv = argvOfLastCall() || [];
  check("resume: the previous session id is passed back to the program",
    same(resumeArgv, ["--project", PROJECT, "--resume", "local-stub-0002", "--", "1. probe again\nthis is a QA session"]));
  check("resume: the resumed session id is returned",
    JSON.parse(firstLine(payloadOf(resumeResult))).session_id === "local-stub-0002");

  // The project defaults to the session working directory when omitted.
  clearLog();
  const defaultProject = await verifier.execute({ request: "1. probe\nthis is a QA session" }, CONTEXT);
  const defaultArgv = argvOfLastCall() || [];
  check("project: an omitted project defaults to the session working directory",
    same(defaultArgv, ["--project", SESSION_DIR, "--", "1. probe\nthis is a QA session"]));
  check("project: the defaulted call still returns a report",
    JSON.parse(firstLine(payloadOf(defaultProject))).outcome === "report");

  // -------------------------------------------------------------------------
  // Classified transport: residual, absent set, mapped exits, wrapper facts.
  // -------------------------------------------------------------------------
  process.env.QA_STUB_MODE = "fail";
  clearLog();
  const failedResult = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
  const failedText = payloadOf(failedResult);
  const failedMeta = JSON.parse(firstLine(failedText));
  check("classified: exit 7 is classified, never unavailable", failedMeta.outcome === "classified", JSON.stringify(failedMeta));
  check("classified: exit 7 class is transport-failed", failedMeta.class === "transport-failed");
  check("classified: exit 7 carries its exit code", failedMeta.exit_code === 7);
  check("classified: session/exit/signal/elapsed/partial fields ride along",
    failedMeta.session_id === null && failedMeta.signal === null
    && Number.isInteger(failedMeta.elapsed_ms)
    && failedMeta.partial === false && failedMeta.truncated === false
    && failedMeta.evidence_age_s === null);
  check("classified: the diagnostic begins with the pinned declaration",
    remainder(failedText).split("\n")[0] === "qa_verifier classified: transport-failed");
  check("classified: the wrapper's stderr is carried",
    failedText.includes("pin guard refused the run"));
  check("classified: a failure is never dressed as unavailable", !failedText.includes("\"outcome\":\"unavailable\""));
  check("classified: a failure is never dressed as a report", failedMeta.outcome !== "report");
  delete process.env.QA_STUB_MODE;

  process.env.PATH = NEUTRAL_PATH;
  clearLog();
  const missingResult = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
  const missingMeta = JSON.parse(firstLine(payloadOf(missingResult)));
  check("unavailable: a missing program is wrapper-missing unavailable",
    missingMeta.outcome === "unavailable" && missingMeta.class === "wrapper-missing");
  check("unavailable: wrapper-missing carries reason = class", missingMeta.reason === "wrapper-missing");
  check("unavailable: a missing program reports a null exit code", missingMeta.exit_code === null);
  check("unavailable: wrapper-missing full field family",
    missingMeta.session_id === null && missingMeta.signal === null
    && missingMeta.partial === false && missingMeta.truncated === false
    && missingMeta.evidence_age_s === null && Number.isInteger(missingMeta.elapsed_ms));
  check("unavailable: wrapper-missing diagnostic first line",
    remainder(payloadOf(missingResult)).split("\n")[0] === "qa_verifier unavailable: wrapper-missing");
  process.env.PATH = `${STUB_DIR}:${NEUTRAL_PATH}`;

  for (const [mode, wantClass, wantOutcome] of [
    ["exit127", "backend-missing", "unavailable"],
    ["exit3", "pin-refused", "classified"],
    ["exit2", "usage-config-missing", "classified"],
  ]) {
    process.env.QA_STUB_MODE = mode;
    clearLog();
    const r = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
    const m = JSON.parse(firstLine(payloadOf(r)));
    const wantCode = Number(mode.slice(4));
    check(`mapping: ${mode} -> ${wantClass}`,
      m.class === wantClass && m.outcome === wantOutcome && m.exit_code === wantCode, JSON.stringify(m));
    if (mode === "exit127") {
      check("mapping negative: exit 127 is never transport-failed", m.class !== "transport-failed");
      check("mapping: backend-missing carries reason = class", m.reason === "backend-missing");
    }
    if (mode === "exit3") {
      check("mapping negative: pin-refused is never unavailable", m.outcome !== "unavailable");
    }
    delete process.env.QA_STUB_MODE;
  }

  // AG14: the missing-profile flavour rides the same exit-2 class, with its
  // wrapper diagnostic carried bridge-side so the bridge can split it.
  process.env.QA_STUB_MODE = "exit2-profile";
  clearLog();
  const profileResult = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
  const profileMeta = JSON.parse(firstLine(payloadOf(profileResult)));
  check("mapping: exit2-profile -> usage-config-missing classified",
    profileMeta.class === "usage-config-missing" && profileMeta.outcome === "classified" && profileMeta.exit_code === 2,
    JSON.stringify(profileMeta));
  check("mapping: exit2-profile diagnostic carried in the result body",
    payloadOf(profileResult).includes("qa-verifier: profile config missing"));
  delete process.env.QA_STUB_MODE;

  for (const [mode, wantClass, wantCode] of [
    ["fact-no-progress", "no-progress-terminated", 70],
    ["fact-dead-session", "dead-session", 74],
    ["fact-unreachable", "backend-unreachable", 72],
    ["fact-restarting", "backend-restarting-or-draining", 73],
  ]) {
    process.env.QA_STUB_MODE = mode;
    clearLog();
    const r = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
    const m = JSON.parse(firstLine(payloadOf(r)));
    check(`fact: ${mode} -> ${wantClass} classified`,
      m.class === wantClass && m.outcome === "classified" && m.exit_code === wantCode, JSON.stringify(m));
    if (mode === "fact-no-progress") {
      check("fact: evidence age carried", m.evidence_age_s === 901);
      check("fact: partial output labelled, never report",
        m.partial === true && m.outcome !== "report"
        && payloadOf(r).includes("qa_verifier partial output:")
        && payloadOf(r).includes("partial finding before stall"));
      check("fact: classified first line for no-progress",
        remainder(payloadOf(r)).split("\n")[0] === "qa_verifier classified: no-progress-terminated");
    }
    delete process.env.QA_STUB_MODE;
  }

  // Truncation teeth: >16 MiB partial is capped, labelled, never a report.
  process.env.QA_STUB_MODE = "big-partial";
  clearLog();
  const bigResult = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
  const bigText = payloadOf(bigResult);
  const bigMeta = JSON.parse(firstLine(bigText));
  check("truncation: big partial is no-progress-terminated, truncated labelled",
    bigMeta.class === "no-progress-terminated" && bigMeta.truncated === true && bigMeta.partial === true,
    JSON.stringify(bigMeta));
  check("truncation: payload bounded under the cap plus overhead",
    bigText.length > 16 * 1024 * 1024 && bigText.length < 17100000, String(bigText.length));
  check("truncation: truncation line is the final line",
    bigText.trimEnd().endsWith("qa_verifier partial output truncated"));
  check("truncation: session retained on big partial", bigMeta.session_id === "local-stub-big");
  delete process.env.QA_STUB_MODE;

  // Long activity completes untouched (plugin-side no-timer evidence).
  process.env.QA_STUB_MODE = "long-activity";
  clearLog();
  const longResult = await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
  const longText = payloadOf(longResult);
  const longMeta = JSON.parse(firstLine(longText));
  check("long-activity: report intact after multi-second activity",
    longMeta.outcome === "report" && longMeta.class === "report"
    && remainder(longText).includes("long activity line 6")
    && remainder(longText).includes("long activity completed")
    && longMeta.session_id === "local-stub-long"
    && longMeta.elapsed_ms >= 2500,
    JSON.stringify(longMeta));
  delete process.env.QA_STUB_MODE;

  // Abort forwarding, context.signal spelling, wrapper-fact stub (exits 71).
  process.env.QA_STUB_MODE = "hang-session-partial";
  clearLog();
  const controller1 = new AbortController();
  const pending1 = verifier.execute(
    { request: "1. probe\nthis is a QA session", project: PROJECT },
    { ...CONTEXT, signal: controller1.signal }
  );
  check("abort: hang stub running before forwarding", await waitForStubRunning());
  controller1.abort();
  let abortText1 = "";
  let abortErr1 = null;
  try {
    abortText1 = payloadOf(await settleWithHarnessGuard(pending1));
  } catch (err) {
    abortErr1 = err;
  }
  const abortMeta1 = abortErr1 ? {} : JSON.parse(firstLine(abortText1));
  check("abort: settles without natural exit, signalled/SIGTERM",
    abortErr1 === null && abortMeta1.class === "signalled" && abortMeta1.signal === "SIGTERM"
    && abortMeta1.outcome === "classified",
    abortErr1 ? abortErr1.message : JSON.stringify(abortMeta1));
  check("abort: session retained and partial labelled",
    abortMeta1.session_id === "local-stub-hang" && abortMeta1.partial === true
    && abortText1.includes("qa_verifier partial output:")
    && abortText1.includes("partial finding line 2"));
  delete process.env.QA_STUB_MODE;

  // Abort forwarding, no-trap stub: dies by the forwarded SIGTERM itself.
  process.env.QA_STUB_MODE = "hang-session-partial-notrap";
  clearLog();
  const controller2 = new AbortController();
  const pending2 = verifier.execute(
    { request: "1. probe\nthis is a QA session", project: PROJECT },
    { ...CONTEXT, signal: controller2.signal }
  );
  check("abort notrap: hang stub running before forwarding", await waitForStubRunning());
  controller2.abort();
  let abortText2 = "";
  let abortErr2 = null;
  try {
    abortText2 = payloadOf(await settleWithHarnessGuard(pending2));
  } catch (err) {
    abortErr2 = err;
  }
  const abortMeta2 = abortErr2 ? {} : JSON.parse(firstLine(abortText2));
  check("abort notrap: close-signal path classifies signalled/SIGTERM",
    abortErr2 === null && abortMeta2.class === "signalled" && abortMeta2.signal === "SIGTERM"
    && abortMeta2.exit_code === null && abortMeta2.session_id === "local-stub-hang",
    abortErr2 ? abortErr2.message : JSON.stringify(abortMeta2));
  delete process.env.QA_STUB_MODE;

  // Abort forwarding, V1 abort spelling (context.abort fake signal).
  process.env.QA_STUB_MODE = "hang-session-partial-notrap";
  clearLog();
  const fakeSignal = makeFakeAbortSignal();
  const pending3 = verifier.execute(
    { request: "1. probe\nthis is a QA session", project: PROJECT },
    { ...CONTEXT, signal: undefined, abort: fakeSignal }
  );
  check("abort spelling: hang stub running before forwarding", await waitForStubRunning());
  fakeSignal.fire();
  let abortText3 = "";
  let abortErr3 = null;
  try {
    abortText3 = payloadOf(await settleWithHarnessGuard(pending3));
  } catch (err) {
    abortErr3 = err;
  }
  const abortMeta3 = abortErr3 ? {} : JSON.parse(firstLine(abortText3));
  check("abort spelling: context.abort forwards to signalled/SIGTERM",
    abortErr3 === null && abortMeta3.class === "signalled" && abortMeta3.signal === "SIGTERM",
    abortErr3 ? abortErr3.message : JSON.stringify(abortMeta3));
  delete process.env.QA_STUB_MODE;

  // Pre-aborted signal: no spawn at all, classified signalled edge shape.
  process.env.QA_STUB_MODE = "hang-session-partial-notrap";
  clearLog();
  const controller4 = new AbortController();
  controller4.abort();
  let preText = "";
  let preErr = null;
  try {
    preText = payloadOf(await settleWithHarnessGuard(verifier.execute(
      { request: "1. probe\nthis is a QA session", project: PROJECT },
      { ...CONTEXT, signal: controller4.signal }
    )));
  } catch (err) {
    preErr = err;
  }
  const preMeta = preErr ? {} : JSON.parse(firstLine(preText));
  check("pre-aborted: classified signalled, null exit/signal, elapsed 0",
    preErr === null && preMeta.class === "signalled" && preMeta.outcome === "classified"
    && preMeta.exit_code === null && preMeta.signal === null && preMeta.elapsed_ms === 0,
    preErr ? preErr.message : JSON.stringify(preMeta));
  check("pre-aborted: wrapper never spawned", !fs.existsSync(LOG));
  delete process.env.QA_STUB_MODE;

  // Seam strip: plugin inputs cannot reach the wrapper test seam.
  process.env.QA_VERIFIER_TEST_SEAM = "poll=1 window=2 grace=1";
  process.env.QA_VERIFIER_WATCHDOG_TEST = "poll=1";
  process.env.QA_STUB_MODE = "ok";
  clearLog();
  await verifier.execute({ request: "1. probe\nthis is a QA session", project: PROJECT }, CONTEXT);
  const envRaw = fs.existsSync(LOG) ? fs.readFileSync(LOG, "utf8") : "";
  check("seam strip: QA_STUB_MODE control reaches the child", envRaw.includes("QA_STUB_MODE=ok"));
  check("seam strip: QA_VERIFIER_TEST_SEAM absent in child", !envRaw.includes("QA_VERIFIER_TEST_SEAM"));
  check("seam strip: QA_VERIFIER_WATCHDOG_ keys absent in child", !envRaw.includes("QA_VERIFIER_WATCHDOG_TEST"));
  delete process.env.QA_VERIFIER_TEST_SEAM;
  delete process.env.QA_VERIFIER_WATCHDOG_TEST;
  delete process.env.QA_STUB_MODE;

  // -------------------------------------------------------------------------
  // Restore: the four operations, the guards, and the incomplete outcome.
  // -------------------------------------------------------------------------
  resetProject();
  clearLog();
  const snapResult = await restore.execute({ command: "snapshot", project: PROJECT, snapshot: SNAP }, CONTEXT);
  check("restore: snapshot completes", JSON.parse(firstLine(payloadOf(snapResult))).outcome === "complete");
  check("restore: the helper's output is returned verbatim",
    remainder(payloadOf(snapResult)).includes("snapshot: captured"));
  check("restore: the snapshot carries the project content",
    fs.readFileSync(path.join(SNAP, "tree", "notes.txt"), "utf8") === "baseline content\n");

  fs.writeFileSync(path.join(PROJECT, "notes.txt"), "changed by the verifier\n");
  fs.writeFileSync(path.join(PROJECT, "stray.txt"), "artifact\n");
  clearLog();
  const compareResult = await restore.execute({ command: "compare", project: PROJECT, snapshot: SNAP }, CONTEXT);
  check("restore: compare completes", JSON.parse(firstLine(payloadOf(compareResult))).outcome === "complete");
  check("restore: compare reports the difference", payloadOf(compareResult).includes("differences found"));

  clearLog();
  const restoreResult = await restore.execute({ command: "restore", project: PROJECT, snapshot: SNAP }, CONTEXT);
  check("restore: restore completes", JSON.parse(firstLine(payloadOf(restoreResult))).outcome === "complete");
  check("restore: the modified file is returned to the baseline",
    fs.readFileSync(path.join(PROJECT, "notes.txt"), "utf8") === "baseline content\n");
  check("restore: no keep set survives the restore", !fs.existsSync(path.join(PROJECT, "stray.txt")));

  clearLog();
  const cleanupResult = await restore.execute({ command: "cleanup", snapshot: SNAP }, CONTEXT);
  check("restore: cleanup completes", JSON.parse(firstLine(payloadOf(cleanupResult))).outcome === "complete");
  check("restore: cleanup removes the snapshot", !fs.existsSync(SNAP));
  check("restore: cleanup ignores a project path when one is supplied",
    (await (async () => {
      clearLog();
      await restore.execute({ command: "cleanup", project: PROJECT, snapshot: path.join(WORK, "unused") }, CONTEXT);
      const a = argvOfLastCall() || [];
      return same(a, ["cleanup", path.join(WORK, "unused")]);
    })()));

  for (const command of ["snapshot", "compare", "restore"]) {
    clearLog();
    let guardError = null;
    try {
      await restore.execute({ command, snapshot: path.join(WORK, "guarded") }, CONTEXT);
    } catch (err) {
      guardError = err;
    }
    check(`guards: ${command} without a project is rejected`, guardError !== null
      && new RegExp(`^qa_restore: `).test(guardError.message));
    check(`guards: ${command} without a project never invokes the helper`, !fs.existsSync(LOG));
  }

  let commandGuard = null;
  try {
    await restore.execute({ command: "explode", project: PROJECT, snapshot: SNAP }, CONTEXT);
  } catch (err) {
    commandGuard = err;
  }
  check("guards: an unknown command is rejected before any program runs",
    commandGuard !== null && /^qa_restore: /.test(commandGuard.message) && !fs.existsSync(LOG));

  resetProject();
  const snap2 = path.join(WORK, "snapshots", "s2");
  await restore.execute({ command: "snapshot", project: PROJECT, snapshot: snap2 }, CONTEXT);
  process.env.QA_STUB_MODE = "incomplete";
  clearLog();
  const incompleteResult = await restore.execute({ command: "compare", project: PROJECT, snapshot: snap2 }, CONTEXT);
  const incompleteText = payloadOf(incompleteResult);
  const incompleteMeta = JSON.parse(firstLine(incompleteText));
  check("incomplete: a failing restore returns the incomplete outcome", incompleteMeta.outcome === "incomplete");
  check("incomplete: the named line is detected", incompleteMeta.named_outcome === true);
  check("incomplete: the helper's exit code is reported", incompleteMeta.exit_code === 1);
  check("incomplete: the named outcome and the outstanding work are carried",
    incompleteText.includes("project-state cleanup incomplete") && incompleteText.includes("outstanding:"));

  process.env.QA_STUB_MODE = "named-zero";
  clearLog();
  const namedZeroResult = await restore.execute({ command: "cleanup", snapshot: snap2 }, CONTEXT);
  const namedZeroMeta = JSON.parse(firstLine(payloadOf(namedZeroResult)));
  check("incomplete: exit 0 with the named line is still incomplete", namedZeroMeta.outcome === "incomplete");
  check("incomplete: exit 0 with the named line reports the zero exit code", namedZeroMeta.exit_code === 0);
  delete process.env.QA_STUB_MODE;

  process.env.PATH = NEUTRAL_PATH;
  clearLog();
  const missingRestore = await restore.execute({
    command: "cleanup",
    snapshot: path.join(WORK, "snapshots", "missing"),
  }, CONTEXT);
  const missingRestoreMeta = JSON.parse(firstLine(payloadOf(missingRestore)));
  check("incomplete: a missing qa-restore is incomplete, never a silent skip",
    missingRestoreMeta.outcome === "incomplete");
  check("incomplete: a missing qa-restore carries a null exit code", missingRestoreMeta.exit_code === null);
  check("incomplete: a missing qa-restore does not fabricate the named line", missingRestoreMeta.named_outcome === false);
  process.env.PATH = `${STUB_DIR}:${NEUTRAL_PATH}`;

  // A request without content is refused before any program runs.
  clearLog();
  let emptyRequest = null;
  try {
    await verifier.execute({ request: "   " }, CONTEXT);
  } catch (err) {
    emptyRequest = err;
  }
  check("guards: an empty request is rejected before any program runs",
    emptyRequest !== null && /^qa_verifier: /.test(emptyRequest.message) && !fs.existsSync(LOG));
}

// ---------------------------------------------------------------------------
// Negative proofs.
// ---------------------------------------------------------------------------

async function negativeProofs() {
  // 1. The no-shell assertion must bite: a scratch copy with `shell: true`
  //    lets the same metacharacter request reach the shell.
  const mutDir = path.join(WORK, "mut");
  fs.mkdirSync(mutDir, { recursive: true });
  const mutated = path.join(mutDir, "tools-shell.mjs");
  const source = fs.readFileSync(TOOLS_PATH, "utf8");
  const shelled = source.replace(
    "const VERIFIER_SPAWN_OPTIONS = { shell: false,",
    "const VERIFIER_SPAWN_OPTIONS = { shell: true,"
  );
  check("negative proof: the scratch copy actually gained shell: true", shelled !== source);
  fs.writeFileSync(mutated, shelled);

  const shellMod = await import(pathToFileURL(mutated).href);
  const shellVerifier = shellMod.makeQaVerifierTool(makeCtx());
  const shellSentinel = path.join(WORK, "shell-sentinel");
  let shellRunError = null;
  try {
    await shellVerifier.execute(
      { request: `1. ping $(touch ${shellSentinel})\nthis is a QA session`, project: PROJECT },
      CONTEXT
    );
  } catch (err) {
    shellRunError = err;
  }
  check("negative proof: with shell: true the metacharacter sentinel appears",
    fs.existsSync(shellSentinel), shellRunError === null ? "" : shellRunError.message);

  // 2. Static scan: the shipped tool composes no shell command, reimplements
  //    none of the provisioned policy, copies no trees, and holds no timer or
  //    backend reading of any kind.
  check("static: verifier path spawns with an argv array",
    source.includes("spawn(VERIFIER_PROGRAM"));
  check("static: VERIFIER_SPAWN_OPTIONS pins shell false",
    source.includes("VERIFIER_SPAWN_OPTIONS") && /shell\s*:\s*false/.test(source));
  check("static: execFileAsync call site confined to the restore runner",
    source.includes("promisify(execFile)")
    && (source.match(/execFileAsync\(/g) || []).length === 1);
  check("static: tools.js names both provisioned programs",
    source.includes("qa-verifier") && source.includes("qa-restore"));
  check("static: tools.js contains no exec( call", !/(^|[^A-Za-z0-9_])exec\s*\(/.test(source));
  check("static: tools.js contains no execSync", !/execSync/.test(source));
  check("static: tools.js contains no shell: true", !/shell\s*:\s*true/.test(source));
  check("static: tools.js contains no setTimeout (no plugin timer)", !source.includes("setTimeout"));
  check("static: tools.js contains no spawn timeout option", !/timeout\s*:/.test(source));
  check("static: tools.js contains no pin-guard logic",
    !/pin.?guard|approvals? bypass|bypass/i.test(source));
  check("static: tools.js contains no profile or deny-list logic",
    !/deny.?list|--profile|\bprofile\b/i.test(source));
  check("static: tools.js contains no tree-copy logic",
    !/cp -r|cpSync|rm -rf|readdirSync/.test(source));
  check("static: backend-name battery clean over tools.js",
    backendBatteryHits(source).length === 0, backendBatteryHits(source).join(","));
  const plantedPath = path.join(mutDir, "tools-planted.mjs");
  fs.writeFileSync(plantedPath, `${source}\n// hermes .hermes gateway_state state.db agent.log gateway.pid setsid\n`);
  check("static negative: backend battery bites on a planted scratch copy",
    backendBatteryHits(fs.readFileSync(plantedPath, "utf8")).length > 0);

  // 3. The stubs themselves author no verdict, so a green run is not a canned
  //    "all good".
  for (const [name, text] of [["qa-verifier", VERIFIER_STUB], ["qa-restore", RESTORE_STUB]]) {
    check(`stubs: the ${name} stub authors no verdict`,
      !/verdict|all good|no problems|no issues found|recommendation|lgtm/i.test(text));
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
