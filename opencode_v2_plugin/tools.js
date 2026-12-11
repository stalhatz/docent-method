import { execFile, spawn } from "node:child_process";
import { promisify } from "node:util";

// The two provisioned programs this plugin adapts. Both live outside this
// repository (they are provisioned on the machine's PATH); this module adds no
// second implementation of either one. It composes no command string and never
// invokes a shell: every input reaches a program as one element of an argv array.
const execFileAsync = promisify(execFile);

const VERIFIER_PROGRAM = "qa-verifier";
const RESTORE_PROGRAM = "qa-restore";

// Fixed invocation options for the buffered restore runner. No shell and no
// environment mutation. The verifier executor below uses spawn instead, with
// no timer of any kind: only the wrapper may end a call on evidence grounds.
const EXEC_OPTIONS = { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 };

const VERIFIER_SPAWN_OPTIONS = { shell: false, stdio: ["ignore", "pipe", "pipe"] };

const STDOUT_KEEP_CHARS = 16 * 1024 * 1024;
const STDERR_KEEP_CHARS = 1024 * 1024;

const RESERVED_EXIT_CLASSES = {
  70: "no-progress-terminated",
  71: "signalled",
  72: "backend-unreachable",
  73: "backend-restarting-or-draining",
  74: "dead-session",
};

const LEGACY_EXIT_CLASSES = {
  127: "backend-missing",
  3: "pin-refused",
  2: "usage-config-missing",
};

const FACT_CLASSES = new Set([
  "no-progress-terminated",
  "signalled",
  "backend-unreachable",
  "backend-restarting-or-draining",
  "dead-session",
]);

const INCOMPLETE_OUTCOME = "project-state cleanup incomplete";
const RESTORE_COMMANDS = ["snapshot", "compare", "restore", "cleanup"];
const PROJECT_COMMANDS = ["snapshot", "compare", "restore"];

