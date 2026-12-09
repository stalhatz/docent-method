---
modified_date: 2026-12-05
---

# Document Intention

## Principle

Every document has an **intended character** — what it is for. This theme classifies documents by that intention, not by their topic or format, and states the general frame; the specifics of each document kind stay in their own themes.

**Approaches declare development intention.** An approach entry states how we deal with a matter: a stance that binds what agents do until the user changes it. It does not report what was seen, and it does not expire when the world changes — it holds because the user adopted it, and it stops holding only when the user changes it.

**Logs declare realities.** A research log declares the reality of **the world**: what was found, when, and from where; newer information supersedes earlier entries. The project event log declares the reality of **the project's own history**. Both are descriptive, and a finding never binds an agent by itself. The event-log spec is separate and deferred: the event log shares the log character and differs in domain, and this theme takes no position on its implementation.

**Vertical documents split by lifecycle state, not by kind.** It is *not* the case that all specs, roadmaps, and plans reflect the codebase. A **completed** spec or roadmap aims to reflect the code or project state as faithfully as possible — the frozen described system. A **non-completed** spec, roadmap, or project plan prescribes how the code or project state should evolve. Their differing levels are preserved: the **project plan** carries global order and constraints, the **roadmap** a capability and its ordered specs, the **spec** one unit of change. Lifecycle state, not document kind, decides which side of the record/prescription line a vertical document sits on.

**Two tests settle which kind a sentence is.** *"Would this sentence still hold if the outside world changed tomorrow?"* If no, it belongs in a log. *"Does it bind what an agent does until the user changes it?"* If yes, it belongs in an approach. **A finding never binds an agent by itself.**

**A finding that suggests changing an approach does not itself change one.** The log keeps the finding; the conflict is surfaced to the user with a proposed resolution — update, supersede, merge, or deviate-with-sign-off; only the user decides. If confirmed, the `approach` subagent performs the `draft`, `extend`, or `restructure`, or a vertical, feature-scoped consequence routes to the `spec` subagent. The log may add a one-way pointer to the theme; the approach never points back to the log.

**A research-log entry lands through presentation and agreement.** The researcher drafts the entry, shows the draft to the user, and asks *"do you agree?"* before it lands. This beat belongs to that workflow; the finding is still not a *decision*, and the distinction in [questions-worth-asking](questions-worth-asking.md) still holds.

**Selection is evidence in an approach and content in a log.** A concrete tool choice or incident recorded in an approach is subordinate to the principle it evidences. In a log the finding is the content itself.

### Why (rationale)

The method holds that documents carry both a prescriptive and a descriptive role, and that concrete tool selections appear only as evidence that a principle was applied (VISION principle 5; the approaches-layer spec AP01: "principles, not tool choices"). This theme supplies the general frame for that distinction across document kinds and links the themes that own each kind's specifics rather than restating them (VISION principle 4). It is a frame about intention, not a new document kind and not a taxonomy of topics.

**Binding is what makes an approach a constraint layer.** Approach documents exist to constrain and guide agents. If their entries were observations, an agent would have to re-derive its duty from the state of the world on every read, and the consult-and-comply duty would have nothing stable to comply with. A stance that holds until the user changes it is the unit that can play that role.

**A declared reality's authority is its domain and its time.** A research finding is contingent on the outside world, so a change in that world can invalidate it — which is exactly why the first test assigns it to a log, where newer information may supersede it. The project event log declares a different reality, the project's own history, and is likewise descriptive; its spec is separate and deferred, so this theme borrows only its character and takes no position on how it is implemented. Letting a finding bind an agent by itself would smuggle a changing reality into a layer meant to stay stable (VISION principle 5, horizontal–vertical separation). Git still owns document history: a log's "when" is the finding's provenance, not a revision record of the document.

**Lifecycle state, not kind, decides a vertical document's character.** The same document kind declares different things at different points in its life. While work is outstanding, the spec, roadmap, and project plan say how the code or project *should* evolve; once the work is complete, the spec and roadmap describe the system as it *is*, faithfully, under the freeze their own themes define. Treating all vertical documents as mirrors of the codebase would erase the prescription that unfinished work needs; treating them all as prescriptions would erase the record that finished work owes. Each keeps its own level of exposition — global order and constraints, a capability with ordered specs, one unit of change — and the levels' specifics belong to VISION's working rules and to [planning-document-layers](planning-document-layers.md), not here (VISION principle 4).

**Only the user can move a finding across the boundary, because a finding is not a decision.** User sovereignty (VISION principle 1) is untouched: every approach change still originates from the user. Research logging additionally has a presentation/agreement beat — the researcher drafts, shows the draft, and asks "do you agree?" before it lands. That beat is a workflow step, not a reclassification of the act: a recorded finding remains a record rather than a decision, which is the distinction [questions-worth-asking](questions-worth-asking.md) protects. Surfacing an approach conflict with a proposed resolution keeps the decision with the user without discarding a useful finding.

**The pointer is one-way because the approach must stand alone.** Its content reads as if it could have fallen from the sky. A back-pointer would make a durable stance depend on a mutable record, and would make the approach's authority look like it came from the log rather than from the user.

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs the intended character of documents across all managed projects, all themes, and every prompt variant, independent of any particular feature or format.

