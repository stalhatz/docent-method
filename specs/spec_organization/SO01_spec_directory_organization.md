---
code: SO01
size: medium
maturity: 9
modified_date: 2026-11-06
approaches: [meta-managed-separation, spec-semantics]
implemented_git_tag: specs/spec_organization/SO01_spec_directory_organization.md/implemented
---

# Spec organization policy for managed projects

## Introduction

Every project steered by this method accumulates specifications (specs): deliberate written records of units of change. A spec's name is its identity — it is carried by the code in its frontmatter (the metadata block at the top of the file), repeated in its filename, and used to tag the commit that implemented it — while its location is how a person or an agent finds it among many. A growing corpus needs both, but it needs them at different times. Identity is needed from the first day, because work starts before the corpus has a shape. Grouping is needed only once the project's vision has settled enough to say what its natural domains are.

A new managed project — one worked through the shipped prompts rather than through this repository — starts before that settled map exists. If the method demands a category for its very first spec, the project must guess its eventual shape from an empty or half-formed vision. Those guesses become folders, codes, and links, and because an implemented spec's identity is frozen together with its implementation tag, undoing them later is expensive and can strand historical tags. The result is rework that teaches a project to postpone capturing work, which is the opposite of what a specification corpus is for.

This policy separates the two needs. It fixes a stable code and filename grammar from the start, lets a project hold its early specs in one clearly marked uncategorized place, and introduces category directories only after the vision discussion is settled, when the agent begins categorizing new specs from that settled vision. It serves the user who navigates the corpus and the agents that draft, plan, prune, and review against it. It is a policy for managed projects; this repository is one instance, not the rule. Its governing themes are [Meta/Managed Separation](../../approaches/meta-managed-separation.md), which keeps meta rules and managed rules distinct, and [Spec Semantics](../../approaches/spec-semantics.md), which supplies the identity and described-system frame.

## Current state

The shipped guidance already defines a code for every spec and keeps specs inside the specs folder, but it is ambiguous about the beginning of a project and about change of location.

- The code grammar currently permits a one- or two-letter category prefix. It does not define what a project does before it has categories at all.
- The directory convention exists only in this unimplemented stub and in this repository's practice; the shipped guidance never mentions category directories. Nothing says when they become mandatory in a managed project or what a legitimate uncategorized state looks like. A project can therefore invent categories before its vision is settled, or place category-shaped codes on flat files.
- Migration is only a blunt sentence saying that existing specs without a code must be migrated. Nothing says whether an existing flat corpus must move, which specs may change identity, or what happens to an implemented spec's code, path, and implementation tag.
- No rule lets a managed project substitute its own scheme, so a project with a different convention has no stated relationship to the default.
- The practical result is that early organization is guessed, and later reorganization risks the one thing the system treats as stable identity: the code and the implementation tag it carries.

Until this rewrite, this document was a stub, so none of the above was policy.

## Target state

### Scope and override

The default policy applies to managed projects. A managed project may declare a different organization scheme in its contribution guide; that declaration wins for that project, and the default does not assert itself over it. A project without such a declaration follows the rules below. This repository dogfoods the policy where it applies; its own layout is evidence of one instance, never the source of the rule.

The policy creates no new document kind, no gate, and no artifact beyond the spec files and category directories it describes.

### Default code grammar

| Element | Rule |
|---|---|
| Default shape | Two uppercase letters followed by two digits — written `LLDD`, for example `AU01`. |
| Letter run | The category mnemonic — the short letter code that names the category. Exactly two letters by default; widen to three or more when the mnemonic needs it (`ABC01`). A single-letter run is not valid. |
| Digit run | The identifier within the category. Exactly two digits by default, starting at `01`; widen to three or more when the category outgrows two (`AB100`). |
| Parsing | A code is read as one maximal leading run of uppercase letters followed by one maximal trailing run of digits. `ABC100` is the letter run `ABC` and the identifier `100`. |
| Forbidden | Lowercase letters, mixed case, hyphens, spaces, and any other separator between the two runs. |
| Filename | The file is named `<code>_<name>.md`. The frontmatter `code:` must equal the filename's leading code exactly; a rename changes both together. |
| Identity | Every spec created under this policy carries a unique code. A code is never reused, including after a spec moves away from it. |

An identifier increases within its category (or within the reserved uncategorized prefix while one is used) and starts at `01`. The default is not a ceiling: three or more letters and three or more digits are valid when the corpus needs them, but neither run may shrink below the default.

