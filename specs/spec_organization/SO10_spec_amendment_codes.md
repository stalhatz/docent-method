---
code: SO10
size: medium
maturity: 10
modified_date: 2026-12-08
approaches: [spec-semantics, meta-managed-separation, runtime-idiom-parity]
implemented_git_tag: specs/spec_organization/SO10_spec_amendment_codes.md/implemented
---

# Amendment-spec codes: a suffixed identity for specs that amend one other spec

## Introduction

A spec's code is its identity. It appears in the frontmatter, in the filename, in every cross-reference, and in the git tag that records what was implemented; it is never reused, so it points at exactly one unit of change and its history forever. Identity alone, however, is not orientation. A reader who meets a code learns where a spec sits and roughly when it was written, but not what it does. In a corpus that accumulates amendments, that gap is paid by every future reader: the relationship between an amendment and the spec it amends lives only in the body of the file, so it must be opened to be discovered, and an agent choosing what to read next cannot route by code.

The opportunity is to let the code state the role. An amendment belongs to a family that already has a code; giving it that code plus a suffix makes the family visible at a glance, keeps the amended spec's identity untouched, and costs no new artifact. This serves the people and agents who read, draft, route, and prune specs, and the users who approve changes to already-implemented work. The stake is navigability under a rule that deliberately makes identity permanent: when codes cannot be recoded, the only way to improve them is to make the next one carry more meaning.

Project-locally, the two halves of this idea are already owned. [Spec Directory Organization](./SO01_spec_directory_organization.md) (SO01) fixes the base grammar — one maximal uppercase letter run followed by one maximal digit run — and explicitly forbids lowercase letters. [Implemented-Spec Freeze](./SO06_implemented_spec_freeze.md) (SO06) establishes the amendment-spec route for a change to an implemented spec's described system, and says the amendment has "its own code", but leaves the shape of that code open. The corpus shows the cost: Non-Interactive Sessions (NS01) is amended by Park Condition Removal (NS02) and Late Consolidation of Spec Write-Back (SO08), and QA Scope and Dead-Reference Purge (SO09) amends Implemented-Spec Freeze (SO06); none of those codes says which spec it belongs to. The governing themes are [Spec Semantics](../../approaches/spec-semantics.md), which fixes the described-system frame, [Meta/Managed Separation](../../approaches/meta-managed-separation.md), which makes this a policy reaching managed projects through shipped prompts, and [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md), which requires the change in every prompt tree.

## Current state

- A spec's code is a **base code**: one maximal leading run of uppercase letters followed by one maximal trailing run of digits (`SO06`, `ABC100`). The default is two letters and two digits, either run may widen, and neither may shrink below the default. The filename is `<code>_<name>.md`, and the frontmatter code must match the filename prefix exactly.
- Lowercase letters, mixed case, hyphens, spaces, and every other separator are invalid in a code. A code parser reads the trailing digit run and treats anything after it as invalid, so `SO06a` is rejected today.
- The three shipped spec-drafting prompt trees carry this grammar in substance: `opencode_agentic/spec.md`, `opencode_v2/spec.md`, and `pi/prompts/spec.md`.
- Amendment specs already exist under SO06, but they take ordinary base codes from the category's next free identifier. An amendment may even live in a different category from its base, because nothing ties it to the amended spec's directory. A reader cannot tell from `NS02` that it amends `NS01`, nor from `SO09` that it amends `SO06`.
- The shared spec drift pruning skills already produce report-only amendment proposals with "a proposed code", but no rule defines the shape of that code: `skills/spec-drift-pruning/SKILL.md` and `skills/spec-drift-pruning-sweep/SKILL.md`.
- No code in the corpus uses a lowercase suffix, and no document proposes one. This spec is the first.

## Target state

### Amendment code grammar

The grammar has two forms.

| Form | Rule |
|---|---|
| Base code | The existing grammar: one maximal uppercase letter run followed by one maximal digit run (`SO06`, `ABC100`). |
| Amendment code | A base code followed by exactly one lowercase letter from `a` to `z` (`SO06a`, `ABC100a`). |

A spec's code is either a base code or an amendment code. Only an **amendment spec** may carry an amendment code; every other spec carries a base code.

