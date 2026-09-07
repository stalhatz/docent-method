---
code: SO03
size: medium
modified_date: 2026-09-08
approaches: [spec-semantics, planning-document-layers]
implemented_git_tag: specs/spec_organization/SO03_spec_readability_prompt_imposition.md/implemented
---

# Spec readability prompt imposition

## Introduction

A spec is read by people, not only by the agents that act on it. The user judges finished work against the spec at the approval moment, and a future maintainer meets an old spec knowing nothing beyond what the text itself teaches. When a spec is written in shorthand only its author can decode — bare identifiers, file ranges, and compressed private terms standing in for explanation — both readers are locked out: approval becomes guesswork and history becomes noise.

The shipped drafting prompts already constrain what a spec must contain, but they do not yet demand that it be readable by a stranger. This spec closes that gap: it imposes readability rules on the spec drafting prompts so that every spec teaches its own problem before assuming any project knowledge, speaks of behaviour in plain notional terms, expands every term it uses, and leaves its demonstrable claim legible without chasing references.

This spec extends the locked Spec-Semantics Prompt Imposition (SO02) without reopening it: SO02 fixed where concrete references may live and what an Introduction must be; this spec tightens those rulings into an enforceable readability bar, driven by a real corpus of violations.

## Current state

The drafting prompts constrain spec structure but not spec legibility. A spec can satisfy every existing structural rule while remaining undecipherable to a human reader meeting it cold: its Introduction can open with a function name and a file range, its behavioural sections can lean on identifiers the reader has never seen, and its prose can compress meaning into invented shorthand no dictionary holds.

A recent corpus from a managed voice-assistant project shows the failure in the wild. Across ten specs, Introductions routinely open with code rather than with the problem: one begins with a bare function name plus a line range and a closure count; another opens on duplicated code patterns with file ranges; a third opens on three disagreeing sources named by file and line. One spec still carries the template's placeholder question as its entire Introduction, undrafted. The pattern is consistent: the texts suppose a reader who already holds the whole project in mind, instead of serving as the building blocks of that understanding. Exact evidence is quoted under Technical details, where concrete references belong.

The same corpus proves the bar is attainable: one spec opens with a plain statement of the problem — a fresh copy of the project cannot be built because the recipe depends on files that are never committed — with no code at all in its opening. Same pipeline, same project, fully legible cold. The prompts should demand that standard everywhere rather than receive it by accident.

## Target state

The imposition covers the spec drafting prompt surface only: the `spec.md` template guidance and surrounding prose in all three variant trees, with the `opencode/` variant carrying the wording interleaved in its existing shared spec-semantics subsection per the established convention (no new top-level sections, twins kept in sync). This is a directive over prompts the project already ships: no new section, no new gate, no new artifact.

Wording constraints apply to every delta below: say **QA-enabling** / **real-complexity QA exercise** / **enabling good QA** (theme language). Do not write "QA-demonstrating". No framework comparisons.

### 1. Low-context pedagogical Introduction

- The Introduction opens with the need restated in first-principles terms: who the change serves, and what problem or opportunity motivates it.
- The opening states what is at stake in words a reader with no prior project knowledge understands.
- Project-local framing follows the opening and adds prior decisions, review findings, and neighbouring work.
- The Introduction teaches project understanding as a building block for a newcomer.
- The Introduction serves a reader who meets the project cold.

### 2. Notional behavioural prose with anchors in Technical details

- Current state, Target state, Observable surface, and QA describe roles, properties, and behaviour: what a part does, what breaks, what changes and for whom.
- Each behavioural section evokes an anchor notionally, by what the anchor does.
- All concrete file, symbol, schema, and line references appear in Technical details.
- Each bare range and line number appears in Technical details.
- The behavioural sections carry the QA exercise through notional allusion, with each exact location waiting below. This carries forward limb B of the locked imposition as allusion in place of an anchor above.

### 3. Expanded plain-words language

- The first use of any shorten-able term spells the term in expanded plain words.
- Each short form enters with an explicit introduction and continues only where reuse follows.
- Every spec code appears alongside its spec name, reaffirming the locked citation rule as a readability requirement rather than a greppability one.
- Ratified theme language stands as shared vocabulary: wording settled in the vision or the approach themes counts as common ground, not private shorthand.

### 4. Self-contained demonstrable claim

- Observable surface plus QA together carry the whole demonstrable claim.
- Each sentence in those sections reads clearly from the page alone.
- A reader grasps the claim after a single reading on the page itself.
- Related-specs links offer context-only tracing toward neighbours. This carries forward limb A of the locked imposition from structural self-containment to sentence-level legibility.

### 5. Sequencing and parity

The deltas are hand-rolled across the three variant trees now and migrate into the Prompt Single Source of Truth (CQ04) generator if and when that work lands; the generator must preserve these rules unchanged. Parity is required: a rule exists only when present in all applicable variants, with the `opencode/` embedded twin kept in sync per the existing convention.