const VERIFIER_INPUT = {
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

const RESTORE_INPUT = {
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

const VERIFIER_DESCRIPTION =
  "Invoke the provisioned qa-verifier wrapper with the bridge's request as data. "
  + "Returns the verifier's report, or a named classified outcome — unavailable only "
  + "for a genuinely absent verifier, otherwise the specific class (pin-refused, "
  + "usage-config-missing, backend-unreachable, backend-restarting-or-draining, "
  + "no-progress-terminated, dead-session, signalled, transport-failed) — with labelled "
  + "partial output where present and the verifier session identifier when the transport "
  + "reported one, for bridge-side resume within the same delegation.";

const RESTORE_DESCRIPTION =
  "Run one qa-restore operation (snapshot, compare, restore or cleanup) against a snapshot "
  + "directory outside the project. Returns the helper's output and an outcome that separates "
  + "a complete operation from an incomplete restore.";

// ---------------------------------------------------------------------------
// Argument construction — arrays, never a string.
// ---------------------------------------------------------------------------

export function buildVerifierArgs({ project, resume, request }) {
  const args = [];
  if (project) args.push("--project", project);
  if (resume) args.push("--resume", resume);
  args.push("--", request);
  return args;
}

export function buildRestoreArgs({ command, project, snapshot }) {
  if (command === "cleanup") return [command, snapshot];
  return [command, project, snapshot];
}

// ---------------------------------------------------------------------------
// Output parsing.
// ---------------------------------------------------------------------------

/** The last `session_id:` value on the wrapper's stderr, or null when absent. */
export function parseSessionId(stderr) {
  if (typeof stderr !== "string" || stderr.length === 0) return null;
  const matches = [...stderr.matchAll(/^[ \t]*session_id:[ \t]*(.*?)[ \t]*$/gm)];
  if (matches.length === 0) return null;
  const id = matches[matches.length - 1][1].trim();
  return id.length > 0 ? id : null;
}

function hasIncompleteLine(text) {
  if (typeof text !== "string" || text.length === 0) return false;
  return text.split(/\r?\n/).some((line) => line.trim() === INCOMPLETE_OUTCOME);
}

function exitCodeOf(err) {
  if (!err) return 0;
  return typeof err.code === "number" ? err.code : null;
}

function block(text) {
  if (typeof text !== "string" || text.length === 0) return "";
  return text.endsWith("\n") ? text : `${text}\n`;
}

function encode(meta, sections) {
  const body = sections.filter((s) => typeof s === "string" && s.length > 0).join("");
  return body.length > 0 ? `${JSON.stringify(meta)}\n${body}` : JSON.stringify(meta);
}

function toolResult(text) {
  return { content: [{ type: "text", text }] };
}

// ---------------------------------------------------------------------------
// Permission assertion — always the first await in an executor.
// ---------------------------------------------------------------------------

async function assertPermission(ctx, action, context) {
  await ctx.permission.assert({
    sessionID: context.sessionID,
    agent: context.agent,
    source: { type: "tool", messageID: context.messageID, id: context.id },
    action,
    resources: ["*"],
  });
}

// ---------------------------------------------------------------------------
// Program invocation — the wrapped steps, so outcomes can be classified.
// qa_restore keeps the buffered runner; qa_verifier uses the streamed
// spawn runner below, which retains the child handle, observes fact and
// session lines as they arrive, and forwards a host abort when one exists.
// ---------------------------------------------------------------------------

async function runProgram(program, args, cwd) {
  const options = cwd ? { ...EXEC_OPTIONS, cwd } : { ...EXEC_OPTIONS };
  try {
    const { stdout, stderr } = await execFileAsync(program, args, options);
    return { ok: true, stdout, stderr, err: null };
  } catch (err) {
    return {
      ok: false,
      stdout: typeof err.stdout === "string" ? err.stdout : "",
      stderr: typeof err.stderr === "string" ? err.stderr : "",
      err,
    };
  }
}

function sanitizedVerifierEnv() {
  const env = { ...process.env };
  for (const key of Object.keys(env)) {
    if (
      key === "QA_VERIFIER_TEST_SEAM"
      || key.startsWith("QA_VERIFIER_WATCHDOG_")
      || key.startsWith("QA_VERIFIER_TEST_")
    ) {
      delete env[key];
    }
  }
  return env;
}

function hostAbortSignal(context) {
  if (!context || (typeof context !== "object" && typeof context !== "function")) return null;
  const sig = context.signal ?? context.abort;
  if (!sig || (typeof sig !== "object" && typeof sig !== "function")) return null;
  if (typeof sig.addEventListener !== "function" || typeof sig.aborted !== "boolean") return null;
  return sig;
}

function runVerifierSpawn(args, cwd, hostSignal) {
  return new Promise((resolve) => {
    const startedAt = Date.now();
    let stdout = "";
    let stdoutTruncated = false;
    let stderr = "";
    let stderrLineBuffer = "";
    let sessionId = null;
    const facts = { class: null, signal: null, elapsedS: null, evidenceAgeS: null };
    let spawnError = null;
    let forwardedAbort = false;
    let settled = false;
    let child = null;
    let onAbort = null;

    const observeLine = (rawLine) => {
      const line = rawLine.endsWith("\r") ? rawLine.slice(0, -1) : rawLine;
      let match = line.match(/^[ \t]*session_id:[ \t]*(.*?)[ \t]*$/);
      if (match && match[1].trim().length > 0) sessionId = match[1].trim();
      match = line.match(/^[ \t]*qa_verifier_class:[ \t]*(.*?)[ \t]*$/);
      if (match && match[1].trim().length > 0) facts.class = match[1].trim();
      match = line.match(/^[ \t]*qa_verifier_signal:[ \t]*(.*?)[ \t]*$/);
      if (match && match[1].trim().length > 0) facts.signal = match[1].trim();
      match = line.match(/^[ \t]*qa_verifier_elapsed_s:[ \t]*(.*?)[ \t]*$/);
      if (match) {
        const value = Number(match[1]);
        if (Number.isFinite(value)) facts.elapsedS = value;
      }
      match = line.match(/^[ \t]*qa_verifier_evidence_age_s:[ \t]*(.*?)[ \t]*$/);
      if (match) {
        const value = Number(match[1]);
        if (Number.isFinite(value)) facts.evidenceAgeS = value;
      }
    };

    const finish = (code, nodeSignal) => {
      if (settled) return;
      settled = true;
      if (hostSignal && onAbort && typeof hostSignal.removeEventListener === "function") {
        try {
          hostSignal.removeEventListener("abort", onAbort);
        } catch {
          // Listener removal is best effort at settle.
        }
      }
      if (stderrLineBuffer.length > 0) observeLine(stderrLineBuffer);
      resolve({
        spawnError,
        code: spawnError ? null : (typeof code === "number" ? code : null),
        signal: typeof nodeSignal === "string" ? nodeSignal : null,
        stdout,
        stdoutTruncated,
        stderr,
        sessionId,
        facts,
        forwardedAbort,
        elapsedMs: Math.max(0, Date.now() - startedAt),
      });
    };

    if (hostSignal && !hostSignal.aborted) {
      onAbort = () => {
        if (forwardedAbort) return;
        forwardedAbort = true;
        try {
          if (child) child.kill("SIGTERM");
        } catch {
          // The child may already have exited; classification still records it.
        }
      };
      try {
        hostSignal.addEventListener("abort", onAbort);
      } catch {
        onAbort = null;
      }
    }

    const options = { ...VERIFIER_SPAWN_OPTIONS, env: sanitizedVerifierEnv() };
    if (cwd) options.cwd = cwd;
    try {
      child = spawn(VERIFIER_PROGRAM, args, options);
    } catch (err) {
      spawnError = err;
      finish(null, null);
      return;
    }

    child.stdout.setEncoding("utf8");
    child.stderr.setEncoding("utf8");

    child.stdout.on("data", (chunk) => {
      if (chunk.length === 0) return;
      if (stdout.length >= STDOUT_KEEP_CHARS) {
        stdoutTruncated = true;
        return;
      }
      const room = STDOUT_KEEP_CHARS - stdout.length;
      if (chunk.length > room) {
        stdout += chunk.slice(0, room);
        stdoutTruncated = true;
      } else {
        stdout += chunk;
      }
    });

    child.stderr.on("data", (chunk) => {
      stderr += chunk;
      if (stderr.length > STDERR_KEEP_CHARS * 2) {
        stderr = stderr.slice(-STDERR_KEEP_CHARS);
      }
      stderrLineBuffer += chunk;
      let newlineAt = stderrLineBuffer.indexOf("\n");
      while (newlineAt >= 0) {
        observeLine(stderrLineBuffer.slice(0, newlineAt));
        stderrLineBuffer = stderrLineBuffer.slice(newlineAt + 1);
        newlineAt = stderrLineBuffer.indexOf("\n");
      }
    });

    child.on("error", (err) => {
      spawnError = err;
    });
    child.on("close", (code, nodeSignal) => {
      finish(code, nodeSignal);
    });
  });
}

function classifyVerifierRun(run) {
  if (run.spawnError) return "wrapper-missing";
  if (run.code === 0 && run.facts.class) return "transport-failed";
  if (run.facts.class && FACT_CLASSES.has(run.facts.class)) return run.facts.class;
  if (
    run.forwardedAbort
    && (run.signal || run.code === 130 || run.code === 143 || run.code === 71)
  ) {
    return "signalled";
  }
  if (typeof run.code === "number" && RESERVED_EXIT_CLASSES[run.code]) {
    return RESERVED_EXIT_CLASSES[run.code];
  }
  if (typeof run.code === "number" && LEGACY_EXIT_CLASSES[run.code]) {
    return LEGACY_EXIT_CLASSES[run.code];
  }
  if (run.code === 0) return "report";
  return "transport-failed";
}

// ---------------------------------------------------------------------------
// Project resolution. An explicit project wins; otherwise the session's working
// directory, then the runtime's own location, then the wrapper's own default.
// ---------------------------------------------------------------------------

async function resolveProject(explicit, ctx, sessionID) {
  if (typeof explicit === "string" && explicit.length > 0) return explicit;
  try {
    if (ctx.session && typeof ctx.session.get === "function") {
      const info = await ctx.session.get({ sessionID });
      const dir = info && info.location && info.location.directory;
      if (typeof dir === "string" && dir.length > 0) return dir;
    }
  } catch {
    // An unresolvable session falls through to the wrapper's own default.
  }
  const fallback = ctx.location && ctx.location.directory;
  return typeof fallback === "string" && fallback.length > 0 ? fallback : undefined;
}

// ---------------------------------------------------------------------------
// qa_verifier
// ---------------------------------------------------------------------------

async function executeVerifier(input, context, ctx) {
  await assertPermission(ctx, "qa_verifier", context);

  const request = typeof input.request === "string" ? input.request : "";
  if (request.trim().length === 0) {
    throw new Error("qa_verifier: request must be a non-empty string");
  }
  const resume = typeof input.resume === "string" && input.resume.length > 0 ? input.resume : undefined;

  const project = await resolveProject(input.project, ctx, context.sessionID);
  const args = buildVerifierArgs({ project, resume, request });

  const hostSignal = hostAbortSignal(context);
  if (hostSignal && hostSignal.aborted) {
    const meta = {
      outcome: "classified",
      class: "signalled",
      session_id: null,
      exit_code: null,
      signal: null,
      elapsed_ms: 0,
      partial: false,
      truncated: false,
      evidence_age_s: null,
    };
    return toolResult(encode(meta, ["qa_verifier classified: signalled\n"]));
  }

  const run = await runVerifierSpawn(args, project, hostSignal);
  const cls = classifyVerifierRun(run);
  const outcome = cls === "report"
    ? "report"
    : (cls === "wrapper-missing" || cls === "backend-missing" ? "unavailable" : "classified");
  const signalValue = run.spawnError
    ? null
    : (run.signal ?? run.facts.signal
      ?? (run.forwardedAbort && run.code === 130
        ? "SIGINT"
        : run.forwardedAbort && (run.code === 143 || run.code === 71) ? "SIGTERM" : null));
  const partial = cls !== "report" && run.stdout.length > 0;
  const meta = {
    outcome,
    class: cls,
    ...(outcome === "unavailable" ? { reason: cls } : {}),
    session_id: run.sessionId,
    exit_code: run.code,
    signal: signalValue,
    elapsed_ms: run.elapsedMs,
    partial,
    truncated: run.stdoutTruncated,
    evidence_age_s: run.facts.evidenceAgeS,
  };

  if (cls === "report") {
    return toolResult(encode(meta, [run.stdout]));
  }

  const diagnostic = run.stderr
    || (run.spawnError && typeof run.spawnError.message === "string" && run.spawnError.message.length > 0
      ? `${run.spawnError.message}\n`
      : "");

  const sections = [
    `${outcome === "unavailable" ? "qa_verifier unavailable" : "qa_verifier classified"}: ${cls}\n`,
    block(diagnostic),
  ];
  if (run.stdout.length > 0) {
    sections.push("qa_verifier partial output:\n", block(run.stdout));
    if (run.stdoutTruncated) sections.push("qa_verifier partial output truncated\n");
  }
  return toolResult(encode(meta, sections));
}

// ---------------------------------------------------------------------------
// qa_restore
// ---------------------------------------------------------------------------

async function executeRestore(input, context, ctx) {
  await assertPermission(ctx, "qa_restore", context);

  const command = typeof input.command === "string" ? input.command : "";
  if (!RESTORE_COMMANDS.includes(command)) {
    throw new Error(`qa_restore: command must be one of ${RESTORE_COMMANDS.join(", ")}`);
  }
  const snapshot = typeof input.snapshot === "string" ? input.snapshot : "";
  if (snapshot.trim().length === 0) {
    throw new Error("qa_restore: snapshot must be a non-empty string");
  }
  const project = typeof input.project === "string" && input.project.length > 0 ? input.project : undefined;
  if (PROJECT_COMMANDS.includes(command) && !project) {
    throw new Error(`qa_restore: project is required for ${command}`);
  }

  const args = buildRestoreArgs({ command, project, snapshot });
  const run = await runProgram(RESTORE_PROGRAM, args, project);

  const namedOutcome = hasIncompleteLine(`${run.stdout}${run.stderr}`);
  const exitCode = run.ok ? 0 : exitCodeOf(run.err);

  if (exitCode === 0 && !namedOutcome) {
    return toolResult(encode({ outcome: "complete" }, [run.stdout]));
  }

  const separator = run.stdout.length > 0 && !run.stdout.endsWith("\n") ? "\n" : "";
  const diagnostic = run.stderr
    || (run.err && typeof run.err.message === "string" && run.err.message.length > 0
      ? `${run.err.message}\n`
      : "");

  return toolResult(encode(
    { outcome: "incomplete", named_outcome: namedOutcome, exit_code: exitCode },
    [run.stdout, separator, block(diagnostic)],
  ));
}

// ---------------------------------------------------------------------------
// Tool definitions
// ---------------------------------------------------------------------------

export function makeQaVerifierTool(ctx) {
  return {
    name: "qa_verifier",
    description: VERIFIER_DESCRIPTION,
    input: VERIFIER_INPUT,
    execute: async (input, context) => executeVerifier(input || {}, context, ctx),
  };
}

export function makeQaRestoreTool(ctx) {
  return {
    name: "qa_restore",
    description: RESTORE_DESCRIPTION,
    input: RESTORE_INPUT,
    execute: async (input, context) => executeRestore(input || {}, context, ctx),
  };
}

export function registerQaTools(editor, ctx) {
  editor.add(makeQaVerifierTool(ctx));
  editor.add(makeQaRestoreTool(ctx));
}