An **amendment spec** is a spec that cites exactly one other spec across its `## Supersedes` and `## Extends` sections. The count is of distinct cited specs: citing the same spec in both sections still cites one, and citing two or more distinct specs keeps a base code. The citation relationship is the one SO06 defines; this spec adds only the code shape.

The base code of an amendment code is the code of the family it belongs to, with any suffix removed. A spec amending `SO06a` belongs to the `SO06` family and takes the next letter there, not a second suffix (`SO06b`, never `SO06aa`). The suffix is not part of the letter run or the digit run: the letter run remains the base's category mnemonic and the digit run remains the base's identifier.

The two forms cannot collide: a base code ends in a digit, an amendment code ends in a lowercase letter. A code that ends in an uppercase letter, in a digit after a suffix, or in more than one suffix letter is invalid.

### Choosing the suffix letter

- The **family** is every spec sharing one base code, whatever depth of amendment chain produced it.
- The letter is the **first free letter in ascending order** from `a` to `z`. A letter is not free if any spec in the family has ever used it, including a retired or superseded spec: codes are never reused, so a used letter stays used forever. Skipping to a later letter while an earlier one is free is invalid.
- There is **one counter per family, regardless of depth**: after `SO06a` exists, the next amendment of the family is `SO06b`, whether it cites `SO06` or `SO06a`.
- A suffixed code is claimed when the spec file is first written. Two drafts of the same family cannot share a code; the later one takes the next free letter.
- After `z` is used, the **family is closed**. The next amendment of that lineage takes a fresh base code in the same category — the next free identifier for the same letter run, under the ordinary grammar — and still cites the spec it amends under `## Supersedes` or `## Extends`. It remains an amendment spec; it simply cannot express its role in the suffix. The closed family never reopens.

### Location

An amendment spec lives in the **same directory as the spec it amends**. Its letter run is the base's category mnemonic, so the code and the directory continue to agree. For example, an amendment of Non-Interactive Sessions (NS01) is `NS01a` in `specs/non_interactive_sessions/`, even if its subject would otherwise belong elsewhere. A `UC` family stays flat at the specs root while the vision is unsettled.

An amendment spec is not independently recategorized. If an unimplemented base moves under the lazy rule, its unimplemented family moves with it and the old codes are retired; an implemented base and its family never move.

### Identity, filename, and implementation tag

- A suffixed code is unique and **never reused**, including after the family closes or the spec is superseded. It retires like any other code.
- The filename is `<code>_<name>.md`, with the suffixed code as the prefix (`NS01a_<name>.md`), and the frontmatter code matches it exactly.
- The implementation tag keeps the established `<spec_path>/implemented` shape, so it names the suffixed path, for example `specs/non_interactive_sessions/NS01a_<name>.md/implemented`. The base spec's tag never moves when an amendment lands; the amendment gets its own tag on its own landing commit, per SO06.
- The supersession markers are unchanged: an amendment that replaces the original's described system cites it under `## Supersedes`, and the original gains `superseded: true` and a `## Superseded by` citation; an amendment that leaves the original in force cites it under `## Extends`.

### Retroactivity

The convention applies to specs first written after it is in force. Existing specs are never recoded, renamed, or retagged: existing amendment specs such as Park Condition Removal (NS02), Late Consolidation of Spec Write-Back (SO08), and QA Scope and Dead-Reference Purge (SO09) keep their base codes, and every implemented spec keeps its identity regardless. The spec that introduces the convention was written under the pre-existing grammar and keeps its base code; no bootstrap recoding occurs.

### Invalid forms

| Form | Why it is invalid |
|---|---|
| `SO06A` | The suffix must be lowercase. |
| `SO06aa` | Exactly one suffix letter is allowed. |
| `SO06a1` | The suffix must trail the base code, after the digit run. |
| `SO06-a`, `SO06 a`, `SO 06a` | No separator is allowed anywhere in a code. |
| `so06a` | The base must be uppercase. |
| `SO06z` while any of `a`–`y` is free in the family | The letter must be the first free one. |
| `SO06a` reused after retirement | Codes are never reused. |
| `SO06a` on a spec citing no spec, or two or more distinct specs | Only an amendment spec may carry a suffix. |
| `SO07a` on a spec citing `SO06` | The family must match the cited spec's base code. |

