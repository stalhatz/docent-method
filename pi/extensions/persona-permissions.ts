/**
 * Persona Permissions Extension
 *
 * Ports the `permission:` blocks from your opencode agents
 * (~/Dev/agents/opencode_agentic/*.md) into pi.
 *
 * Canonical location: part of the `pi-workflow-agents` package in
 * ~/Dev/agents/pi (this repo, version-controlled). Do not edit copies
 * elsewhere; edit this file and reinstall.
 *
 * pi has no built-in per-agent sandbox, so rules are enforced at runtime by
 * intercepting every tool call (`pi.on("tool_call")`) and blocking violations.
 *
 * ── Setup ──────────────────────────────────────────────────────────────
 *   1. Install the package once:
 *        pi install /home/stalhatz/Dev/agents/pi
 *      (or a git: URL once this repo has a remote)
 *   2. Restart pi (or use /reload).
 *   3. Pick a persona per session:
 *        - Start pi with an env var:  PI_PERSONA=orchestrator pi
 *        - Or switch mid-session:     /persona orchestrator   (/persona off to disable)
 *   4. Convenience aliases (pair each with its prompt template):
 *        alias pi-orchestrator='PI_PERSONA=orchestrator pi'        # /orchestrator
 *        alias pi-projectplanner='PI_PERSONA=projectplanner pi'    # /projectplanner
 *        alias pi-planner='PI_PERSONA=planner pi'                  # /planner <req>
 *        alias pi-builder='PI_PERSONA=builder pi'                  # /builder <plan>
 *        alias pi-spec='PI_PERSONA=spec pi'                        # /spec
 *        alias pi-roadmap='PI_PERSONA=roadmap pi'                  # /roadmap
 *        alias pi-versionner='PI_PERSONA=versionner pi'            # /versionner
 *        alias pi-debugger='PI_PERSONA=debugger pi'                # /debugger <symptom>
 *        alias pi-approach='PI_PERSONA=approach pi'                # /approach
 *
 * ── Rule semantics ───────────────────────────────────────────────────
 *   Behaviour is ported from the opencode `permission:` blocks; the syntax is
 *   not, because the two matchers differ. What is the same and what is not:
 *   - Same behaviour, different syntax: which commands a persona may run and
 *     which files it may write. Each variant expresses that in its own idiom.
 *   - Same list semantics: an `allow` list present allows only matching values
 *     and blocks everything else (the opencode `"*": deny`); only `deny`
 *     present blocks matching values and allows everything else; rule absent
 *     falls through to UNRULED_TOOL_DEFAULT (opencode's default is "ask").
 *   - Same `askTools` meaning: write/edit/bash not explicitly ruled prompt for
 *     approval (opencode's default for those tools).
 *   - Same path patterns: globs like "plans/**", matched against the path
 *     relative to the current working directory.
 *   - DIFFERENT bash matching: these patterns are regular expressions anchored
 *     at the start of the command, not opencode's glob patterns. `*` means
 *     "any characters here", and a trailing " *" makes the argument part
 *     optional — so `pytest *` matches both `pytest` and `pytest -l`. Because
 *     that group is optional and the match is anchored at the start only, it
 *     accepts exactly what the bare command word already accepted: a look-alike
 *     sharing that word (`pytest-foo`, `makefile`, `nodejs`) matches too. The
 *     command-word boundary is therefore NOT expressible by pattern spelling —
 *     the metacharacters that would express it are escaped in globToRegex.
 *     `bash tests/*` requires a literal `/` after `tests`; a leading `*` is how
 *     you accept the absolute, `./`-prefixed and shell-prefixed spellings of the
 *     same path.
 *
 * To tune behaviour, edit the PERSONAS table below — that's the whole
 * maintenance surface. No YAML frontmatter, no per-agent files.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

type PatternRule = { allow?: string[]; deny?: string[] };

interface PersonaRules {
  /** Path restrictions for the `write` tool. */
  write?: PatternRule;
  /** Path restrictions for the `edit` tool. */
  edit?: PatternRule;
  /** Command restrictions for the `bash` tool. */
  bash?: PatternRule;
  /** Tools not covered by a rule that should prompt for approval instead of
   *  being allowed outright (opencode's default behaviour for write/edit/bash). */
  askTools?: string[];
}

