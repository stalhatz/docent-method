---
modified_date: 2026-09-14
---

# Opt-In Skills

## Principle

A capability or procedure that is **gated on explicit user demand** — one that can never begin spontaneously, because it has no natural triggering moment and no user present at the agent's own initiative — is shipped as an **on-demand skill**, not as a workflow section inside the core coordinator (orchestrator) prompt.

The discriminator is **spontaneity**: if the agent may legitimately raise or start the capability on its own at a natural moment — as the discovery-moment offers do — it stays in the prompt; if it can only ever begin because the user explicitly asks, it belongs in a skill, loaded only when the request makes it relevant.

### Why (rationale)

**Parsimony of exposition** (VISION principle 4). A core coordinator prompt should stay lean and generic. A workflow that only ever runs on explicit demand is dead weight in every context that never asks for it, and keeping it in the prompt duplicates exposition a skill could carry once. A skill is loaded on demand — that is precisely its strength — so its content costs nothing until the user's request makes it relevant. Capabilities link; they do not duplicate: the skill is the capability's home, and the prompt at most names it.

**Variant parity** (VISION working rule). Skills are deployed once to the shared `.agents/skills` location and read by every harness, per the [skills-location](skills-location.md) theme. A workflow placed in an orchestrator prompt must instead be duplicated across every runtime variant and hand-synced. Offloading a demand-gated workflow to a skill therefore buys variant parity for free, and confining the remaining per-variant deltas to the irreducible pieces keeps that duplication minimal.

### Scope

This is a **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs the placement of capabilities across the prompt/skill boundary for every variant, independent of any particular feature or spec.

It governs **what** belongs in a skill versus a core prompt. It does not govern **where** skills live — that is the [skills-location](skills-location.md) theme's subject, which this principle relies on and links rather than restating (VISION principle 4). The two are adjacent and complementary: skills-location says skills go to `.agents/skills`; this theme says which capabilities go to a skill at all.

The principle covers a capability's **shared body**, never its **irreducible per-variant pieces**: a child process's persona and permissions, the versioning agent's session-commit mode (`versionner`), and runtime-specific permission deltas stay in prompts or configuration. It is a meta-decision about this system's own prompt and skill surface, consistent with the [meta-managed-separation](meta-managed-separation.md) theme's separation of meta-* from managed-*; it imposes no reading duty on any shipped prompt or on managed projects.

## Objectives

- Keep the core coordinator prompt lean and generic: it carries only capabilities that may fire at a natural moment on the agent's own initiative.
- Place every user-demand-gated capability in an on-demand skill, loaded only when the user's request makes it relevant.
- Preserve variant parity by putting a demand-gated workflow's shared body once in `.agents/skills`, never duplicated across each variant's orchestrator prompt (link, not duplicate — VISION principle 4).
- Leave the irreducible per-variant pieces — child persona and permissions, session-commit mode, runtime permission deltas — in prompts or configuration.
- Keep the boundary aligned with user sovereignty (VISION principle 1): a capability that only the user can start is one the user invokes, not machinery that waits uninvited in the prompt.

## Hypotheses

- Spontaneity is a stable discriminator: an author can always tell whether a capability may legitimately begin on the agent's initiative at a natural moment, so the boundary needs no new machinery.
- Moving a demand-gated workflow out of the prompt costs the core prompt nothing it is for — spontaneous offers at natural moments — while removing content that only ever loads when asked.
- A single shared skill keeps a capability in sync across harnesses at no per-variant duplication cost, whereas a prompt workflow must be replicated and hand-synced per variant.
- Discovery-moment offers stay in the prompt because they can fire spontaneously; the discriminator keeps them where they belong.

## Evidence

- Founding decision of this theme — the user's ruling of 2026-09-14, recorded as the Principle above. The user's framing: when something cannot happen spontaneously and is gated on user demand, it only makes sense to offload it to a skill.
- Concrete first instance from the same ruling, recorded here as evidence only: the non-interactive session procedure of Non-interactive Sessions (NS01) moves from a planned orchestrator-prompt workflow into a shared skill. Only its irreducible per-variant pieces stay in prompts/config: the child process persona and its permissions, the `versionner` session-commit mode, and runtime permission deltas. Its two-beat shape — front-loaded deliberation, back-loaded approval, as named by the [spec-semantics](spec-semantics.md) theme — is unchanged by the move.
- Contrastive instance, recorded here as evidence only: the discovery-moment offers can fire on the agent's own initiative at a natural moment, so they remain in the coordinator prompt rather than becoming a skill.