It governs **what a document is for** and **how a finding may cross into an approach**. It is the general frame, so it does not restate the specifics owned elsewhere: what a spec is and how it freezes belongs to [spec-semantics](spec-semantics.md) and VISION principle 2; how outward documents speak to [outward-document-register](outward-document-register.md); what a roadmap may and may not date to [planning-document-layers](planning-document-layers.md); the levels themselves to VISION's working rules. Documents link, they do not duplicate (VISION principle 4). It takes no position on the implementation of the project event log, whose spec is separate and deferred; it only records that the event log shares the descriptive log character and differs in domain.

## Objectives

- State the intended character of each document kind: approaches declare development intention, logs declare realities, vertical documents declare by lifecycle state.
- Keep every approach entry declarative: a stance that binds agents until the user changes it.
- Keep both logs descriptive: research logs declare world findings with when and from where, newer information superseding; the event log declares the project's own history — without taking a position on its deferred spec.
- Keep findings from binding agents on their own; route every prospective approach change through an explicit user decision.
- Keep the researcher's presentation-and-agreement beat for research-log entries while preserving the distinction between a record and a decision.
- Distinguish completed specs and roadmaps (faithful record of the frozen described system) from non-completed specs, roadmaps, and project plans (prescription for how state should evolve) — without changing any kind's level of exposition.
- Give authors two cheap tests — durability under a changed world, and binding force on agents — that assign any sentence to the right kind.
- Surface conflicts with the conflicting provision, a proposed resolution (update / supersede / merge / deviate-with-sign-off), and the question to the user; write nothing before confirmation.
- Keep the log-to-approach pointer one-way: the log may point to the theme, the approach never points back to the log.
- Keep concrete tool choices and incidents subordinate to the principle in an approach, and primary as content in a log.
- Preserve git as the sole document history: a log's "when" is provenance, not a changelog.

## Hypotheses

- Durability and binding force are stable discriminators: an author can tell whether a sentence survives a changed world and whether it governs an agent, without an enumerated taxonomy of sentence kinds.
- A finding's truth is contingent, so a change in the outside world can invalidate it, while a stance the user adopted is not invalidated by that same change; the first test therefore separates the two kinds without appeal to topic.
- A general frame plus links costs less than restating each kind's specifics, and keeps this theme from drifting out of step with the themes that own those specifics (VISION principle 4).
- Completeness is a stable discriminator for vertical documents: an author can tell whether the work is done, so the record/prescription switch needs no new machinery and loses nothing at either end of the lifecycle.
- The layer stays useful only if its entries carry no mutable observations: an agent should be able to read one principle and know its duty without consulting any log.
- Routing conflicts to the user keeps the source-of-truth rule intact while letting findings actually improve approaches — a finding that cannot bind by itself can still trigger a decision that does.
- A presentation-and-agreement beat gives the user a chance to reject a mis-stated finding before it lands, while leaving the finding a record rather than a decision.
- The one-way pointer keeps approaches self-contained; a back-pointer would couple a durable stance to a mutable record and blur where its authority comes from.
- Recording provenance costs little and pays when a finding is later challenged, reused, or superseded.

## Evidence

- Founding decision of this theme — the user's explicit confirmation of 2026-12-05 ("Yes, capture the principle (distinction)"), with the distinction later broadened and corrected by the user on 2026-12-05; recorded as the Principle above. The two tests are the user's wording, verbatim:
  > "Would this sentence still hold if the outside world changed tomorrow?"

  > "Does it bind what an agent does until the user changes it?"

  And the user's governing clause: "A finding never binds an agent by itself."
- The user's broadening: the theme is about the intended character of all documents under the name **Document intention** ("Document targeting" was offered as an alternative); approaches declare development intention; research logs declare the reality of the world and the project event log the reality of the project's own history; the event-log spec is separate and deferred, shares the log character, differs in domain, and is not ruled on here.
- The user's explicit correction: vertical documents split by lifecycle state, not by kind — it is not that all specs, roadmaps, and plans reflect the codebase; completed specs and roadmaps aim to reflect code/project state faithfully (the frozen described system), while non-completed specs, roadmaps, and project plans prescribe how state should evolve; the project plan keeps global order and constraints, the roadmap a capability and ordered specs, the spec one unit of change.
- The user's explicit workflow correction: the researcher drafts a finding, the draft is shown to the user, and the user is asked "do you agree?" before it lands. This replaces the earlier draft's line that recording a finding is an ungated ordinary write; the distinction that a finding is not a decision is retained from [questions-worth-asking](questions-worth-asking.md), with a presentation/agreement step added to this workflow.
- Lineage — the approaches-layer spec AP01's "principles, not tool choices" line (matching VISION principle 5), which this theme frames generally rather than restating. AP01 is implemented and frozen; this theme does not change it.
- Concrete instances from the confirmation, recorded here as evidence only: the `logs/learnings.md` and `logs/competition.md` family as research logs declaring world reality; the resolution set (update / supersede / merge / deviate-with-sign-off) and the two routes (`approach` subagent for theme changes, `spec` subagent for vertical, feature-scoped consequences) as the crossing procedure; the one-way pointer as the permitted coupling.
- Pre-existing condition, recorded here as evidence only: all active approach entries already hold this line — their `## Principle` sections are declarative and descriptive material sits only in Why/Evidence sections that AP01 sanctions. The distinction itself had not been written down.