/** What happens to tools that no persona rule mentions.
 *  "allow" (default, keeps automation working) | "ask" | "deny" */
const UNRULED_TOOL_DEFAULT = "allow";

/** The versioner-only class: every command that writes history or carries work
 *  off the machine. Ruled out for every persona but `versionner`.
 *
 *  ONE SANCTIONED EXCEPTION, and it is not a gap: the session child does not name
 *  `git commit` in its deny list, so the child keeps its commit grant — an
 *  unattended run has no user to route a commit through, and the child commits in
 *  the versioning role's own branch-commit mode, a route NS01 sanctions. The child
 *  holds none of the other ten. (Mechanism: this rule set is deny-only, so the
 *  *absence* of a name is the grant. Do not add `git commit` here "for uniformity".) */
const VERSIONER_ONLY_DENY = [
  "git commit *",
  "git rebase *",
  "git merge *",
  "git tag *",
  "git push *",
  "git pull *",
  "git fetch *",
  "git cherry-pick *",
  "git revert *",
  "git apply *",
  "git update-ref *",
];

/** The same class minus `commit`, for the persona whose commit grant NS01 preserves. */
const VERSIONER_ONLY_DENY_NO_COMMIT = VERSIONER_ONLY_DENY.filter((p) => p !== "git commit *");

const PERSONAS: Record<string, PersonaRules> = {
  // Primary interface agent: talks to the user, delegates, verifies.
  // Full edit access, test-runner bash, read-only shell inspection, the repo's
  // own harness/deploy scripts. Write prompts for approval.
  orchestrator: {
    bash: {
      allow: [
        "git *",
        "pi *",
        "make *",
        "npm run test *",
        "npm test *",
        "node *",
        "pytest *",
        "go test *",
        "cargo test *",
        "grep *",
        "sed *",
        "cat *",
        "head *",
        "tail *",
        "awk *",
        "echo *",
        // The repo's own harness and deploy scripts, in every spelling agents
        // emit: repo-relative, `./`-prefixed, absolute, or through a shell.
        "*tests/test_cq05_frozen_fixture_qa.sh *",
        "*deployAgentSystem.sh *",
        "ls *",
        "find *",
      ],
      deny: VERSIONER_ONLY_DENY,
    },
    askTools: ["write"],
  },

  // Unattended single-spec child for a non-interactive session. Launched with
  // PI_PERSONA=sessionchild (see prompts/sessionchild.md): write/edit anywhere,
  // and every command allowed except the branch-switching, merging, rebasing and
  // pushing commands the run parent owns, plus the rest of the versioner-only
  // class — except its own commit, which NS01 sanctions and which is therefore
  // deliberately absent from the deny list.
  sessionchild: {
    write: { allow: ["**"] },
    edit: { allow: ["**"] },
    bash: {
      deny: ["git checkout *", "git switch *", ...VERSIONER_ONLY_DENY_NO_COMMIT],
    },
  },

  // Builds/maintains PROJECT_PLAN.md; roadmaps + the plan file only.
  projectplanner: {
    write: { allow: ["roadmaps/**", "PROJECT_PLAN.md"] },
    edit: { allow: ["roadmaps/**", "PROJECT_PLAN.md"] },
    bash: { allow: ["git *", "ls *", "find *"], deny: VERSIONER_ONLY_DENY },
  },

  // Analyzes requirements, writes plans to plans/. Read-only otherwise.
  planner: {
    write: { allow: ["plans/**"] },
    edit: { allow: ["plans/**"] },
    bash: {
      allow: ["git diff *", "git log *", "git show *", "git status *", "ls *", "find *"],
    },
  },

  // Executes plans. Never touches specs/ or roadmaps/, never commits.
  builder: {
    write: { deny: ["specs/**", "roadmaps/**"] },
    edit: { deny: ["specs/**", "roadmaps/**"] },
    bash: { deny: VERSIONER_ONLY_DENY },
  },

  // Writes and maintains specs only. Git status/log/diff read-only.
  spec: {
    write: { allow: ["specs/**"] },
    edit: { allow: ["specs/**"] },
    bash: { allow: ["git status *", "git log *", "git diff *", "ls *", "find *"] },
  },

  // Maintains roadmaps + spec stubs. Git read-only except for the versioner-only
  // class, which is refused.
  roadmap: {
    write: { allow: ["specs/**", "roadmaps/**"] },
    edit: { allow: ["specs/**", "roadmaps/**"] },
    bash: { allow: ["git *", "ls *", "find *"], deny: VERSIONER_ONLY_DENY },
  },

  // Versioning/commits: git-only bash, minus remote transport — the versioning
  // role's own contract forbids it even here. Write/edit were unruled in the
  // opencode config → prompt for approval here too.
  versionner: {
    bash: {
      allow: ["git *", "ls *", "find *"],
      deny: ["git push *", "git pull *", "git fetch *"],
    },
    askTools: ["write", "edit"],
  },

  // Systematic debugger: test-runner bash, read-only shell inspection, full
  // edit, write prompts. Read-only local git inspection.
  debugger: {
    bash: {
      allow: [
        "git *",
        "make *",
        "npm run test *",
        "npm test *",
        "node *",
        "pytest *",
        "go test *",
        "cargo test *",
        "grep *",
        "sed *",
        "cat *",
        "head *",
        "tail *",
        "awk *",
        "echo *",
        "ls *",
        "find *",
      ],
      deny: VERSIONER_ONLY_DENY,
    },
    askTools: ["write"],
  },

  // Records and maintains horizontal principles in approaches/ theme documents.
  // Write/edit confined to approaches/**, shell limited to read-only git
  // inspection and directory listing. Mirrors the opencode `approach` role.
  approach: {
    write: { allow: ["approaches/**"] },
    edit: { allow: ["approaches/**"] },
    bash: { allow: ["git status *", "git log *", "git diff *", "ls *", "find *"] },
  },
};

