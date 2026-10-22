---
modified_date: 2026-10-22
---

# Spec Semantics

## Principle

The positive definition of what a spec *is* lives in the **"Spec semantics"** working-rule bullet of `VISION.md`; this principle links that definition rather than restating it (VISION principle 4) and supplies only its negative boundary and the rationale that holds it.

**No size-based splits.** A spec is never split to fit a size bucket. Size is a minimization objective under two lower bounds: (a) notional conciseness — the "what is this spec?" question stays concisely answerable — and (b) E2E testability — the spec retains an independently demonstrable surface. Minimization stops when either would break.

**Same-level is soft and scoped.** It applies only to siblings in the same roadmap/category, to avoid an epic sitting next to a one-liner. It is a soft expectation, not a gate. Cross-category and cross-roadmap leveling is out of scope.

**Verdicts follow a three-way taxonomy.** A functional spec states its observable surface and the real-complexity QA that exercises it, and is judged by the user. A refactor/testing spec is automatic pass/fail. A documentation change happens only on explicit precise agreement.

**Functional QA has a realism floor.** Void-function mocks are insufficient for QA — they remain fine for unit/regression. QA needs test data as real as possible. This floor is what enables good QA; QA artifacts may be reused at gates but are not automatic testing.

**The freeze is on the described system, not the text.** An implemented spec's described system — its scope, behaviour, constraints, and observable surface — is frozen: a change to it needs an amendment spec. Its text may be revised at any time — a text revision that still describes the same system — while the implementation tag stays on the implementing commit and the maturity score stays frozen. A correction commit that more correctly implements the same described system moves the implementation tag to that commit, with no amendment spec. A false statement about what was implemented is kept for the record with a parenthetical correction beside it, unless an amendment or superseding spec already corrects it. Other factual errors may be corrected directly.

### Why (rationale)

The workflow is AI-driven: the user is absent during development and there is no in-flight negotiation. Front-loaded deliberation — the spec as the finest artifact, the last place where what gets created is deliberately fixed (VISION principle 2) — plus back-loaded approval — the user QA/consent gate (VISION principle 1, user sovereignty) — are therefore load-bearing: what is not deliberately fixed up front cannot be negotiated mid-flight, and what is built is not done until the user judges it.

The obligations are directives over gates: they tell agents how to shape and judge specs, and impose no new mandatory artifact — they constrain the spec the user already writes (VISION principle 7, use what you need).

The rationale is that implemented specs are read as context and history, so the text must stay useful; Git preserves the old wording and the metadata connections preserve the trace, while the described system must not move because a later commit would otherwise re-implement it differently. A correction commit is the implementation catching up to the description, not the description moving, so it is the one case where the tag follows the work without a new spec.

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs all specs in all managed projects using the system outputs, in every prompt variant, independent of any particular project or format. It does not govern this meta-repo itself, which dogfoods the system where applicable — bootstrapping acknowledged. It takes no position on *how* a spec presents its observable surface or QA beyond the floor above and the readability bar in [SO03](../specs/spec_organization/SO03_spec_readability_prompt_imposition.md); readability directives constrain existing sections only and add no artifact.

## Objectives

- Keep specs notional, not sized: no bucket-fitting splits; minimization stops at notional conciseness and E2E testability (VISION's "Spec semantics", linked).
- Keep same-level expectations local and light: soft comparison among siblings in the same roadmap/category only, never a cross-category or cross-roadmap gate.
- Keep verdicts predictable: functional specs carry observable surface plus real-complexity QA for user judgement; refactor/testing specs stay automatic pass/fail; documentation moves only on explicit precise agreement.
- Keep functional QA honest: void-function mocks never count as QA; test data stays as real as possible, so user judgement rests on something real.
- Impose nothing new: constrain the spec the user already writes; no additional mandatory artifact (VISION principle 7).
- Keep implemented specs useful as context: freeze the described system, allow the text to improve, route described-system changes to amendment specs, and let a correction commit move the tag when the implementation is defective.

## Hypotheses

- Notional conciseness and E2E testability are jointly sufficient as lower bounds: a spec that satisfies both is small enough to deliberate and large enough to demonstrate, and further splitting buys nothing.
- Soft, locally-scoped same-level avoids the failure it targets — an epic next to a one-liner — without creating a global leveling bureaucracy.
- The three-way verdict split matches how approval actually works: user judgement where behaviour is observable, automatic checks where nothing observable changes, explicit agreement where words change.
- A realism floor on QA inputs is the cheapest route to trustworthy user QA: real-as-possible data exposes what mocks hide, without requiring automatic testing.
- Directives suffice: agents that shape specs to these boundaries need no gate to enforce them, because the user QA/consent moment catches drift.
- The distinction is judgeable in practice: an author can tell whether a revision changes what a later implementer would build.

## Evidence

- Founding decisions of this theme — the user's rulings of 2026-09-04: no size-based splits, with size as a minimization objective under notional conciseness ("what is this spec?" stays concisely answerable) and E2E testability (independently demonstrable surface); same-level soft and scoped to siblings in the same roadmap/category only; the three-way taxonomy with verdicts (functional with observable surface plus real-complexity QA, user-judged; refactor/testing automatic pass/fail; documentation only on explicit precise agreement); the QA realism floor (void-function mocks insufficient for QA, fine for unit/regression; test data as real as possible; enables good QA; reusable at gates without being automatic testing).
- Concrete QA illustrations from the same rulings, recorded here as evidence only: a real-like document, a real server part, a small local model where relevant — instances of "as real as possible", not requirements in themselves.
- Effort and estimate ground truth belongs to the spec itself as frontmatter metadata: the existing `size:` field is its degenerate form (cf. the planning-document-layers theme); richer estimate fields are future spec-level work. Nothing in this theme adds a sizing artifact or a planning number to any other layer.
- Positive counterpart — the "Spec semantics" working-rule bullet added to `VISION.md` on 2026-09-04: the user's living definition of a spec (a notional unit of change, not a size slice; kept as small as possible under notional conciseness and E2E testability; verdict and documentation rules; soft same-level scoping). The Principle above links that bullet instead of restating it; this theme carries only the negative boundary and rationale around it.
- The user's clarifying ruling of 2026-10-22: an implemented spec freezes the described system, not the text; a text revision may be made at any time; a described-system change needs an amendment spec with its own code; a correction commit that more correctly implements the same described system moves the implementation tag to that commit; and a false statement about what was implemented is kept with a parenthetical correction unless a successor corrects it.
