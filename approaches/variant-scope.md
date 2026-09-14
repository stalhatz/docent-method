---
modified_date: 2026-09-14
---

# Variant Scope

## Principle

**Variant parity is scoped by a capability's execution prerequisites.** The **Variant parity** working rule of `VISION.md` — "A capability exists only when present in all variants. Partial rollouts are incomplete by definition." — does not mean a capability must be forced into every variant tree regardless of whether the tree can run it. Its "all variants" is the **set of variants that share the capability's execution model**: a capability lands in every variant that carries the **host step or directive which runs it**, and a variant that lacks the host workflow does not host it. Absence from such a variant is **scoped out**, not a parity violation.

Parity still binds over the in-scope set: among the variants that share the execution model, a capability present in some and absent in others is a **partial rollout**, and partial rollouts remain incomplete by definition.

The sharp case is a **coordinator-driven / automation capability** — one that needs a coordinator or parent role to run it, for example a capability that spawns and supervises child sessions. The default, non-agentic variant (`opencode/`) has **no orchestrator and no orchestrated workflow**, so these capabilities do not land there, and their absence there is not a gap to be filled. The general case is any capability run by a workflow: it lands in each variant where that workflow or standing directive exists.

### Why (rationale)

Parity exists to prevent **partial rollouts and drift among variants that share an execution model** — the same capability landing in some orchestrator-bearing variants but not others. It is not a demand that a capability be jammed into a tree that cannot execute it.

Forcing a coordinator-dependent capability into the coordinator-less variant would require **inventing a coordinator** — drafting some unrelated agent into the parent role — or **widening an unrelated agent's permissions** so it could act as one. Either breaks the **Separation of roles** working rule and the least-privilege posture, for no adopter benefit: that variant's whole nature is against automation. Scoping the capability out costs nothing and protects the role separation the system is built on.

What is scoped out is the **host that drives** the capability, never its **shared body**. The body still ships once as an on-demand skill, deployed cross-harness to `.agents/skills` per [skills-location](skills-location.md) and placed across the prompt/skill boundary per [opt-in-skills](opt-in-skills.md). Deployment is per harness, not per variant — so the shared copy is never forked, and only the driver is variant-scoped. Documents link; they do not duplicate (VISION principle 4).

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it interprets the scope of VISION's **Variant parity** working rule for every capability in every variant, independent of any particular feature or spec.

It **interprets** the rule; it does not weaken it. The rule stands untouched for the variants that do carry the workflow — a partial rollout among them is still incomplete by definition. The principle narrows *which variants are in scope*, never *whether parity binds over the in-scope set*.

It governs **where a capability's driver must exist**, not the placement split between prompts and skills (that is [opt-in-skills](opt-in-skills.md)) nor where skills live (that is [skills-location](skills-location.md)). It takes no position on whether or how a coordinator-less variant might later acquire an orchestrator; until it does, capabilities needing one are simply out of variant scope.

## Objectives

- Measure parity over the variants that share a capability's execution model, not over the raw variant count.
- Land a capability in every variant carrying the host step or directive that runs it.
- Treat the absence of an orchestration-dependent capability in the coordinator-less variant as scoped out, not as an incomplete rollout.
- Never invent a coordinator or widen an unrelated agent's permissions to force such a capability into a variant that cannot host it (Separation of roles; least privilege).
- Keep a capability's shared body cross-harness: ship it once as a skill and deploy it to `.agents/skills`, never forked per variant (VISION principle 4; [skills-location](skills-location.md), [opt-in-skills](opt-in-skills.md)).

## Hypotheses

- Execution prerequisites are a stable, checkable scope test: an author can always tell whether a variant carries the step or directive that would run the capability.
- Drift is a hazard only among variants that actually run the capability; scoping parity to that set keeps the protection that matters without copy-pasting into a tree that cannot execute it.
- The cost of forcing an orchestration-dependent capability into the coordinator-less variant — prompt complexity plus permission creep, or an invented coordinator — exceeds its benefit, which is none.
- The shared-skill architecture makes the scope-out nearly free: the body is deployed once regardless, so only the driver is variant-scoped.

## Evidence

- Founding decision of this theme — the user's ruling of 2026-09-14, recorded as the Principle above. The user's framing: variant parity for a coordinator-driven capability is scoped to the variants that carry a coordinator/parent role; the non-agentic default variant has none, so the capability does not land there, and forcing it would mean inventing a coordinator or widening an unrelated agent's permissions — against that variant's nature and against role separation.
- Precedent — MC01 (`specs/minimal_configuration/MC01_directory_existence_gating.md`, 2026-08-23). Its variant table records that `opencode/` has no orchestrator, no VISION workflow, and no orchestrated spec/roadmap workflows, so the gated steps have no counterpart there and no discovery proposal is written for it. The spec states the scope rule explicitly: "parity holds in the sense that every step that exists in a variant carries the gate," with the one-time discovery proposal living "only in the two orchestrator-bearing variants." MC01 applies the rule to a host step; this theme states it for capabilities run by a host at all.
- First application — Non-interactive Sessions (NS01, `specs/non_interactive_sessions/NS01_non_interactive_sessions.md`, 2026-09-14). The session capability is coordinator/parent-driven and, under this principle, lands in the two orchestrator-bearing variants; the non-agentic tree has no parent to run it, so it is out of the capability's variant scope and its absence there is not a partial rollout. The shared session skill still ships once and deploys cross-harness ([skills-location](skills-location.md)), while only the irreducible per-variant pieces — the session-child persona and its permissions, the `versionner` session-commit mode, and the runtime permission deltas — stay in prompts/config ([opt-in-skills](opt-in-skills.md)).