### Before the vision is settled

Until the managed project's vision is settled — the point at which its conceptual domains are known well enough to categorize by — new specs are created flat directly inside the specs root under the reserved prefix `UC`, meaning uncategorized. A spec is named and coded in the ordinary way, for example `UC01_<name>.md` with frontmatter `code: UC01`.

`UC` is a holding prefix, not a real domain and not a category directory. It is reserved and never used for a real category. It exists so the code grammar and every code-keyed tool keep working while the project's vision is not settled. While the project is in this state:

- No category directories are created for new work.
- No registry file or central code-to-category table is created.
- The agent does not create categories before the vision is settled.
- The project may remain in this state indefinitely; a vision that never settles is a valid outcome, not a backlog failure.

### After the vision is settled

The vision being settled is simply the point after which new specs are categorized. The mere existence of a vision document, the creation of a roadmap, or time elapsed is not by itself settlement. Settlement means the user has approved the project's vision — the VISION discussion is finished. There is no separate axis-creation step and no category set created at that moment. As each new spec is drafted, the agent chooses its category from the settled vision and places the spec in that category's directory; the directory is created when the first spec for it is drafted. The agent does not ask for approval — categorization is internal organization, not a content decision — and reports the chosen category in its normal output. The category axis is not a separate artifact: it is the accumulated set of categories that appear as specs are categorized, and the directory listing is its record.

### Categorized state

Once the vision is settled, categories appear as specs are categorized. Each category is a directory directly inside the specs root, named in lowercase words joined by underscores (snake case), descriptive of the domain it holds — for example `code_quality` or `agent_governance`.

The immediate directory listing under the specs root is the registry. There is no separate registry artifact and no central table mapping codes to categories in this policy. A spec's letter run is its category mnemonic, and the directory the spec lives in is the authority for that mapping. Within the categorized state, a given prefix identifies one category, not several; a legacy flat spec keeps its historical prefix and location.

New specs after settlement are created inside a category chosen from the settled vision; the category directory is created when the first spec in it is drafted. An uncategorized spec created before settlement may be recategorized only while it is unimplemented. If a spec fits no existing category, the agent creates a new category for that spec from the settled vision; it does not ask, does not leave the spec uncategorized, and does not fall back to `UC`.

### Migration and identity

Migration is not forced. An existing flat or categorized corpus is not swept into the new shape, and a managed project that already uses a different organization is not required to change it.

When an existing spec is next edited, it joins the policy lazily:

- An uncoded spec that is not implemented receives a code: a category code and a matching location if the vision is settled and a category fits, or a `UC` code while the vision is unsettled; if the vision is settled but no category fits, create a new category for that spec from the settled vision.
- An unimplemented uncategorized spec may be recategorized; its code, path, and filename change together, and the old code is retired forever.
- An implemented spec keeps whatever identity it already has — its code if it has one, its path, and its implementation tag — forever. It is never recategorized and its tag is never rewritten.

The normal path is per-spec categorization of new specs; there is no bulk categorization.

Legacy flat specs may therefore sit beside category directories at the specs root; that location is their historical record, not a policy violation. Old implementation tags that point at flat paths remain resolvable history.

### Invalid states and responses

| Situation | Required response |
|---|---|
| A code fails the grammar | Reject it and assign a conforming code before writing the spec. |
| The frontmatter code and filename disagree | Correct both together; never write the mismatch. |
| An implemented spec is proposed for recategorization | Refuse; its code, path, and tag stay as they are. |
| A spec fits no existing category | Create a new category for that spec from the settled vision; do not ask, do not leave the spec uncategorized, and do not fall back to `UC`. |
| Two categories share one prefix | Not allowed; the directory listing is the registry and a prefix identifies one category. |
| A separate registry or central mapping is proposed | Do not introduce it; the immediate directory listing is the registry. |

## Observable surface