## Observable surface

- A new spec that amends exactly one other spec appears with a code made of that spec's base code plus the first free lowercase letter, and its filename carries the same prefix: amending `SO06` yields `SO06a`, and the next amendment of the family yields `SO06b`.
- An amendment spec appears in the directory of the spec it amends, so `NS01a` appears under `specs/non_interactive_sessions/` beside `NS01`.
- A spec citing two or more distinct specs under `## Supersedes` or `## Extends` keeps an ordinary base code, as does a spec citing none.
- After `SO06z`, the next amendment of that lineage appears with a fresh base code in `specs/spec_organization/`, still citing the spec it amends; no `SO06aa` form ever appears.
- A suffixed code is never reused: a retired amendment's letter is not reassigned, and no second spec ever carries it.
- An amendment's implementation tag names its suffixed path; the amended spec's tag continues to point at its own implementing commit.
- Existing specs are unchanged: `NS02`, `SO08`, `SO09`, and every implemented spec keep their codes, filenames, and tags.
- The shipped spec-drafting guidance in all three prompt trees states the two forms, the amendment-only restriction, the location rule, the first-free-letter rule, and the family-closing rule; the two shared pruning skills propose suffixed codes for amendment proposals.
- Invalid forms do not appear: no uppercase suffix, no double suffix, no suffix before the digit run, no skipped letter, no reused code, and no suffix on a non-amendment.

## Open questions

None remain open. The suffix sequence, the location rule, retroactivity, and the definition of an amendment spec are settled by the user's ruling; the remaining details follow from them.

## Related specs

### Depends upon (if applicable)

- [SO06_implemented_spec_freeze](./SO06_implemented_spec_freeze.md) — Implemented-Spec Freeze (SO06) supplies the amendment-spec route, the supersession markers, and the tag semantics this naming convention attaches to. It is implemented, so the dependency is satisfied.

### Enables (if applicable)

- Future corpus navigation and pruning work that benefits from reading a spec's role from its code. No spec is currently blocked on this one.

### Extends (if applicable)

- [SO01_spec_directory_organization](./SO01_spec_directory_organization.md) — Spec Directory Organization (SO01) owns the code grammar. This spec adds exactly one form to it: a base code plus one trailing lowercase letter, reserved for amendment specs. SO01 stays in force for everything else; its frozen text is not edited, and this spec is the amendment that carries the extension.

### Supersedes (if applicable)

- None.

### Touchpoints / constraints

