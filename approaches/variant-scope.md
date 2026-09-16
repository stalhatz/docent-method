---
modified_date: 2026-09-16
---

# Variant Scope

**Retired.** This theme is superseded in full by [runtime-idiom-parity](runtime-idiom-parity.md).

Its subject was the *scope* of the **Variant parity** working rule of `VISION.md`: parity scoped by a capability's **execution prerequisites**, so that a capability run by a coordinator or parent role landed only in the variants carrying such a role, and its absence from a coordinator-less variant read as **scoped out** rather than a partial rollout.

That subject no longer exists. The non-agentic `opencode/` tree is dropped, and the two remaining variants — `opencode_agentic/` and `pi/` — are both orchestrator-bearing, so every capability is measured against the whole variant set. What replaced the scoped-out reading is recorded in [runtime-idiom-parity](runtime-idiom-parity.md): parity at the method level, each variant in its runtime's native idiom, no manufactured feature-list parity, and a strict capability-sourcing ladder.

The shared-body guidance this theme relied on — a capability's body shipped once as a cross-harness skill, with only the irreducible per-variant pieces left to prompts or configuration — survives, carried by [skills-location](skills-location.md) and [opt-in-skills](opt-in-skills.md).
