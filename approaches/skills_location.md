---
modified_date: 2026-08-29
---

# Skills Location

## Principle

This system deploys its analysis skills to the cross-harness `.agents/skills` location (the Agent Skills convention), NOT to a runtime-specific path (e.g. not `.opencode/skills` or `.pi/skills` exclusively). This keeps the skills tree portable across agent harnesses and prevents it from being forked per runtime.

### Why (rationale)

`.agents/skills` is the broadest shared skill path among major harnesses — opencode, pi, OpenAI Codex, Cursor, and GitHub Copilot all read `.agents/skills/` natively. Deploying there once serves every harness; deploying to a single runtime's private path would force the skills tree to be duplicated and maintained per runtime. Portability across harnesses is the goal, and a single shared parent directory is the simplest way to achieve it without forking.

The skill *format* is defined by the formal Agent Skills specification (agentskills.io / github.com/agentskills/agentskills). The spec scopes to the skill format, not the parent folder; the `.agents/` parent directory is a de-facto / emerging standard shared by the harnesses named above.

### Scope

This is a **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it constrains where this system places its own deployable skills assets, independent of any single feature or spec. Any script or process that installs, copies, or publishes this system's skills must target `.agents/skills`.

## Objectives

- Skills are deployed once to `.agents/skills` and usable by every harness that reads that path.
- The skills tree is never forked per runtime (no separate `.opencode/skills`, `.pi/skills`, etc. copies of the same content).
- Deployment targets the cross-harness location for both user-level (`~/.agents/skills`) and project-level (`<dir>/.agents/skills`) installs.

## Hypotheses

- At least the major named harnesses read `.agents/skills/` natively, so a single deployment covers them without per-runtime branches.
- Keeping a single shared skills tree lowers maintenance cost versus maintaining parallel per-runtime copies.

## Evidence

- CQ01 (deployment-script redesign, user-directed 2026-08-28) is the first spec that implements this principle: it deploys `./skills` → `~/.agents/skills` for the user target and `<dir>/.agents/skills` for the project target, rather than to a single runtime-private path.
