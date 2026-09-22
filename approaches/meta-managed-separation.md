---
modified_date: 2026-09-05
---

# Meta Managed Separation

## Principle

Distinguish **meta-\*** (this repo: its approaches, its specs, its planner and builder prompts) from **managed-\*** (managed projects worked through the shipped prompts: their approaches, their specs, their planner and builder prompts).

A meta-approach may motivate editing a shipped prompt — for example, shaping the output shape a shipped prompt produces — without thereby imposing a reading duty on the shipped prompt's agent. Embodying a principle in a prompt is not the same as obliging that prompt to consult the principle.

Rule of thumb: shipped planner/builder prompts may embody a principle without consulting or referencing it — no approaches read, no citation, no approaches field. Consult-and-comply duties belong only to the managed spec, roadmap, and project-plan layers.

Naming is systematic: **meta-\*** vs **managed-\*** (meta-specs vs managed-specs, and so on). Level-1/level-2 vocabulary is never used.

## Objectives

- Keep the two scopes unambiguous: meta principles govern this repo; managed principles govern managed projects.
- Let prompt-shaping flow one way: a meta decision can change what a shipped prompt emits without making that prompt a reader of approaches.
- Keep shipped planner/builder prompts free of consult-and-comply overhead: embodiment without reference.
- Keep naming consistent so every mention declares which scope it belongs to.

## Hypotheses

- Embodiment suffices where behaviour is prompt-shaped: a planner/builder that emits the shaped output needs no knowledge of the principle that motivated the shape.
- Confining consult-and-comply duties to the spec, roadmap, and project-plan layers keeps the duty where deliberation happens, without taxing generation-time prompts.
- Systematic meta-*/managed-* naming prevents scope confusion more cheaply than per-document disclaimers.

## Evidence

- Founding decision of this theme — the user's ruling of 2026-09-05: meta-* versus managed-* separation as stated in the Principle; a meta-approach may motivate editing a shipped prompt without imposing a managed-approach reading duty on the shipped planner/builder; the rule of thumb (embodiment without consultation; only the managed spec/roadmap/project-plan layers carry consult-and-comply duties); systematic meta-*/managed-* naming, never level-1/level-2.
- Illustrative instance from the same ruling, recorded here as evidence only: a meta spec-semantics decision shaping managed planner/builder output shapes — an example of prompt-shaping without a reading duty.
- Companion exclusion, recorded as evidence only: the meta-planner stays excluded from approaches duties, per the standing meta-spec ruling.