/* ── State ─────────────────────────────────────────────────────────── */

let activePersona: string | null = process.env.PI_PERSONA || null;

/* ── Matching helpers ──────────────────────────────────────────────── */

/** "plans/**" → ^plans/.*$ ; "*" → ^.*$ ; "git *" (bash) → ^git(?: .*)? */
function globToRegex(glob: string, forBash: boolean): RegExp {
  if (forBash) {
    // Escape regex specials first ("*" is not in the class, so it survives).
    let pattern = glob.replace(/[.+^${}()|[\]\\]/g, "\\$&");
    // A trailing " *" makes the command suffix optional ("git commit" alone matches).
    const trailing = /\s\*$/.test(pattern);
    if (trailing) pattern = pattern.replace(/\s\*$/, "");
    pattern = pattern.replace(/\*/g, ".*");
    if (trailing) pattern += "(?: .*)?";
    // Prefix match: allows any arguments after the pattern.
    return new RegExp(`^${pattern}`);
  }
  if (glob === "*") return /^.*$/;
  let pattern = glob
    .replace(/[.+^${}()|[\]\\]/g, "\\$&")
    .replace(/\*\*/g, "\u0000")
    .replace(/\*/g, "[^/]*")
    .replace(/\u0000/g, ".*");
  return new RegExp(`^${pattern}$`);
}

function matches(patterns: string[] | undefined, value: string, forBash: boolean): boolean {
  if (!patterns) return false;
  return patterns.some((p) => globToRegex(p, forBash).test(value));
}

