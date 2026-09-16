---
code: DO02
size: small
maturity: 5
modified_date: 2026-09-16
approaches: [spec-semantics]
---

# Front-door repositioning for agentic-by-default

## Introduction

A repository's front door is an advertisement, and an advertisement that undersells the product is as misleading as one that oversells it. A newcomer decides within minutes whether the project is for them, and they decide from the claims on that page. The project has repositioned itself as agentic by default: adopting the method yields a working, orchestrated development team, and the runtime adapters and deployment that make that work are part of the product. The front door still promises the opposite — that there is nothing to install and that the reader's setup is left untouched. A reader who takes those words at face value expects less than the product delivers; a reader who discovers the installation step afterwards has been told something untrue. This spec repositions the front door so it advertises what the product has become.

## Current state

The root front door was delivered under a frozen specification that fixed its product name, tagline, three guiding ideas, and comparison table, and deliberately excluded everything operational: installation steps, verification commands, permission detail, and inward pointers were all banned, and the record was made living but kept outside the coherence machinery. That specification also stated that substantive repositioning of the record needs a new specification — this is that specification.

The record currently carries two claims that contradict the repositioning: it says there is nothing to install beyond prompts and conventions adoptable piecemeal, and it says the method's habits leave the reader's setup untouched. The project's vision, as amended, states instead that orchestration is first-class and that the same role-separated team runs in every variant, so adopting the method yields a working development workflow rather than a pile of prompts to wire together; its scope names the runtime adapters (extensions, packages, configuration) and the deployment scripts as part of what the project includes. The front door's own comparison sells portability of documents across runtimes, which further assumes the runtimes are set up.

## Target state (sketch)

The record is repositioned so its claims match the product: the agentic-by-default character — a working role-separated team, not prompts to assemble — is stated where the record now says there is nothing to install, and the "leave your setup untouched" promise is removed or replaced. The adopter learns that the method ships for more than one runtime and that its adapters are part of the product, without the record becoming an installation guide.

The repositioning is scoped to the claims, not to the record's identity: the delivered name, tagline, three guiding ideas, and comparison table are preserved unless the user separately re-decides them, and the record's status as a living advertisement with minimal inward links is preserved.

The positioning paragraph that currently promises nothing to install and an untouched setup is revised by this spec. The frozen front-door record remains the front-door record: this spec extends it, revising the claims that have fallen out of step with the product, rather than replacing or superseding it.

## Open questions

1. **Scope of repositioning.** Targeted claim replacement, or a fuller rewrite of the affected passages? Which elements fixed by the frozen front-door specification stay locked, and which are reopened?
2. **Depth of the installation acknowledgement.** The frozen front door banned stepwise installation and verification content. How much operational detail belongs in an advertisement: a one-line acknowledgement that installation exists, a pointer to where it is documented, or named installation commands?
3. **Guiding-ideas subset.** The front door carries three compact guiding ideas (user sovereignty, horizontal-vertical separation, use-what-you-need). Does agentic-by-default warrant a place among them, or is it stated in the body only? The subset was fixed as closed at three.
4. **Comparison-table framing.** Does the repositioning require revisiting the neighbours' framing — especially the row emphasising portable documents across runtimes — since runtime adapters are now acknowledged rather than implicitly absent?
5. **Runtimes named.** Should the record name the runtimes it ships for, and reflect the retirement of the non-orchestrated tree, or stay at the level of "more than one runtime"?
6. **Coherence status.** Does the living record stay outside the coherence machinery after repositioning, as the frozen spec required, or does the repositioning change that relationship?

## Related specs

### Depends upon (if applicable)

None. The vision's repositioning is an existing decision, not pending work.

### Enables (if applicable)

None yet.

### Extends (if applicable)

- [DO01_root_readme](./DO01_root_readme.md) — the frozen front door; its specification states that substantive repositioning needs a new specification, and this is that specification. DO01 remains the front-door record; this spec revises the claims within it that have fallen out of step with the product.

### Supersedes (if applicable)

None. DO01 remains the front-door record, extended by this spec rather than superseded.

### Constrained by (if applicable)

- [Spec Semantics](../../approaches/spec-semantics.md) — a documentation change closes only on explicit precise agreement; this spec's verdict is that agreement, not an interactive product exercise.

## Technical details

Anchors for the implementation planner:

- **Deliverable.** `README.md` at the repository root; the two contradicting claims are the "nothing to install beyond prompts and conventions" line and the "leave your setup untouched" line.
- **Governing repositioning.** `VISION.md`'s Positioning section states the agentic-by-default difference, and its Scope names per-runtime prompt definitions, runtime adapters, and deployment scripts as included.
- **Frozen constraints.** `DO01_root_readme.md` fixes the name, tagline, three guiding ideas, comparison-table design, the line ceiling, and the exclusion list (no installation recipes, no verification commands, no inward links); it also states that substantive repositioning needs a new spec.
- **Sibling retirement.** The non-orchestrated tree is being retired by [CQ06_agentic_default_deployment](../code_quality/CQ06_agentic_default_deployment.md), which is relevant if the open question on naming runtimes resolves toward naming them.
