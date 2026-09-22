---
name: project-vocabulary
description: Performs full-project vocabulary revision and interactive normalization — reads the vocabulary record and project documents fresh, proposes new rows for uncovered recurring ideas plus agreed-name substitution for covered ones including implemented specs. Use when bootstrapping vocabulary for a new project with no common vocabulary, or when re-evoked on dissatisfaction with the vocabulary or the document normalization afterwards. Never runs spontaneously and never word-by-word.
---

# Project Vocabulary

An evoked full-revision and interactive-normalization pass over all project documents, run by the orchestrator only and loaded only when evoked in exactly two cases — new-project bootstrap with no common vocabulary, or re-evocation on dissatisfaction with the vocabulary or the document normalization afterwards; the record lives in `VOCABULARY.md` and fixes agreed names, the procedure lives here and never duplicates the record.

## When to use

- New-project bootstrap with no common vocabulary: the user asks to bootstrap the vocabulary, in words such as "Bootstrap the project vocabulary" or "We have no common vocabulary yet — normalize the documents".
- Re-evocation on dissatisfaction with the vocabulary or the document normalization afterwards: the user asks to re-run the pass, in words such as "Re-run vocabulary normalization — I am dissatisfied with the vocabulary / the normalization".
- Never on the agent's own initiative: this skill never runs spontaneously and never performs word-by-word incremental upkeep — that upkeep stays orchestrator prose.

## Who executes this

The orchestrator is the sole runner of this skill and the sole proposer of new rows and refinements — only the orchestrator proposes, only the user confirms.

All other drafters (approach, roadmap, spec) are consult-and-apply for reading plus consult-only for proposals: they read the list and adjust expression where a recurring idea is meant, propose nothing, invent no variant silently — candidates surface through the orchestrator to the user.

## Procedure

1. Fresh-read the record (`VOCABULARY.md`) and the project documents fresh from disk — link definitions owned elsewhere with a single optional definition link per row where authoritative, never duplicate exposition owned elsewhere.
2. Propose new rows for uncovered recurring ideas, each row in the frozen three-column shape only — exact header line `| Canonical term | Definition | Definition link |`, and never add columns: column 2 (Definition) is always present with one to three sentences stating what the idea is and when the term applies (a minimal working definition suffices where no crisp fixed definition exists yet — hold the row back only if even that cannot be stated); column 3 (Definition link) is a single optional link to an authoritative definition that already exists elsewhere in the repo, blank when no such home exists — blank is fine.
3. Propose agreed-name substitution for covered ones, including already-implemented specs under the narrow vocabulary-only exception — agreed-name substitution with no meaning change only, user-confirmed per edit; anything meaning-affecting stays under the frozen rules and needs its own order.
4. Seek per-row and per-edit user confirmation with no silent sweep — only the user confirms each row and each edit, history stays in version control, no changelog inside the file.

## Boundaries

- Best-effort with no completeness claim and no machinery: the drift-scanner idea stays dropped, and no grep check discharges the duty.
- Everyday prose untouched: no substitution is ever performed where no recurring idea is meant, and ordinary prose stays the default.
- Orchestrator-only proposals and orchestrator-run skill: fires only in the two decided cases and never spontaneously, never word-by-word.
- Lazy creation and empty start: zero rows is valid input, not a failure — rows accrue only through user-confirmed capture with no seed content and no cross-project import.
- Frozen table design: the record's table design is fixed at exactly three columns under the header `| Canonical term | Definition | Definition link |` — Definition always present, the definition link optional and blank when no authoritative in-repo home exists — and evocations propose rows in this shape only; no other column is ever added, no plain-words expansion column, no appearance or pointer columns.
