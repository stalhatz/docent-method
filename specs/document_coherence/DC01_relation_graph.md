---
code: DC01
size: small
modified_date: 2026-10-22
---

# Relation graph

## Introduction

VISION principle 3 says: when a document changes, the documents it relates to should be checked for coherence. That raises the first question — **how do you know which documents are related, without reading everything?** Today's answer is "scan the corpus," which is exactly the cost that makes checks skippable. AP01 proved the trick once: a single flat, greppable frontmatter list (`approaches:`) makes a whole relation class answerable by one grep. DC01 generalizes that proof to *all* document relations: typed edges (`depends_on`, `enables`, `extends`, `relates`) declared in each document's frontmatter at write-time, forward declared in-file, reverse lookup by `grep -l` returning filenames only. Two hard constraints: the format stays grep-queryable and **no materialized indexes, ever** (derive at query time, never materialize what you can regenerate); and since we define the format, the spec **ships the exact commands** agents run to query it.

## Current state

Relations exist only as inline prose links inside documents, plus the one structured exception — AP01's `approaches:` field on specs/roadmaps/project plans (implemented). "What relates to X?" currently requires a corpus-wide read.

## Target state (sketch)

- Typed edges (`depends_on`, `enables`, `extends`, `relates`, `supersedes`) as flat frontmatter lists alongside `code` / `modified_date` / `approaches:`.
- Forward edges declared in-file at write-time; reverse lookup via `grep -l` returning filenames only.
- Hard constraint: frontmatter stays grep-queryable — **no materialized indexes, ever** (derive at query time, never materialize what you can regenerate).
- Deliverable includes the canonical query-recipe **command sheet** (forward-edge read, reverse-edge `grep -l`, stamp comparison) in exact, agent-runnable form — we define the format, we ship the commands.
- Approaches carve-out: approach documents stay **non-declaring** — economy rationale only (downstream `approaches:` declarations + one-grep reverse lookup make upstream declaration a redundant, drift-prone duplicate).
- Migration: existing living docs get edge frontmatter; implemented docs' metadata is in scope too (described-system/text rule: the described system is frozen, the text may be revised).

## Open questions

1. **Edge typology.** Are `depends_on` and `enables` both needed once grep gives the reverse, or one typed form `relates: [path (kind)]`?
2. **Managed-document definition.** Which kinds carry edges (VISION, roadmaps, specs, plans, approaches — code? READMEs?).
3. **Migration list.** Enumerate docs receiving edges (implemented docs' metadata in scope).
4. **`supersedes`** — edge or prose?
5. **Estimate metadata** — the spec is ground-truth for its own effort/estimate ([planning-document-layers](../../approaches/planning-document-layers.md); `size:` is the degenerate form). Does DC01's frontmatter format define a richer estimate field (story points / person-hours / whatever the user's plan consumes), and how does the plan read it?

## Related specs

Edges below are prose links; structured frontmatter edge fields arrive when DC01 itself lands — this spec defines them.

### Depends upon (if applicable)
None.

### Enables (if applicable)
- DC02 (duties traverse declared edges), DC03 (graph is the scan substrate), DC04 (edge-matching at the chokepoint), DC05 (edges gain section endpoints).

### Extends (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — generalizes the `approaches:` greppable-edge precedent to all managed-document pairs; AP01's mechanisms referenced, not redescribed (VISION principle 4).

### Supersedes (if applicable)
None — new scope carried on the old DC01 code slot by user decision 2026-09-04.

## Technical details

None yet — stub.
