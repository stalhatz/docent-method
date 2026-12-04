---
modified_date: 2026-12-04
---

# Spec Semantics

## Principle

The positive definition of what a spec *is* lives in the **"Spec semantics"** working-rule bullet of `VISION.md`; this principle links that definition rather than restating it (VISION principle 4) and supplies its negative boundary, the QA boundary around specs, and the rationale that holds them. Its QA portion is revised here: a spec carries no QA section, and this theme owns that boundary rather than deferring it to the bullet.

**No size-based splits.** A spec is never split to fit a size bucket. Size is a minimization objective under two lower bounds: (a) notional conciseness — the "what is this spec?" question stays concisely answerable — and (b) E2E testability — the spec retains an independently demonstrable surface. Minimization stops when either would break.

**Same-level is soft and scoped.** It applies only to siblings in the same roadmap/category, to avoid an epic sitting next to a one-liner. It is a soft expectation, not a gate. Cross-category and cross-roadmap leveling is out of scope.

**A spec's observable surface is its sole, self-contained claim.** It states only what the change makes newly observable. Non-occurrence — what does not happen — is neither observable surface nor QA material. The claim needs nothing else for a reader to judge the change.

**Verdicts follow a three-way taxonomy.** Functional specs are judged by the user, through the orchestrator's post-testing QA routing rather than a section in the spec; refactor/testing specs are automatic pass/fail; documentation changes happen only on explicit precise agreement.

**After automatic testing the orchestrator closes the gap.** It takes the observable surface into account, estimates what automatic testing did not check, and sends that remainder to the QA subagent, scoped to functionality the change newly adds. It works from a bounded, numbered list of that uncovered new functionality, not from a spec's QA section; the QA bridge relays findings on that same list and the hypothesis check uses it too.

**The QA boundary is fixture realism and interpretation, not non-automability.** Work belongs to QA when the fixture cannot be created and torn down reliably inside the repository, when the subject is real or external (live internet, a hosted model), when the run is too slow or unpredictable for an in-repo test, or when the result needs interpretation rather than a plain assertion — a small example project used as a fixture qualifies even where a script could drive it. Work anchored in a stable in-repo fixture belongs to the tester subagent.

**QA survives as a workflow concept, not a spec section.** It lives in orchestration and bridging, with a vocabulary row; it disappears only from spec drafting, whose guidance names it nowhere.

**The QA exercise has a realism floor.** Void-function mocks are insufficient for QA — they remain fine for unit/regression. QA needs test data as real as possible. This floor is what makes the QA remainder trustworthy; QA artifacts may be reused at gates but are not automatic testing.

**The freeze is on the described system, not the text.** An implemented spec's described system — its scope, behaviour, constraints, and observable surface — is frozen: a change to it needs an amendment spec. Its text may be revised at any time — a text revision that still describes the same system — while the implementation tag stays on the implementing commit and the maturity score stays frozen. A correction commit that more correctly implements the same described system moves the implementation tag to that commit, with no amendment spec. A false statement about what was implemented is kept for the record with a parenthetical correction beside it, unless an amendment or superseding spec already corrects it. Other factual errors may be corrected directly.

### Why (rationale)

The workflow is AI-driven: the user is absent during development and there is no in-flight negotiation. Front-loaded deliberation — the spec as the finest artifact, the last place where what gets created is deliberately fixed (VISION principle 2) — plus back-loaded approval — the user judgement gate (VISION principle 1, user sovereignty), now delivered through the orchestrator's post-testing QA routing rather than a section in the spec — are therefore load-bearing: what is not deliberately fixed up front cannot be negotiated mid-flight, and what is built is not done until the user judges it.

The obligations are directives over gates: they tell agents how to shape and judge specs, and impose no new mandatory artifact — they constrain the spec the user already writes (VISION principle 7, use what you need).

The QA boundary follows the work, not the timing or the spec kind: a stable in-repo fixture is reliably inside an automatic test, while real, external, slow, or interpretive work needs a person or verifier, so routing by that boundary keeps the two disjoint and stops the handed checklist expanding to the whole described surface.

The rationale is that implemented specs are read as context and history, so the text must stay useful; Git preserves the old wording and the metadata connections preserve the trace, while the described system must not move because a later commit would otherwise re-implement it differently. A correction commit is the implementation catching up to the description, not the description moving, so it is the one case where the tag follows the work without a new spec.

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs all specs in all managed projects using the system outputs, in every prompt variant, independent of any particular project or format. It does not govern this meta-repo itself, which dogfoods the system where applicable — bootstrapping acknowledged. It takes no position on *how* a spec presents its observable surface beyond the readability bar in [SO03](../specs/spec_organization/SO03_spec_readability_prompt_imposition.md); readability directives constrain existing sections only and add no artifact. It also governs the QA workflow around specs — the orchestrator's post-testing gap analysis, the fixture/interpretation boundary, and the bridge's handed-list contract — as orchestration concerns, not as spec content.

## Objectives