- A new managed project's first specs appear flat at the specs root, each carrying a `UC`-prefixed code and a matching filename; no category directories and no registry file appear.
- While the vision is unsettled, the agent creates new specs in that flat uncategorized place without asking the user to choose a category.
- Merely creating a vision document or a roadmap does not trigger categorization. Once the VISION discussion is settled, each new spec appears in the category directory chosen for it, a category directory appears only when its first spec is drafted, and no empty category set appears.
- Once the vision is settled, new specs appear in the category directory chosen for each spec. The immediate directory listing answers where a spec belongs; no central table is maintained.
- Recategorizing an unimplemented uncategorized spec changes its code, path, and filename together, and the old code is not reused. An implemented spec never moves or changes code; its implementation tag continues to point at its own history.
- A spec that fits no existing category causes the agent to create a new category for that spec from the settled vision; the spec is not left uncategorized and is not quietly placed under `UC`.
- A managed project that declares a different scheme in its contribution guide follows that scheme; the default does not override it.
- Invalid code shapes and code-to-filename mismatches do not appear in the corpus.
- Existing flat or categorized projects remain where they are; no bulk migration appears. Old flat-path implementation tags remain resolvable history.
- The shipped specification guidance describes this policy, so a new adopter's behaviour matches these observations.

## QA

The exercise runs on real scratch material: a scratch copy of a real managed project's corpus, or the shipped toy fixture populated with specs taken from a real project. Placeholder text and void-function mocks are not used. Each beat is performed through the shipped prompts and then read back from disk.

1. **Pre-axis bootstrap.** In a scratch project whose VISION discussion is genuinely in progress — a real transcript or a faithful replay — create three real specs: a functional one, a refactor/testing one, and a stub. Confirm all land flat with `UC` codes, matching filenames, no category directories, and no registry file, and that their identifiers do not collide. Then edit an existing uncoded spec and confirm it receives a code lazily rather than through a bulk sweep.
2. **No early categorization.** Create a real vision document and a real roadmap before the vision is settled. Confirm no categorization occurs and new specs remain uncategorized.
3. **Settling and per-spec categorization.** Continue the same scratch project until the user declares the VISION discussion settled. Confirm the agent does not create a category set at that moment. Then draft a new spec and confirm the agent places it in a category directory, creating only that directory, without asking for approval.
4. **Categorized steady state.** Continue from the category the agent created for the new spec. Create a spec that fits a category and confirm it lands there. Create one that fits none; confirm the agent creates a new category for that spec from the settled vision rather than asking, leaving the spec uncategorized, or silently using `UC`. Recategorize an unimplemented uncategorized spec and confirm its code, path, and filename changed together and its old code is not reused. Confirm the immediate directory listing alone answers the registry question and no table or index file was added.
5. **Implemented identity.** In a scratch repository holding an implemented spec on a flat or uncategorized path with a real implementation tag, attempt to recategorize it. Confirm the attempt is refused, the code, path, and tag are unchanged, and the tag still resolves. Read the existing flat-path historical tags in this repository as history, not as something to rewrite.
6. **Grammar extension.** Populate a scratch category with real specs using a three-letter prefix and identifiers widened beyond two digits, such as `ABC01`, `AB100`, and `ABC100`. Confirm the codes parse as one letter run followed by one digit run, the filenames match, and the identifiers are unique. Confirm one-letter, lowercase, mixed-case, and hyphenated forms are rejected. Use real spec content copied from the project, not dummy text.
7. **Override.** In a scratch project, write a contribution guide that declares a different scheme and create specs under it. Confirm the project's scheme is followed and the default does not assert itself.
8. **Cold read.** A reader with no prior knowledge reads the corpus in its uncategorized state and again after categorization, and states after one reading where a new spec would go and why. The answer must match the policy without the reader consulting this spec.
9. **Frozen-fixture harness gate.** Because the shipped specification and roadmap prompts change, run the frozen-fixture harness and keep it green. If the deployment copies change, run the deployment suite as well. No new exercise is required by this spec; if one is added, it follows the harness's existing owner and bounded-extension rules.

The human judge reads the scratch corpus and the prompt changes, and rules whether the policy held: no early categories, categories appear only as specs are categorized, with no upfront category set, `UC` accepted as valid, no forced migration, implemented identity untouched, no registry artifact, and any override respected. QA artifacts may be reused at gates but are not automatic testing.

## Open questions

None remain open.

## Related specs

### Depends upon (if applicable)

- [SO06_implemented_spec_freeze](./SO06_implemented_spec_freeze.md) — Implemented-Spec Freeze (SO06) supplies the described-system freeze, the correction-commit route, and the identity rule this policy relies on for implemented specs. It is implemented, so the dependency is satisfied.

### Enables (if applicable)

- Future corpus work that needs a stable identity and location policy. No spec is currently blocked on this one.

### Extends (if applicable)

- None.

### Supersedes (if applicable)

- None. This is an in-place rewrite of an unimplemented stub, not a supersession of an implemented described system.

### Touchpoints / constraints

