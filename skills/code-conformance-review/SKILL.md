---
name: code-conformance-review
description: Reviews the committed code at HEAD for conformance against its specs. Use before planning new work, to check the implementation matches what the specs describe.
---

# Code Conformance Review

Verify that the committed code at HEAD conforms to what its specs mandate. This is a clean-slate review: it inspects the current committed state (not uncommitted changes) and its findings feed a new design or scheduling cycle.

## When to use
- Before planning the next spec, to know whether past implementations actually delivered what their specs promised.
- When a spec is marked implemented but you suspect drift between spec and code.
- As input for a new round of design: conformance gaps often become new specs or plan items.

## Who executes this
The **orchestrator** runs it, optionally delegating the code reading to the **debugger** or an exploration subagent. Read-only: never modify code.

## Procedure

1. **Select the scope**
   - Optionally filter by a given spec code (e.g. `AU01`) or a roadmap.
   - Default: all implemented specs (frontmatter has `implemented_git_tag`).

2. **For each spec under review:**
   - Read the spec: `# Target state`, requirements, tables, constraints, `## Related specs`, `## Technical details`.
   - Locate the implementation it refers to (git tag `implemented_git_tag`, code paths named in the spec or obvious from the project layout).
   - Read the code at HEAD.

3. **Check each spec provision against the code:**
   - For every stated requirement / behaviour / interface / error condition, determine: **Implemented as specified** / **Partially implemented** / **Missing** / **Implemented differently (deviation)**.
   - Look for behaviour in code that the spec does not describe (out-of-scope additions) — note but do not necessarily flag as a violation.

4. **Build a conformance table:**

   | Spec | Provision | Status | Evidence (file:line) | Notes |

5. **Conclude with design/scheduling implications:**
   - **Deviations** that are clearly better than the spec → propose updating the spec (they become spec revisions).
   - **Missing / partial provisions** → these are gaps: propose either a new spec (if scope grows) or a plan item under the existing spec.
   - **Out-of-scope additions** → flag for the spec agent to decide: integrate, remove, or accept.

6. **Output**: the table + a short verdict per spec (`conforms`, `conforms with deviations`, `non-conforming`) + a list of candidate follow-up specs/plan items.
