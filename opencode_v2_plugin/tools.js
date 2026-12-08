import { execFile } from "node:child_process";
import { promisify } from "node:util";

// The two provisioned programs this plugin adapts. Both live outside this
// repository (they are provisioned on the machine's PATH); this module adds no
// second implementation of either one. It composes no command string and never
// invokes a shell: every input reaches a program as one element of an argv array.
const execFileAsync = promisify(execFile);

const VERIFIER_PROGRAM = "qa-verifier";
const RESTORE_PROGRAM = "qa-restore";

// Fixed invocation options. No timeout, no shell, no environment mutation.
const EXEC_OPTIONS = { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 };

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
  + "Returns the verifier's report, the verifier session identifier when the transport "
  + "reported one, and an outcome that separates a report from an unavailable transport.";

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
// Program invocation — the one wrapped step, so an outcome can be classified.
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
  const run = await runProgram(VERIFIER_PROGRAM, args, project);

  const sessionId = parseSessionId(run.stderr);

  if (run.ok) {
    const meta = { outcome: "report" };
    if (sessionId) meta.session_id = sessionId;
    return toolResult(encode(meta, [run.stdout]));
  }

  const reason = run.err && run.err.code === "ENOENT" ? "transport-missing" : "transport-failed";
  const meta = { outcome: "unavailable", reason, exit_code: exitCodeOf(run.err) };
  if (sessionId) meta.session_id = sessionId;

  const diagnostic = run.stderr
    || (run.err && typeof run.err.message === "string" && run.err.message.length > 0
      ? `${run.err.message}\n`
      : "");

  return toolResult(encode(meta, [
    `qa_verifier unavailable: ${reason}\n`,
    block(diagnostic),
    block(run.stdout),
  ]));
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
