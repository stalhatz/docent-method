---
name: non-interactive-session
description: Runs the user-requested unattended session workflow: proposes a spec set against four axes, pre-creates one branch per spec, spawns one fresh runtime session per spec sequentially, and walks accept/amend/discard on return. Use when the user asks for a non-interactive session, an away/autonomous run, or an unattended run of a set of specs. Never raised on the agent's own initiative.
---

# Non-Interactive Session

An on-demand procedure that executes a small, user-approved set of specs unattended and returns the results for judgment. The capability is orchestrator-driven: the interactive orchestrator acts as the run parent. It lands only in the orchestrator-bearing variants (and the shared skill deployment they read); a variant with no orchestrator has no parent to run it. This is an instance of the Opt-In Skills theme.

## When to use
- The user asks for a non-interactive session, an away run, an autonomous run, or an unattended run of a set of specs (any equivalent wording).
- Never on the agent's own initiative: the orchestrator **never proposes a session**, opens no session offer, and writes no session opt-out flag. Selection begins only after the user asks.

## Who executes this
The interactive orchestrator (the orchestrator role) is the run parent — the session in which the user asked and approved the mandate. Each per-spec child runs under the dedicated session-child persona, launched by the runtime's launch command. Both are irreducible per-variant pieces supplied in each in-scope variant's prompts/config; this skill references them by role and never restates them.

## Procedure

### 1. Entering
A session starts only because the user asks, then approves its mandate. The orchestrator never proposes a session; there is no session-invitation moment and no session opt-out flag. No scheduler and no timer belong here: the run ends when the set reaches a terminal state, not at a clock time. A return mid-run takes precedence: stop spawning and begin the return flow with whatever is already terminal.

### 2. Selecting the set
Propose a small ordered set, seeded from a roadmap's selected scenario, the selection skills' candidate landscape, or the user's own list; pushback flows both ways. Present per-spec rationale against the **four axes**, applied with judgment rather than mechanical scoring:

- **Elaboration maturity** — read the spec's `maturity` field; the per-session threshold is part of the mandate; a spec below it is excluded with a stated reason; a spec missing the field is a drafting failure, not admitted until scored.
- **Size** — read from each spec's own `size:` ground truth, never duplicated into a session plan.
- **Declared dependence** — every declared dependency is satisfied, and no member may depend on another member's unapproved work.
- **Test-suite maturity** — the project's tests covering the affected behaviour are mature enough that the run's verification is trustworthy.

The axes are normative as considerations; their relative weight stays judgment, presented with rationale. The user explicitly approves the set, its order, and the shared line of development. Subject to the axes the selection aims to maximize the set. The set is an execution selection, not a roadmap, and is scope-bounded: exactly the approved specs; mid-run discoveries go to the return report as candidates.

### 3. The mandate and branch pre-creation
On approval, pre-create one line of work per spec, all cut from the shared branch, named `ns/<YYYY-MM-DD>-<session-slug>/<NN>-<CODE>`. The **branch list is the mandate** in material form and its order; there is no session manifest. Nothing runs before approval.

### 4. Executing the run (parent role)
Sequentially per spec: check the tree is clean and on the shared branch; check the tree out onto the spec's branch and name that branch in the spawn command; spawn one fresh runtime instance of the session child using this runtime's launch command, detached with an exit-status file; poll. Hold no spec content — only branch names, process/exit state, and terminal marks. On child exit, read git metadata to find the next non-terminal branch and repeat until all terminal or the run stops.

**Dead-child rule:** no terminal mark → respawn the same spec once; a second death → park it (write the reason into the branch's session notes, and have the `Versionner` record the parked mark as a branch commit) unless branch or git state looks suspect, in which case stop on environment-integrity doubt. The shared branch receives no implementation work and no merges while the run is live. A parked spec keeps its last coherent state, its reason in the branch's session notes, and the run continues. Stop only on environment-integrity doubt.

### 5. Suppressing interaction
No discovery offers, no durable opt-out flag writes, no horizontal-decision capture, no user-facing completion messages. Candidates noticed go into the session notes of the spec being worked. Do not write to the spec while planning or building; after verification and before the branch commit the child makes one consolidation pass, writing back only findings that risk major repercussions to the settled spec such that the whole process would need to retrigger, and keeping every other finding in the plan or the builder's work. The return report lists every change and each hypothesis that did not hold.

### 6. Recording progress
State is the branch list, not a manifest. Progress is the commits plus the terminal mark; the working record is the session-notes section in the spec's own file on its branch. The branch list is the resumption anchor: a fresh interactive session reads it and continues from the first non-terminal branch, with no new selection round and no re-approval.

### 7. Returning
Present the session report under Layered voice (what completed, what parked and why, the margin amendments, the hypotheses that did not hold, the candidates noticed, and the suggested exercise per spec), then walk the specs one at a time, re-entering the normal reporting/judging steps (report → user E2E → repair → wrap-up, resuming the discovery moments at each wrap-up). Verdicts:

- **accept** — the actor is the `Versionner`, never the parent: the orchestrator's mandatory landing duty is to refresh the planning documents on the branch first (`roadmaps/` and `PROJECT_PLAN.md` when they exist, through the roadmap and projectplanner roles), and the `Versionner` commits them in branch-commit mode; then land the accepted work by squash like any other spec branch: commit the work with the normal implementation marker (freezing the spec) and its tag **on the squash commit** — this re-scopes the frozen `git merge --no-ff` default — with the squash body naming the `ns/…` branch, and strip the branch-only session notes before the squash commit forms, so they never reach the shared branch and are deleted with the branch automatically with no question asked (an explicit user request to keep them is the only path by which they survive — keeping them on the branch before landing); landed on the spot, one by one.
- **amend** — repairs on the spec's own line of work, judge again, the verdict question returns.
- **discard** — remove the line of work (`git branch -D`), nothing merged; the planning documents stay untouched.

A parked spec is surfaced with its reason and its options. Close with a short summary of accepted/amended/discarded/parked plus the candidates noticed.

## Pinned conventions
The shared grammars live here once; each child persona points at this skill rather than restating them.

- **Branch grammar:** `ns/<YYYY-MM-DD>-<session-slug>/<NN>-<CODE>` — the session-slug is approved in the mandate, with an ordinal fallback for same-day runs; `<NN>` is the zero-padded position in the approved order.
- **Terminal marks** (greppable, in the final commit message body): `NS-TERMINAL: completed-pending-judgment` or `NS-TERMINAL: parked`. The parent reads only git metadata, never spec content.
- **Session notes:** append `## Session notes (non-interactive session)` to the spec's file on its branch, opening with a machine-readable `NS-STATUS: completed-pending-judgment|parked`, then labelled entries for the parked reason, the hypotheses that did not hold, the run commentary, and the candidate observations. The section is run state, not spec assertions; the accept step deletes it automatically and asks nothing.

## Runtime-specific pieces (per variant; never restated here)
The dedicated session-child persona and its permissions, the command that launches it, the versionner branch-commit mode, and the runtime permission deltas live in each in-scope variant's prompts/config. Reference them by role.