- [SO07_spec_drift_pruning](./SO07_spec_drift_pruning.md) — Spec Drift Pruning (SO07) derives its structural checks from the directory and grammar policy and its amendment proposals carry a proposed code; the convention must be reflected in that proposal shape.
- [SO09_qa_scope_and_dead_reference_purge](./SO09_qa_scope_and_dead_reference_purge.md) — QA Scope and Dead-Reference Purge (SO09) is an example of the current practice this spec leaves untouched: an amendment that took a fresh base code.
- [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — Frozen-Fixture QA (CQ05) gates the shipped prompt change this spec requires.
- [CQ07_opencode_v2_deployment](../code_quality/CQ07_opencode_v2_deployment.md) — OpenCode V2 Deployment Track (CQ07) owns the `opencode_v2/` tree, which is one of the three prompt trees this spec updates.
- [Spec Semantics](../../approaches/spec-semantics.md), [Meta/Managed Separation](../../approaches/meta-managed-separation.md), [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) — the governing themes.

## Technical details

### Prompt surfaces and anchors

| Surface | Anchors at drafting time | Change |
|---|---|---|
| `opencode_agentic/spec.md` | L48–57 (code grammar section), L38 (amendment bullet), L147 (template `code:` placeholder) | State the two code forms, the amendment-only restriction, the location rule, the first-free-letter rule, and the family-closing rule. |
| `opencode_v2/spec.md` | L48–57, L38, L147 | The same semantics as the orchestrated tree. |
| `pi/prompts/spec.md` | L25–34, L15, L124 | The same semantics in pi's idiom. |

The three trees must carry the same semantics; their local line offsets and surrounding idiom may differ. The template placeholder may stay `code: LLDD`, because the base form is the default and the grammar section is the authority.

### Required prompt wording

The grammar section currently says lowercase is invalid and that a code parses as an uppercase run plus a digit run. The replacement must say, in substance:

- A code is a base code, or a base code followed by exactly one lowercase letter; the suffixed form is used only by a spec that amends exactly one other spec.
- The suffix letter is the first free letter of the family, ascending; one family counter is shared at every depth; after `z` the family closes and the next amendment takes a fresh base code in the category.
- An amendment lives beside the spec it amends; a `UC` family stays flat until the vision settles.
- A suffixed code is never reused, its filename prefix is the full code, and its implementation tag follows the same path-based shape.
- A spec citing two or more specs under `## Supersedes` or `## Extends` keeps a base code.

The shipped prompts are self-contained for managed projects: they state the rule directly and do not name this spec or any other document of this repository. Marker phrases for a grep check: `amendment code`, `base code`, `first free letter`, `exactly one lowercase letter`, `family is closed`.

### Skill surfaces

- `skills/spec-drift-pruning/SKILL.md` L37 and the report-shape paragraph around L70: an amendment-spec proposal's "proposed code" follows this convention when the proposal amends exactly one spec.
- `skills/spec-drift-pruning-sweep/SKILL.md` L56: the corpus report's amendment proposals carry the same kind of code.
- Neither skill gains a validator or a new mode; the change is one clause each, consistent with their report-only boundary.

### Parsing and validation

A validator strips at most one trailing lowercase letter, then applies the existing base parse to the remainder. Everything else stays forbidden: lowercase inside the base, mixed case, more than one suffix letter, a suffix before the digit run, and any separator. Tooling that matches codes should therefore not use a bare `[A-Z]{2}[0-9]{2}` shape as the whole grammar; the fixtures that do so are test-local and are outside this change.

### SO01's frozen text and its QA

SO01 is implemented and frozen; its text is not edited. Its QA exercise that confirms lowercase, mixed-case, and hyphenated forms are rejected remains as the record of the system before this amendment: the amendment carves out exactly one form, a single trailing lowercase letter on an amendment code, and every other lowercase form stays rejected. No parenthetical correction is added, because SO01's statement was true of the system it described and this amendment is its successor under `## Extends`.

### Tag and metadata mechanics

The existing convention is unchanged: `implemented_git_tag` holds `<spec_path>/implemented` and the matching tag is created on the commit that implements the described system. A suffixed code simply appears in the path, for example `specs/spec_organization/SO06a_<name>.md/implemented`. Git tags are case-sensitive, so the tag must reproduce the code's case exactly. The base spec's tag stays on its own implementing commit; the amendment's tag sits on the amendment's landing commit, per SO06 and Spec Branch Landing (VS02).

### Retroactivity and bootstrap

No migration and no bulk sweep: existing codes, filenames, and tags are historical records and are not rewritten. The convention governs specs first written after it is in force, so the introducing spec keeps its own base code. The versionner needs no change: it derives tag names from spec paths and does not parse the code grammar.

### QA harness gate

Because the change edits shipped prompts, the Frozen-Fixture QA (CQ05) harness runs via `bash tests/test_cq05_frozen_fixture_qa.sh` before the work is presented as done. If a golden assertion legitimately flips because the grammar text changed, it is extended under the harness's existing bounded-extension mechanism, never weakened or deleted. The deployment suite runs if the deployed copies change.

### No new artifact or gate

The amendment code is a naming convention over the existing spec artifact. It adds no new document kind, frontmatter field, registry, or checker; the rule is a directive in prompts and skills, following the "Directives over gates" working rule.

### Category and roadmap notes

New code `SO10` in `specs/spec_organization/`: SO01–SO04 and SO06–SO09 exist, SO05 is retired and never reused, so `SO10` is the next free identifier. No roadmap claims this spec; the document-coherence roadmap is a touchpoint through SO06's amendment route, but this spec adds no roadmap row.
