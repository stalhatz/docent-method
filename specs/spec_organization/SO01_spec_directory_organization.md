---
code: SO01
size: small
maturity: 6
modified_date: 2026-09-16
approaches: []
---

# Spec directory organization

## Introduction

Specs are grouped into category directories under `specs/`, named after the full category name of the two-letter code prefix. The `XXYY` code convention (introduced in commit `31b6240`) defines the code and the filename prefix, but not where the file lives: until now all specs sat flat in `specs/`. With the code-quality roadmap adding four `CQ` specs at once, the flat structure became crowded and the natural grouping by category became obvious. This spec formalizes the directory organization so the layout is a documented convention rather than an accident of history.

## Current state

`specs/` contains eight files flat: `AP01_approaches_directory.md`, `CQ01`–`CQ04`, `DC01_document_coherence.md`, `DM01_discovery_moments.md`, `MC01_directory_existence_gating.md`. The `XXYY` code convention exists (code in frontmatter, code-prefixed filename) but no directory-grouping convention. The spec agent prompt (`opencode_agentic/spec.md`) says specs live in the `specs/` folder and use `XXYY_<name>.md` filenames, without mentioning subdirectories.

## Target state

Each spec lives at `specs/<category>/XXYY_<name>.md`, where `<category>` is the full name of the two-letter code's category:

| Code prefix | Category | Directory |
|---|---|---|
| AP | approaches | `specs/approaches/` |
| CM | communication | `specs/communication/` |
| CQ | code quality | `specs/code_quality/` |
| DC | document coherence | `specs/document_coherence/` |
| DM | discovery moments | `specs/discovery_moments/` |
| DO | outward docs | `specs/outward_docs/` |
| EL | event log | `specs/event_log/` |
| MC | minimal configuration | `specs/minimal_configuration/` |
| NS | non-interactive sessions | `specs/non_interactive_sessions/` |
| PI | pi parity | `specs/pi_parity/` |
| SO | spec organization | `specs/spec_organization/` |
| VS | versioning | `specs/versioning/` |

New categories create new directories. The convention applies to stub specs and full specs alike. Relative links between specs use `../<category>/` prefixes.

## Open questions

1. **Spec-agent prompt update.** Should the spec agent prompt be updated to create specs in category directories, and how does the agent determine the category for a new spec (from the code prefix, or a registry)?
2. **Category naming.** How are category names standardized (singular vs plural, underscore vs space, e.g. `code_quality` vs `code-quality`)?
3. **Category registry.** Is the code→category mapping maintained in one place (e.g. this spec's table), or derived mechanically from the code prefix?
4. **Migration of managed projects.** Does the convention apply to managed projects' existing flat `specs/` folders, or only to new specs?
5. **Historical references.** Implemented specs carry `implemented_git_tag` values containing the old flat path (e.g. `specs/AP01_approaches_directory.md/implemented`); are those left as historical records?

## Related specs

### Depends upon (if applicable)
None.

### Enables (if applicable)
None yet.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.