## Observable surface

What changes is the shipped drafting guidance itself: every `spec.md` variant carries the four readability rules as template guidance and surrounding prose. What follows from it is visible in every newly drafted spec: the Introduction opens with a problem a stranger can grasp, the behavioural sections speak of roles rather than locations, every term arrives expanded, and the demonstrable claim reads end to end without leaving the page. A reader unfamiliar with the project can state what a new spec wants and why after a single reading.

## QA

The exercise that enables good user judgement of the surface above is a cold reading over real material: take a real violating Introduction from the corpus evidence below, redraft it under the new prompts, and ask a reader with no project context whether the redraft teaches the problem on its own. The mechanical check beneath — grepping every variant for each rule's marker phrase — is necessary but explicitly insufficient, because no grep judges legibility. QA artifacts may be reused at gates but are not automatic testing.

## Open questions

1. **Hard rule or soft guidance?** Are the four rules hard requirements, where a violating spec is returned for rewrite, or soft guidance left to reviewer judgement? The proposal leans hard for the Introduction opening and the reference confinement, soft for prose style — but this needs an explicit ruling.
2. **Enforcement scope.** Should the rules live in the drafting prompts only, or should reviewer and orchestrator prompts also gain a readability check at the approval gates?
3. **Corpus examples in the prompt.** Should the prompt illustrate each rule with a before-and-after redraft drawn from the voice-assistant corpus, or stay example-free so a horizontal prompt never pastes project-local content?
4. **Existing corpus.** Are the ten violating specs rewritten under the new bar, or grandfathered with the rules applying to new specs only?

## Related specs

### Depends upon (if applicable)

None — the locked Spec-Semantics Prompt Imposition (SO02) and the settled vision and approach sources are prior decisions, not pending work.

### Enables (if applicable)

None yet.

### Extends (if applicable)

- [SO01_spec_directory_organization](./SO01_spec_directory_organization.md) – same category; Spec Directory Organization (SO01) fixed where specs live, this spec constrains how readably they are written.
- [SO02_spec_semantics_prompt_imposition](./SO02_spec_semantics_prompt_imposition.md) – Spec-Semantics Prompt Imposition (SO02) is locked and untouched; this spec tightens its self-containment, confinement, citation, and Introduction limbs into a readability bar.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) – Prompt Single Source of Truth (CQ04) is mechanism, not content: its generator must preserve these rules unchanged when it absorbs the hand-rolled deltas. Sequencing constraint only.
- [MC01_directory_existence_gating](../minimal_configuration/MC01_directory_existence_gating.md) – Directory Existence Gating (MC01) edited the same prompt files; this spec must preserve its gating unchanged.
- [DC01_relation_graph](../document_coherence/DC01_relation_graph.md) – Relation Graph (DC01) may generalize the Related-specs edge format; this spec keeps link syntax unchanged and takes no position on frontmatter edges.

## Technical details

- **Parity map.** x3 means `opencode_agentic/`, `opencode/`, `pi/prompts/`. The `opencode/` variant carries the wording interleaved inside its existing shared spec-semantics subsection (Readability-bar paragraphs alongside template guidance), not as new top-level sections, to avoid reshaping that variant's prompt architecture; the twins stay mutually in sync.
- **Grep verification.** Each rule must be verifiable by grepping the shipped trees for a stable marker phrase in every applicable variant: the Introduction opening requirement, the confinement of concrete references to Technical details, the expanded-plain-words rule, and the no-chasing legibility of the demonstrable claim. A missing variant is a failed imposition; a present marker with an illegible prompt is a failed rule, caught only by the cold-reading QA above.
- **No new artifact.** Per the spec-semantics theme these are directives over existing prompts: no new mandatory document, gate, or harness.
- **Corpus evidence (concrete anchors).** The live-loop split spec opens its Introduction with a bare function name, a file range of some three hundred lines, and a closure count (`specs/reliability/RE02_live_loop_split.md:11-17`). The helper-deduplication spec opens on repeated code patterns with three file ranges (`specs/hygiene/HY02_dedupe_helpers.md:10-16`). The canonical-run spec opens on three disagreeing sources named by file and line (`specs/build-run/BR02_canonical_run.md:14`). The same code-first opening pattern recurs in the whisper-removal, config-centralization, watcher-hardening, service-unit, and reproducibility specs. The test-harness spec carries the template's placeholder question as its whole Introduction (`specs/testability/TE01_test_harness.md:10-11`). The positive counterexample is the fresh-clone build spec, whose Introduction states the problem with no code in its opening (`specs/build-run/BR01_fresh_clone_build.md:11-14`). All paths are relative to the voice-assistant project; line numbers are illustrative, not load-bearing.
- **Locked boundary.** Spec-Semantics Prompt Imposition (SO02) stays implemented and immutable: this spec adds a readability bar beside its §8 limbs and must not alter, restate, or contradict any of them.
