---
name: stub-specs-table
description: Lists all stub specs in a table (spec code, name, roadmap, motivation, open questions). Use when reviewing planned work that still needs elaboration.
---

# Stub Specs Table

Produce a table of all stub specs — planned specs that have been noted down but not yet elaborated.

## When to use
- "Show me the stub specs"
- "Which specs are still stubs?"
- "What still needs to be elaborated?"

## Who executes this
This skill is executed by the **spec agent** (the orchestrator delegates the request to it).

## What is a stub spec
A stub spec is a planned spec with only a title, a one-sentence motivation, and a link to the roadmap that demands it. It marks a need without over-specifying. Typically only the `# Introduction` (and sometimes `# Current state`) are filled in.

## Procedure

1. Scan the `specs/` folder.

2. Identify stubs:
   - No `implemented_git_tag` in frontmatter (not implemented).
   - Not `superseded`.
   - Minimal content: only `# Introduction` (and maybe `# Current state`); missing/empty `# Target state`, `# Open questions`, `## Related specs`.

3. For each stub, extract:
   - `code` (e.g. `AU03`; if missing, derive from the filename prefix).
   - Title.
   - Which roadmap(s) demand it (from the introduction text or cross-references).
   - The stated motivation (one sentence).
   - Any open questions already hinted at (if present).

4. Build the table:

   | Spec code | Spec name | Roadmap(s) | Motivation | To elaborate: open questions to answer |

5. Order by roadmap priority (roadmaps with active focus first), then by code.

6. Present the table. Add a one-line takeaway: e.g. *"N stubs; the most urgent to elaborate is `<code>` because ..."*.
