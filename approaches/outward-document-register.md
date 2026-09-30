---
modified_date: 2026-09-29
---

# Outward Document Register

## Principle

These principles govern the writing of **outward-facing documents** — documents the project advertises through: READMEs and other public-facing records a reader meets before entering the project's internal documentation. They constrain what drafting agents write there, and equally how they treat wording the user has already approved. They are expected to recur in every future outward document.

**Pitch and disclaimer never interleave.** The pitch — the claim about what the product is or does — is said fully, with all its explanations. A disclaimer — honesty about the product's state, such as work-in-progress framing or exploratory status — stands alone as its own separate statement, or is omitted entirely. A pitch sentence never carries an inline disclaimer. Honesty about the product's state is stated once, in its own voice, not woven into sales sentences.

**No attention-baiting prose.** The register is informative and pedagogical: plain declarative statements that teach. No rhetorical hooks, no dramatized colloquialisms, no dramatization of factual statements. The test is: would a technical writer of reference documentation accept the sentence?

**Approved wording is carried verbatim.** When the user approves or authors wording — in conversation or by hand-editing — that text is the authority. It is carried into the deliverable exactly as it stands: never paraphrased, never "livened up" by a drafting agent. Hand-edited text is the baseline no rewrite may regress.

**Contrasts name their target or state positively.** If a document contrasts itself against something, it names that thing explicitly. Otherwise it states what it does positively. A document never defines itself by comparison with unnamed abstractions — the reader cannot know what those name.

**No unrecorded jargon.** Project-internal shorthand and compressed keyword phrases are expanded into ordinary words. A term must not be used as if it were recorded vocabulary when it is not. Terms that recur and earn their keep belong in the project vocabulary record, not in silent usage.

### Why (rationale)

Outward-facing documents speak for the project to readers who arrive without the project's context — none of the surrounding documentation that would explain a hedge, a hook, or a shorthand is available to them. Each principle follows from that.

A pitch that carries an inline disclaimer neither sells nor discloses: the claim is undercut before it lands, and the honesty is diluted by flowing through someone else's sentence. Stating the claim fully and the status separately lets each do its own job; honesty stated once, in its own voice, reads stronger than honesty distributed as hedges.

The register is pedagogical because the reader is here to learn what the project is, not to be entertained into it. Dramatization recruits attention the factual content does not earn, and it distorts — a dramatized statement claims more or less than the fact supports.

Carrying approved wording verbatim follows from user sovereignty (VISION principle 1). User-approved or hand-edited text is a decision the user has already made; an agent's paraphrase silently relitigates it. The deliverable's voice is owed to the wording's author, not the wording's transporter.

Unnamed contrasts and unexpanded jargon leave information gaps and substitute attitude for information. A contrast is informative only if the reader knows what it contrasts against; a term is only understood if it is ordinary language or recorded vocabulary. Silent usage of unrecorded shorthand forces the reader to guess — on a README, that guess fails.

### Scope

This is a **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs the register in which the project addresses outward readers, in every outward document, independent of any particular feature or spec.

It governs **how outward documents speak**. It does not govern whether a documentation change happens at all — that verdict belongs to the [spec-semantics](spec-semantics.md) theme's taxonomy. It also does not govern internal working documents (specs, roadmaps, plans, approaches), whose registers are set by their own levels of exposition.

## Objectives

- Keep pitch and disclaimer as separate statements: the claim is said fully, the status framing stands alone or is omitted.
- Keep prose plain, declarative, and pedagogical across all outward documents: no rhetorical hooks, no dramatization of facts.
- Carry user-approved and hand-edited wording into deliverables exactly as it stands; hand-edited baselines never regress.
- Make every contrast name its target; fall back to positive statement otherwise.
- Keep outward documents self-contained in plain language: expand internal shorthand, and send recurring terms to the vocabulary record instead of using them silently.

## Hypotheses

- Separating pitch from disclaimer loses nothing in readability and prevents the flow-breaking hedge; honesty said once in its own voice does more work than distributed hedges.
- The reference-documentation-writer test is a check any author can reliably apply sentence by sentence, so the register needs no tooling to uphold.
- Verbatim carriage is checkable by simple diff against the user's approved or hand-edited text, so it needs no gate to enforce.
- Named contrasts carry the comparison precisely; unnamed abstractions lose the comparison entirely while keeping its attitude.
- A rule of plain language or recorded vocabulary keeps outward documents self-contained, at the cost of a little length that expands abbreviation — a cost readers outside the project cannot otherwise avoid paying.

## Evidence

- Founding decisions of this theme — the user's rulings of 2026-09-29, across the closing of the DO02 README repositioning cycle, recorded as the Principle above. The user's framing: these are horizontal editorial principles expected to recur in every future outward document.
- First instances from the same cycle, recorded here as evidence only:
  - "built as an applied exploration — not a finished product", written as an inline disclaimer inside a pitch sentence, was struck as flow-breaking; the honesty claim belongs in its own statement.
  - "has nothing to do with it" was struck as a rhetorical hook dramatizing a factual statement.
  - "not phase scaffolding or role simulation" was struck: it contrasts against unnamed abstractions a README reader cannot identify.
  - "front door" was struck for the README because it was not a row in `VOCABULARY.md`; "orchestrated opencode tree" was struck in favour of "opencode and pi" — both instances of the plain-language rule.
- First governed document, recorded here as evidence only: the root `README.md`, rewritten and approved by the user under this register on 2026-09-29.