/** Normalize a tool path so rules written for relative paths match. */
function normalizePath(path: string): string {
  let p = path;
  if (p.startsWith(process.cwd())) p = p.slice(process.cwd().length);
  p = p.replace(/^[\\/]+/, "").replace(/^\.\//, "");
  return p;
}

/* ── Decision logic ────────────────────────────────────────────────── */

type Decision = { kind: "block"; reason: string } | { kind: "ask"; reason: string } | { kind: "allow" };

function decide(persona: PersonaRules, toolName: string, input: Record<string, unknown>): Decision {
  const path = typeof input.path === "string" ? normalizePath(input.path) : "";
  const command = typeof input.command === "string" ? input.command.trim() : "";

  let rule: PatternRule | undefined;
  if (toolName === "write") rule = persona.write;
  else if (toolName === "edit") rule = persona.edit;
  else if (toolName === "bash") rule = persona.bash;

  if (rule) {
    if (toolName === "bash") {
      if (matches(rule.deny, command, true)) {
        return { kind: "block", reason: `bash command denied for persona "${activePersona}": ${command}` };
      }
      if (rule.allow && !matches(rule.allow, command, true)) {
        return { kind: "block", reason: `bash command not in ${activePersona} allowlist: ${command}` };
      }
    } else {
      if (matches(rule.deny, path, false)) {
        return { kind: "block", reason: `${toolName} to "${path}" denied for persona "${activePersona}"` };
      }
      if (rule.allow && !matches(rule.allow, path, false)) {
        return { kind: "block", reason: `${toolName} to "${path}" not in ${activePersona} allowlist (${rule.allow.join(", ")})` };
      }
    }
    return { kind: "allow" };
  }

  if (persona.askTools?.includes(toolName)) {
    return { kind: "ask", reason: `${toolName} requires approval for persona "${activePersona}"` };
  }
  if (UNRULED_TOOL_DEFAULT === "deny") {
    return { kind: "block", reason: `tool "${toolName}" not allowed for persona "${activePersona}"` };
  }
  return { kind: "allow" };
}

/* ── Extension ─────────────────────────────────────────────────────── */

export default function personaPermissions(pi: ExtensionAPI) {
  pi.on("tool_call", async (event, ctx) => {
    if (!activePersona) return undefined;
    const persona = PERSONAS[activePersona];
    if (!persona) return undefined; // unknown persona → no restrictions

    const decision = decide(persona, event.toolName, event.input as Record<string, unknown>);

    if (decision.kind === "block") {
      if (ctx.hasUI) ctx.ui.notify(decision.reason, "warning");
      return { block: true, reason: decision.reason };
    }

    if (decision.kind === "ask") {
      if (!ctx.hasUI) {
        const reason = `${decision.reason} (blocked: no UI for confirmation)`;
        return { block: true, reason };
      }
      const allow = await ctx.ui.confirm("Permission required", decision.reason + "\n\nAllow?");
      if (!allow) return { block: true, reason: "Denied by user" };
    }

    return undefined;
  });

  pi.registerCommand("persona", {
    description: "Set active persona permission rules",
    argumentHint: "<orchestrator|projectplanner|planner|builder|spec|roadmap|versionner|debugger|sessionchild|approach|off>",
    getArgumentCompletions: (prefix: string) => {
      const names = [...Object.keys(PERSONAS), "off"];
      const filtered = names.filter((n) => n.startsWith(prefix));
      return filtered.length > 0 ? filtered.map((value) => ({ value, label: value })) : null;
    },
    handler: async (args, ctx) => {
      const name = args.trim().toLowerCase();
      if (!name || name === "off" || name === "none") {
        activePersona = null;
        ctx.ui.notify("Persona permissions disabled — full access", "info");
        return;
      }
      if (!PERSONAS[name]) {
        ctx.ui.notify(`Unknown persona "${name}". Available: ${Object.keys(PERSONAS).join(", ")}`, "error");
        return;
      }
      activePersona = name;
      ctx.ui.notify(`Persona "${name}" active — tool permissions enforced`, "info");
    },
  });
}
