---
modified_date: 2026-09-04
---

# Planning Document Layers

## Principle

**A roadmap carries no planning numbers.** The prohibition covers every number a roadmap might use to project the future: **no dates, no durations, no effort, no estimates** — nothing like "3d", "1w", S/M/L, "3–5 weeks", or "two-month horizon". A roadmap's sequencing is expressed through dependency structure, order, and grouping rationale alone. The positive definition of what a roadmap *is* lives in the **"Roadmap semantics"** working-rule bullet of `VISION.md`; this principle links that definition rather than restating it (VISION principle 4) and supplies only its negative boundary.

**Records of past events are not planning and are explicitly unaffected.** A roadmap may date what has already happened — "CQ01 implemented 2026-08-30", "user decision 2026-08-27" — because such entries record events and decisions, not projections. The test is directional: a datum about something not yet done is planning and is banned; a datum reporting what has already happened is a record and is permitted.

**Where the banned numbers live instead:**

- **Calendar and duration projections belong to the project plan** — a layer the user integrates only if they want to. Where no project plan exists, the project simply has no calendar view: that absence is the intended consequence of opt-in layering, not a gap to be backfilled by letting projections creep into roadmaps.
- **Effort and estimate ground truth belongs to the spec itself**, as frontmatter metadata: the existing `size:` field is its degenerate form; richer estimate fields are future spec-level work.

### Why (rationale)

This keeps each planning layer at its own level of exposition (VISION principle 4, minimal overlap and parsimony of exposition): the roadmap answers *"in what order, and why?"* — its full definition is VISION's "Roadmap semantics" bullet, linked above; the project plan answers *"when, best-effort?"*; the spec answers *"how big is this unit of work?"* about itself, in its own frontmatter. Documents link; they do not duplicate.

Planning numbers inside a roadmap **rot**: a dated Gantt bar, a duration, or an estimate range goes stale the moment its chain slips — and slippage is the normal condition of a living sequence. Stale projections are a coherence liability (VISION principle 3) the system refuses to carry in its sequencing artifacts: the ordering and its justification survive a slip; the numbers do not. Past-event records are exempt because they cannot rot the same way — what happened is fixed, and no later slip can invalidate a record of history.

Projections are **observability, never commitments** (VISION principle 6). They therefore live in the one planning document the user maintains interactively — the project plan — rather than baked into roadmaps, where they would masquerade as commitments and force churn on every slip. Estimates likewise belong to the spec, the finest artifact and the last place where a unit of work's scope is deliberately fixed (VISION principle 2); a roadmap that groups specs needs no copy of their numbers, because scale is reachable by reading the specs themselves — link, not duplicate (VISION principle 4).

The founding ruling's parenthetical — *"(if the user wants to integrate that)"* — encodes VISION principle 7 (use what you need): the calendar layer is opt-in; calendar-anchored numbers exist only where the user has adopted the layer that owns them.

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it applies to all roadmaps in all projects managed by the system, in every prompt variant, independent of any particular project or diagram format. The founding ruling's scope question is now **fully resolved**: the prohibition covers *all* planning numbers — dates, durations, effort, estimates — and governs both of the roadmap's seams: roadmap ↔ project plan (calendar and duration projections) and roadmap ↔ spec (effort and estimate ground truth). Records of past events, including their dates, remain permitted anywhere in a roadmap. The principle constrains the artifacts of the `roadmap` and `projectplanner` agents and, on the spec side, the frontmatter conventions the `spec` agent maintains. It takes no position on *how* a project plan presents its calendar, nor on the design of future spec-level estimate fields; those remain each layer's own exposition.

## Objectives

- Keep each planning layer at its own level of exposition: roadmaps carry dependency order plus grouping justification (VISION's "Roadmap semantics", linked); the project plan, if the user adopts it, carries calendar projections; specs carry their own effort/estimate ground truth as frontmatter metadata (VISION principle 4).
- Prevent number-rot inside roadmaps: nothing that projects can go stale when a chain slips, because roadmaps hold nothing that projects.
- Keep roadmaps able to record their own history: dated records of past events and user decisions remain permitted, so the prohibition never costs the roadmap its record function.
- Preserve the observability-only character of projections by housing them in the single document the user interactively maintains (VISION principle 6), and estimate ground truth in the spec, where scope is deliberate (VISION principle 2).
- Honour opt-in layering: a project without a project plan has no calendar view, and its roadmaps remain planning-number-free regardless (VISION principle 7).

## Hypotheses

- The scrum-epic analogy of the founding ruling holds: a sequencing artifact without numbers stays valid under slippage — only ordering and grouping decisions change — while calendar-anchored views decay continuously.
- Dating exactly one document keeps projection upkeep cheap and local: when a chain slips, one document is revised instead of every roadmap's dated bars or estimate ranges.
- Removing planning numbers costs a roadmap nothing it is for: "in what order, and why" — with specs free to belong to multiple roadmaps, per VISION's definition — is fully expressible through dependency structure, grouping rationale, and relative sequencing, without a calendar or effort figures.
- The planning-vs-record test is stable in practice: an author can always tell whether a datum projects the future or reports the past, so the exemption needs no new machinery.
- Spec-held size metadata gives roadmap readers a legitimate, non-duplicating route to scale: read the specs, never a copy of their numbers inside a roadmap.

## Evidence

- Founding decision of this theme — the user's ruling of 2026-09-04, superseding the dated-Gantt practice previously carried by the system's roadmap prompts and by both then-existing roadmaps in this repo:
  > "Roadmaps are dependency ordering and justification for the grouping, in most aspects they resemble what we call in scrum 'epics', they don't have any dates. Save those for the project plan (if the user wants to integrate that)."
- The superseded loci, named: `roadmaps/RM01_code_quality.md` and `roadmaps/RM02_document_coherence.md`, each carrying a dated Mermaid Gantt — calendar-anchored bars, durations such as "3d" and "2w", and dated milestones; and the `roadmap.md` prompt of all three variants (`opencode_agentic/`, `pi/prompts/`, `opencode/`), which instruct diagrams to show "**time periods** (weeks, months)" and "**milestones**", to "Prefer a Gantt chart for time‑based roadmaps", and to "Use **Gantt** for time‑sequenced roadmaps (tasks, durations, dependencies)".
- Refinement of the ruling, 2026-09-04 — the prohibition covers **all planning numbers** in roadmaps: "no dates, no durations, no effort, no estimates" (nothing like "3d", "1w", S/M/L, "3–5 weeks", "two-month horizon"). Where they belong instead: calendar/duration projections go to the project plan (the opt-in layer); effort/estimate ground truth belongs to the spec itself as frontmatter metadata — the existing `size:` field is its degenerate form, and richer estimate fields are future spec-level work.
- Refinement of the ruling, 2026-09-04 — past-event dates in roadmaps ("CQ01 implemented 2026-08-30", "user decision 2026-08-27") are records of what happened, not planning, and are explicitly unaffected by the prohibition.
- Positive counterpart — the "Roadmap semantics" working-rule bullet added to `VISION.md` on 2026-09-04: the user's living definition of a roadmap (an internally coherent capability grouping whose specs' dependencies and order are made explicit and justified; a tool both of planning and of observability; specs may belong to multiple roadmaps). The Principle above links that bullet instead of restating it; this theme carries only the negative boundary around it.
