---
name: code-quality-review
description: Reviews the committed code at HEAD for code quality (readability, maintainability, structure, test quality). Use before planning refactoring or new features to assess technical debt.
---

# Code Quality Review

Assess the quality of the committed code at HEAD. Clean-slate review: inspects the current committed state, not uncommitted changes; findings feed a new design or scheduling cycle (e.g. refactoring specs, maintenance roadmaps).

## When to use
- Before planning a new feature, to know whether the code you will build on is in good shape.
- When you want to size the technical debt of a module or the whole codebase.
- As input for a refactoring spec or a technical-debt roadmap.

## Who executes this
The **orchestrator** runs it, delegating code reading to the **debugger** or exploration subagents as needed. Read-only.

## Procedure

1. **Select scope**
   - A specific area (module, package, service) or the whole codebase.
   - If a spec is involved, focus on the code it owns.

2. **Review the code at HEAD on these axes:**
   - **Readability**: naming, comments, function length, single responsibility.
   - **Structure**: layering, cohesion, coupling, dependency direction.
   - **Duplication**: copy-paste, repeated logic that should be shared.
   - **Robustness**: error handling, edge cases, input validation.
   - **Test quality**: coverage of critical paths, meaningful assertions, no tests that only assert implementation details.
   - **Dead code / tech debt markers**: TODO/FIXME/HACK density, unused exports, deprecated patterns.

3. **Rate each axis** per area: **Good / Acceptable / Needs work / Blocking**.

4. **Build a findings table:**

   | Area | Axis | Rating | Findings (file:line) | Effort estimate (S/M/L) |

5. **Conclude with design/scheduling implications:**
   - Issues that **block** new work → must be addressed first (propose a plan item or spec).
   - Issues that **hurt** but don't block → candidates for a refactoring spec or a technical-debt roadmap.
   - Positive signals → note what to preserve / standardize on.

6. **Output**: the table, an overall quality verdict per area, and a ranked list of candidate follow-up specs/plan items (most impactful / least effort first).
