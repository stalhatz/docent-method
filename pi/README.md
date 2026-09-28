# pi-workflow-agents

Pi package porting the opencode agent workflows from this repo
(`~/Dev/agents/opencode_agentic/`) to pi.

- **`prompts/`** — the nine persona instructions as pi prompt templates:
  `/orchestrator`, `/projectplanner`, `/planner`, `/builder`, `/spec`,
  `/roadmap`, `/versionner`, `/debugger`, `/sessionchild`
- **`extensions/persona-permissions.ts`** — enforces each persona's tool
  permissions at runtime (pi has no built-in per-agent sandbox)

## Install

```bash
pi install /home/stalhatz/Dev/agents/pi     # local path (no copy, live from this repo)
# or, once this repo has a remote:
pi install git:github.com/<you>/agents
```

Then restart pi (or `/reload`). Prompt templates show up in `/` autocomplete;
the extension registers a `/persona` command.

## Usage

Each persona = a prompt template + a permission profile, wired together with
aliases:

```bash
alias pi-orchestrator='PI_PERSONA=orchestrator pi'        # /orchestrator
alias pi-projectplanner='PI_PERSONA=projectplanner pi'    # /projectplanner
alias pi-planner='PI_PERSONA=planner pi'                  # /planner <req>
alias pi-builder='PI_PERSONA=builder pi'                  # /builder <plan>
alias pi-spec='PI_PERSONA=spec pi'                        # /spec
alias pi-roadmap='PI_PERSONA=roadmap pi'                  # /roadmap
alias pi-versionner='PI_PERSONA=versionner pi'            # /versionner
alias pi-debugger='PI_PERSONA=debugger pi'                # /debugger <symptom>
```

Or switch mid-session: `/persona planner` (`/persona off` = full access).
Start the persona with its template, e.g. type `/planner <requirement>`.

## Permission rules (per persona)

| Persona          | write / edit                                   | bash                                              |
|------------------|------------------------------------------------|---------------------------------------------------|
| orchestrator     | edit: all; write: asks                         | `git`, `pi`, `make`, `npm run test`, `pytest`, `go test`, `cargo test`, `ls`, `find` |
| projectplanner   | `roadmaps/**`, `PROJECT_PLAN.md`             | `git`, `ls`, `find`                               |
| planner          | `plans/**`                                     | `git diff/log/show/status`, `ls`, `find`          |
| builder          | all except `specs/**`, `roadmaps/**`           | all except `git commit`                           |
| spec             | `specs/**`                                     | `git status/log/diff`, `ls`, `find`               |
| roadmap          | `specs/**`, `roadmaps/**`                      | `git`, `ls`, `find`                               |
| versionner       | write/edit: asks (unruled in opencode config)  | `git`, `ls`, `find`                               |
| debugger         | edit: all; write: asks                         | `git`, `make`, `npm run test`, `pytest`, `go test`, `cargo test`, `ls`, `find` |
| sessionchild     | all (write/edit anywhere)                      | all except `git checkout/switch/merge/rebase/push` |

Semantics (same as opencode frontmatter):

- `allow` list present → only matching values allowed, everything else blocked
- only `deny` present → matching values blocked, all else allowed
- unruled tools → `UNRULED_TOOL_DEFAULT` (default `"allow"`; set to `"ask"`/`"deny"` to tighten)
- `askTools` → interactive confirm in the TUI, fail-safe block in `-p`/`json` mode
- path patterns are globs (`plans/**`) matched against cwd-relative paths
- bash patterns are prefix matches (`git commit *` also blocks `git commit --amend`)

**To change permissions, edit the `PERSONAS` table at the top of
`extensions/persona-permissions.ts`** — that single table is the config.

## Test

`npm test` (or `node test.cjs`) loads the extension through pi's own jiti
loader and simulates tool calls for every persona rule — 82 assertions
covering allow/deny paths, bash prefix matching, and the ask/confirm path.

## Porting notes (differences from opencode)

- `mode`, `temperature`, `color` frontmatter is dropped — pi controls
  temperature/thinking via `/settings` and thinking levels.
- `webfetch` rules are dropped: pi ships no webfetch tool (add a web skill if
  needed).
- Subagent references (`@explore`, `task`, `glob` tools) don't exist in pi;
  the templates keep the wording but each persona runs as its own top-level
  session. Pass state between them via files (`specs/`, `plans/`, ...).
- `/orchestrator` (the primary agent) got one added section, "Working in pi":
  it delegates by directing you which persona to run next, or does small steps
  itself within its own permissions.
- `permission` blocks are enforced by the extension, not declared in the
  templates.

## Skills

The workflow skills (spec/roadmap analysis + code review) live in the repo
root `skills/` and are installed to `~/.agents/skills`, which pi loads
globally (same location opencode uses). Run `./deployAgentSystem.sh pi` to
install them, then use `/skill:<name>` or let pi load them on demand.