- Keep specs notional, not sized: no bucket-fitting splits; minimization stops at notional conciseness and E2E testability (VISION's "Spec semantics", linked).
- Keep same-level expectations local and light: soft comparison among siblings in the same roadmap/category only, never a cross-category or cross-roadmap gate.
- Keep verdicts predictable: functional specs state only their newly observable surface and are user-judged through the orchestrator's post-testing QA routing; refactor/testing specs stay automatic pass/fail; documentation moves only on explicit precise agreement.
- Keep the spec's claim singular and self-contained: the observable surface states only newly observable behaviour, with no QA section and no non-occurrence.
- Route QA by fixture realism and interpretation, not non-automability: stable in-repo fixtures to the tester; real, external, slow, unpredictable, or interpretive work (including a toy fixture) to QA; always from the orchestrator's bounded numbered list.
- Keep the QA exercise honest: void-function mocks never count as QA; test data stays as real as possible, so the QA remainder rests on something real.
- Impose nothing new: constrain the spec the user already writes; no additional mandatory artifact (VISION principle 7).
- Keep implemented specs useful as context: freeze the described system, allow the text to improve, route described-system changes to amendment specs, and let a correction commit move the tag when the implementation is defective.

## Hypotheses

- Notional conciseness and E2E testability are jointly sufficient as lower bounds: a spec that satisfies both is small enough to deliberate and large enough to demonstrate, and further splitting buys nothing.
- Soft, locally-scoped same-level avoids the failure it targets — an epic next to a one-liner — without creating a global leveling bureaucracy.
- The three-way verdict split matches how approval actually works: user judgement where behaviour is observable (delivered through the orchestrator's post-testing QA routing, not a spec section), automatic checks where nothing observable changes, explicit agreement where words change.
- Excluding non-occurrence from the surface and the handed list keeps judgement on what the change newly adds, rather than expanding the checklist to the whole described surface.
- Fixture realism and interpretation are a workable boundary: a stable in-repo fixture is reliably testable, while real, external, slow, or interpretive work needs a person or verifier, so the two routes stay disjoint.
- A realism floor on QA inputs is the cheapest route to trustworthy QA: real-as-possible data exposes what mocks hide, without requiring automatic testing.
- The distinction is judgeable in practice: an author can tell whether a revision changes what a later implementer would build.

## Evidence

- The founding decisions of this theme are the user's rulings: a spec is never split to fit a size bucket; size is minimized under notional conciseness and E2E testability, so the "what is this spec?" question stays concisely answerable and the surface stays independently demonstrable. Same-level is soft and scoped to siblings in the same roadmap or category. Verdicts follow a three-way taxonomy — functional (user judgement), refactor/testing (automatic), documentation (explicit agreement) — with the functional leg's QA-in-spec contract revised by the later ruling below. The QA realism floor requires test data as real as possible; void-function mocks are fine for unit and regression but insufficient for QA, and QA artifacts may be reused at gates without becoming automatic testing.
- Concrete QA illustrations from the same rulings, recorded here as evidence only: a real-like document, a real server part, a small local model where relevant — instances of "as real as possible", not requirements in themselves.
- The user's confirmed ruling of 2026-12-04: a spec carries no QA section and the spec-drafting guidance names QA nowhere; the observable surface is the sole, self-contained claim, states only newly observable behaviour, and excludes non-occurrence as neither surface nor QA material. After automatic testing the orchestrator estimates what was not checked and routes that remainder, scoped to newly added functionality, to the QA subagent — from a bounded numbered list, not a spec section. The boundary is fixture realism and interpretation, not non-automability: real or external fixtures (live internet, a hosted model), runs too slow or unpredictable for an in-repo test, and results needing interpretation belong to QA, a small example project used as a fixture qualifies, and work anchored in a stable in-repo fixture belongs to the tester. QA survives as a workflow concept in orchestration and bridging, with a vocabulary row, and disappears only from spec drafting. The earlier QA-in-spec contract was carried by frozen specs, which are not edited here; any described-system amendment is routed under the freeze rule above.
- Effort and estimate ground truth belongs to the spec itself as frontmatter metadata: the existing `size:` field is its degenerate form (cf. the planning-document-layers theme); richer estimate fields are future spec-level work. Nothing in this theme adds a sizing artifact or a planning number to any other layer.
- Positive counterpart — the "Spec semantics" working-rule bullet added to `VISION.md` on 2026-09-04: the user's living definition of a spec (a notional unit of change, not a size slice; kept as small as possible under notional conciseness and E2E testability; verdict and documentation rules; soft same-level scoping). The Principle above links that bullet instead of restating it; this theme carries only the negative boundary and rationale around it. Its QA clause is revised by the 2026-12-04 ruling recorded above.
- The user's clarifying ruling of 2026-10-22: an implemented spec freezes the described system, not the text; a text revision may be made at any time; a described-system change needs an amendment spec with its own code; a correction commit that more correctly implements the same described system moves the implementation tag to that commit; and a false statement about what was implemented is kept with a parenthetical correction unless a successor corrects it.
