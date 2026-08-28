---
code: DM01
size: small
modified_date: 2026-08-26
---

# Discovery moments for optional layers

## Introduction

[MC01](../minimal_configuration/MC01_directory_existence_gating.md) establishes the one-time project-plan discovery proposal — once, right after VISION creation, the orchestrator proposes the project-plan layer (which entails roadmaps) — as the only discovery exception. Every other agent-initiated proposal is gated on the layer's directory existing. This leaves the optional layers (approaches, roadmaps, project plan) discoverable only at that single moment; a user running the minimal workflow afterwards receives no further signal that these layers exist or that they have become relevant. This spec extends discovery to additional, natural moments across all three optional layers, while keeping the discovery-vs-annoyance tradeoff bounded: each moment fires at most once, and never re-fires after a decline unless the layer is adopted or the user initiates.

## Current state

MC01's bounded exception is the only discovery mechanism in the system; directory-existence gating otherwise governs all agent-initiated proposals (agents propose artifacts of a layer only when its directory exists). The one-time proposal is project-plan-only (entailing roadmaps) and does not mention approaches.

**Observed behaviour (QA observation, 2026-08-23).** While testing the MC01 implementation on a real project running the minimal workflow (VISION.md + specs, no `roadmaps/`, no `approaches/`), the orchestrator — after the user committed a spec — spontaneously offered to set up the `roadmaps/` layer first, with no prompt step calling for it. The user judged this "hardly invasive" but preferred it not be mentioned at all. Relevant to open question 4: even strict prompt gating does not prevent an LLM from volunteering a discovery-style solicitation outside any prompt step, so DM01's anti-annoyance bounds must account for model initiative, not only for prompt-step behaviour.

## Target state

Sketch only — the exact moments and boundaries are open questions.

Additional **one-shot discovery moments** at natural junctures, one per optional layer:

- **Roadmaps** — after a number of specs have accumulated without any roadmap, propose the roadmaps layer.
- **Approaches** — at spec QA wrap-up (spec workflow step 14), when a horizontal decision has recurred, propose capturing it under `approaches/`.
- **Project plan** — after a roadmap has been accepted, propose the project plan.

Each moment fires once; after a decline it is never repeated unless the layer is adopted or the user initiates. Moments are chosen so that discovery coincides with a point where the layer is genuinely relevant — never as periodic solicitation (principle 7 guardrails remain in force).

## Open questions

1. **Which moments qualify as natural junctures?** (spec accumulation, QA wrap-up, roadmap acceptance, others?)
2. **How many specs** unattached to any roadmap trigger the roadmaps proposal?
3. **Strict one-shot?** Is each moment strictly one-shot, or may it re-fire on a fresh trigger (e.g. a new batch of specs after the first proposal)?
4. **Bounding the tradeoff.** How is the discovery-vs-annoyance tradeoff kept bounded across multiple layers and moments?
5. **Interaction with MC01.** Does DM01 supersede MC01's one-time project-plan proposal or coexist with it?

## Related specs

### Depends upon (if applicable)
- [MC01_directory_existence_gating](../minimal_configuration/MC01_directory_existence_gating.md) — provides the directory-existence gate and the one-time project-plan proposal that this spec builds upon.

### Enables (if applicable)
None yet.

### Extends (if applicable)
- [MC01_directory_existence_gating](../minimal_configuration/MC01_directory_existence_gating.md) — extends MC01's single discovery exception (the one-time project-plan proposal) with additional one-shot discovery moments for approaches and roadmaps.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.