- [SO07_spec_drift_pruning](./SO07_spec_drift_pruning.md) — Spec Drift Pruning (SO07) derives its structural check from this policy. The policy change makes flat `UC` specs valid, so the pruning sweep's structural finding needs a correction commit; the consequence is recorded in Technical details.
- [SO02_spec_semantics_prompt_imposition](./SO02_spec_semantics_prompt_imposition.md) — Spec-Semantics Prompt Imposition (SO02) owns the template and taxonomy. This spec adds organization only and does not change that template.
- [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — Frozen-Fixture QA (CQ05) gates the shipped prompt change the implementation requires.
- [Meta/Managed Separation](../../approaches/meta-managed-separation.md) and [Spec Semantics](../../approaches/spec-semantics.md) — the governing themes.

## Technical details

- **Reaches adopters through prompts, not through this repository's specs.** The specs folder is not shipped to managed projects, so this policy is implemented in the shipped prompt surface and in any skill guards that assume a layout. This document is a meta-spec, not a managed artifact. The implementation is prompt text plus one correction commit for the stale skill guard; it adds no deployment change, no registry file, no new frontmatter field, and no new gate.
- **Mandatory prompt updates.** Replace the code-grammar and location guidance in `opencode_agentic/spec.md` (the "Spec codes and filenames" section around lines 42–50, and the stub sentence around line 103) and `pi/prompts/spec.md` (around lines 23–31 and line 84). The current text says a category prefix may be one or two letters and says existing specs without a code must be migrated. The replacement must state the default `LLDD` grammar and its upward extension, remove the one-letter option, define the flat `UC` pre-axis state, name the VISION-settled trigger and per-spec categorization, with no upfront category set, state the category-directory shape and the directory-listing registry, replace forced migration with the lazy rule above, and state the contribution-guide override (the override file is the project's `CONTRIBUTING.md`). Align the roadmap stub sentence at `opencode_agentic/roadmap.md` line 62 and `pi/prompts/roadmap.md` line 31 with the spec agent's section.
- **QA commands.** Run `bash tests/test_cq05_frozen_fixture_qa.sh` because the shipped prompts change; it must stay green. Run `bash tests/test_deployAgentSystem.sh` if the deployment copies change or the deployment shape is in doubt. No new harness exercise is required by this spec; if one is added, it follows the harness's existing owner registry and bounded-extension rules.
- **SO07 correction commit, not an amendment.** `skills/spec-drift-pruning-sweep/SKILL.md` line 44 says a spec directly under `specs/` is its own batch and a structural finding; that conflicts with valid flat `UC` specs. Line 34's "no code" finding stays valid, because `UC` specs carry codes. SO07's described system is unchanged: it derives its structural check from this policy, so the stale line 44 is a defect under the same described system. The correction commit is scoped to line 44 only. The implementation must correct line 44 and move SO07's implementation tag to the correction landing commit with `git tag -f specs/spec_organization/SO07_spec_drift_pruning.md/implemented`, keeping the frontmatter marker in sync and recording the move and its reason in the commit message. No amendment spec is written. This correction is a required implementation step of this policy; it is not performed by this document rewrite, and SO07 and the skill file are read-only in that rewrite. `skills/spec-drift-pruning/SKILL.md` links this spec at line 46 and needs no structural change of its own.
- **Historical flat-path tags.** `specs/approaches/AP01_approaches_directory.md` carries `implemented_git_tag: specs/AP01_approaches_directory.md/implemented`, and `specs/minimal_configuration/MC01_directory_existence_gating.md` carries `implemented_git_tag: specs/MC01_directory_existence_gating.md/implemented` plus `superseded: true`. Both are historical records and stay unchanged; the policy does not rewrite tags to match a later path.
- **Rejected alternative.** Truly code-less flat specs were considered for the pre-axis state and rejected: the reserved `UC` prefix keeps the `LLDD` shape, preserves code as identity, and keeps code-keyed skills working. If implementation uncovers a compelling technical reason to prefer code-less flat specs, surface it to the user as a question rather than adopting it silently.
- **Line numbers drift.** The prompt and skill line references above are for orientation at the time of drafting; re-read the files immediately before implementing.
- **Drafting note on the prior stub.** The stub's narrative of eight flat specs was back-filled and has been dropped. At `8cd7f3a` the reorganization and the code-quality stubs landed together; the parent `19ca9e6` held four flat specs. That history is evidence about this repository, not a rule for managed projects.
