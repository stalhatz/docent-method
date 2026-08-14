---
name: code-style-review
description: Reviews the committed code at HEAD for style consistency (naming, formatting, conventions) against project standards. Use to assess consistency before planning work that touches the codebase.
---

# Code Style Review

Assess whether the committed code at HEAD follows the project's style conventions. Clean-slate review: inspects the current committed state, not uncommitted changes; findings feed a new design or scheduling cycle (style/consistency specs, tooling plans).

## When to use
- Before planning a large feature that will touch many files — to know if conventions are stable enough to build on.
- When a codebase mixes styles and you want to plan a consistency effort (linting, formatter, style guide spec).
- As a lighter complement to the quality review.

## Who executes this
The **orchestrator** runs it, delegating code reading to exploration subagents as needed. Read-only.

## Procedure

1. **Determine the project's style standards**
   - Look for: linter/formatter config (eslint, prettier, ruff, black, gofmt, etc.), `.editorconfig`, a style guide in docs, or established patterns in the code itself.

2. **Select scope**
   - Whole codebase, or the area owned by a spec/roadmap.

3. **Review the code at HEAD on:**
   - **Formatting**: indentation, line length, quotes, semicolons, spacing — consistent?
   - **Naming**: files, functions, variables, classes, CSS/DB identifiers — follow a single scheme?
   - **Structure**: import order, folder layout, export conventions, error-handling idiom.
   - **Conventions**: use of language idioms, framework patterns, logging, comments/docblocks.

4. **Rate consistency**: per area, **Consistent / Mostly consistent / Inconsistent**.

5. **Build a findings table:**

   | Area | Standard (source) | Finding | Extent (files/lines) | Auto-fixable? |

6. **Conclude with design/scheduling implications:**
   - If mostly consistent → note the de-facto standard to document in a style spec.
   - If inconsistent → propose a consistency effort: a style-guide spec + linting/formatting configuration plan.
   - Distinguish **auto-fixable** (formatter) from **manual** (naming/structure) work.

7. **Output**: the table + a consistency verdict + a ranked list of candidate follow-ups (style spec, tooling plan, manual cleanup plan).
