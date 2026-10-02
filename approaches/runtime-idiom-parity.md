---
modified_date: 2026-10-02
---

# Runtime Idiom Parity

## Principle

The system's stance toward its runtime variants is governed by two `VISION.md` working rules — **Variant parity** and **Capability sourcing**. This theme links those rules rather than restating them (VISION principle 4); what it supplies is their interpretation and the rationale that holds them together.

**Parity is a property of the method, not of a runtime's surface.** The variants are the orchestrator-bearing trees `opencode_agentic/` and `pi/`; both carry the **same roles, workflows, and artifacts**, orchestrated automatically in each. Each variant realises that shared method in its **runtime's native idiom** — not by bending one runtime into the other's shape, and not down to a lowest common denominator.

**Feature lists never converge.** A feature one runtime supplies and another lacks is left where it lives; it is not manufactured for the other variant. VISION's non-goal clause names plan mode, to-dos, and MCP as current instances — the class is what matters, and it is open-ended.

**Capabilities are sourced down a strict ladder.** Each capability is met, in order, by what the runtime already provides, then by a popular, well-maintained plugin, then by shipped code — descending only when the rung above cannot serve it.

**No capability is scoped out of a variant.** The former reading — that parity for a coordinator-driven capability is bounded by its *execution prerequisites*, leaving a coordinator-less variant out of scope ([variant-scope](variant-scope.md)) — is retired. No coordinator-less variant remains, so parity binds over the whole variant set and every capability is measured against every variant.

**A declared gap is a legitimate state.** Where a capability is knowingly delivered in one variant and not another, recording that gap plainly is a first-class outcome — not a defect to hide, and not a promise deferred silently. Admitting the state does not weaken the rule above; it gives the rule the vocabulary to be honest about its own edge, which a rule can only have if it can be stated honestly when it is unmet.

**Parity is a mechanical process we strive for, not an invariant.** It is a mechanism to be run — a checker or a review that is executed and can fail — and it is an obligation of process rather than a property the method may claim about itself. The posture this belongs to is carried at the vision level by the applied-exploration framing in `VISION.md` §What this is, which is linked here rather than restated (VISION principle 4).

**A partial rollout described as parity is not parity.** The honest alternative to shipping something incomplete is shipping it declared-incomplete: where a spec lands deliberately incomplete against the all-variants rule, that is a declared gap, and it belongs in the spec's own surface — the target state and the observable surface, stated as present fact — rather than in a caveat appended to a claim of completeness.

### Why (rationale)

**Roles, workflows, and artifacts are what the method promises**, so they are the right unit of parity. A runtime's incidental features are not part of the promise, and treating them as such has two failure modes: stunting a capability so a weaker runtime can mirror it, or forcing a runtime into a shape that is not its own. Method-level parity avoids both while keeping the promise exact, and native idiom is what makes that affordable — each variant works with its runtime's grain rather than against it.

**Manufacturing a feature is never equivalent to the runtime's own.** Rebuilding one runtime's provision for another duplicates it, then drifts from it, and adds upkeep for a capability the adopter could already use. The promise is a working workflow, not matching feature lists; declining the manufacture loses nothing that was promised (VISION principle 7, use what you need; VISION principle 4, parsimony).

**The sourcing ladder is the same stance applied to provenance.** Each rung down is more surface the system must own and maintain, so the order is strict rather than a preference: prefer the runtime's provision, then a maintained plugin, and ship code only where nothing above can serve. This keeps self-authored surface proportionate to what the runtimes leave unserved.

**The retired scope-out costs nothing to drop, because its premise is gone.** It existed to keep a coordinator-driven capability out of a coordinator-less tree without inventing a coordinator or widening an unrelated agent's permissions (VISION's **Separation of roles**; least privilege). The non-agentic `opencode/` tree is dropped, and the two surviving variants are both orchestrator-bearing, so parity over the full set is now the correct and sufficient measure.

**Parity cannot be guaranteed, because its targets move.** The runtimes this system targets move fast and things break, so parity drifts because its targets drift, not because the discipline was abandoned. That is the whole reason it is stated as a process we strive for: against moving targets a guarantee is not available to be given, and a mechanism that can be run and can fail is the strongest form the obligation can honestly take.

**The declared gap is the only honest form a partial rollout can take.** A capability quietly missing from one variant while the method claims parity puts a false claim in the one place the adopter is told what they are getting, and the adopter has no way to find it except by diffing the variant trees themselves. Declared instead, the gap is something a reader meets at the moment it matters and can plan around — and the alternative to declaring it is shipping the capability complete and broken in the variant that cannot carry it.

**A stated strives-for rule is more durable than a stated invariant.** An invariant the system cannot always meet is met in claim long before it is met in fact, because nothing in the claim is checkable and everything in it sounds settled. A process can be run, can fail visibly, and can be re-run — so the drift is repaired rather than narrated.

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs how this system's capabilities are paritied and sourced across its runtime variants, independent of any particular feature or spec.

It governs **what parity means and where a capability's implementation comes from**. It does not govern the placement split between core prompts and skills (that is [opt-in-skills](opt-in-skills.md)) nor where shared skills live (that is [skills-location](skills-location.md)); both remain in force, and this theme links them rather than restating them. It is a meta-decision about this system's own variant surface, consistent with the [meta-managed-separation](meta-managed-separation.md) theme's separation of meta-* from managed-*.

It takes no position on adding or removing a variant; it states only what parity and sourcing require of whichever variants exist.

It governs **how parity is maintained and how a gap is declared** — the mechanism to run, and the shape and location of the declaration when the mechanism comes up short. It does not govern **which capabilities are worth maintaining parity for**, which is a scoping judgment left to the vertical layer, and it does not make a gap acceptable as a matter of convenience: a declared gap is honest, not a permission slippage, and a gap is declared once rather than becoming the normal shape of delivery.

## Objectives

- Keep parity measured at the method level: the same roles, workflows, and artifacts in every variant, orchestrated automatically in each.
- Let each variant implement the method in its runtime's native idiom, never in a borrowed shape.
- Refuse feature-list parity: a runtime feature the other lacks is left where it lives, never manufactured.
- Source every capability down the ladder strictly — runtime provision, then a maintained plugin, then shipped code — descending only when the rung above cannot serve.
- Measure parity across the whole variant set: no capability is scoped out of a variant.
- Keep a capability's shared body cross-harness and unduplicated, leaving only the irreducible per-variant pieces to prompts or configuration ([skills-location](skills-location.md), [opt-in-skills](opt-in-skills.md)).
- Run parity as a mechanism — a checker or a review that is executed and can fail — never as a property the method claims about itself.
- Declare every known gap plainly and in the spec's own surface, as present fact, rather than as a caveat on a claim of completeness; never describe a partial rollout as parity.
- Keep the declared-gap clause honest: it is a vocabulary for a shortfall that is declared, not a licence to leave parity unmaintained.

## Hypotheses

- Roles, workflows, and artifacts are a stable parity test: an author can tell whether a capability's method is present in a variant without auditing feature surfaces.
- Native-idiom implementation is what makes method-level parity affordable across heterogeneous runtimes; a forced port would cost more and fit worse.
- A manufactured feature duplicates a provision the runtime already ships, so it can only drift and add upkeep — never close a real gap.
- The sourcing ladder minimises owned surface: every rung below the runtime's own provisions adds code and maintenance for something already available.
- With every variant orchestrator-bearing, comparing over the full variant set is again the correct measure, so the retired scope-out has no remaining work to do.
- Under fast-moving targets a strives-for process beats an invariant: the process can fail visibly and be re-run, while an unmet invariant is met in claim long before it is met in fact.
- A gap written into the spec's own surface is met by a reader at the moment it matters; the same gap held in a caveat, in a caveat-laden claim of completeness, or in an agent's memory is found only by diffing the variant trees.
- Declared incompleteness costs the adopter less than hidden incompleteness: an absent capability can be planned around, and a believed-present one cannot.
- Locating the declaration in the spec rather than in the theme keeps the theme from becoming a register of shortfalls it has no mechanism to track.

## Evidence

- **User ruling of 2026-09-16**, recorded as the Principle above: parity is at the method level — the same roles, workflows, and artifacts, orchestrated automatically in each variant, each implemented in that runtime's native idiom.
- **User ruling of 2026-09-16:** parity does **not** mean manufacturing a runtime's feature list onto the other; opencode features pi lacks — plan mode, to-dos, MCP — are explicitly not manufactured. Carried as the non-goal clause of VISION's **Variant parity** working rule.
- **User ruling of 2026-09-16:** the non-agentic `opencode/` tree is dropped entirely, because it reflected less and less of the functions the system supports; the two remaining variants, `opencode_agentic/` and `pi/`, are both orchestrator-bearing.
- **User ruling of 2026-09-16:** capability sourcing — the runtime's own provision, then a popular, well-maintained plugin, then shipped code, descending only when the higher rung cannot serve. Carried as VISION's **Capability sourcing** working rule; the Principle above links it rather than restating it (VISION principle 4).
- **Supersession:** this theme replaces [variant-scope](variant-scope.md) and supersedes that theme's founding ruling of 2026-09-14 — parity scoped by a capability's execution prerequisites, with a coordinator-less variant read as scoped out rather than partially rolled out. Its premise, a coordinator-less variant, no longer exists; the successor reasoning is the Principle above.
- **Trail, recorded here as evidence only:** commit `6e900bf` (2026-09-16) dropped `opencode/` from the variant set, replaced the "Nothing installed" positioning with the **Agentic by default** bullet, and added the **Capability sourcing** working rule; the follow-up amendment added the feature-list non-goal clause to **Variant parity**.
- **User ruling of 2026-10-02:** a declared gap is a legitimate state — a capability knowingly delivered in one variant and not another is recorded plainly as a first-class outcome, neither hidden nor silently deferred — and the theme's rule is not weakened by it but given the vocabulary to be honest about its own edge. Carried as the first clause of the Principle above.
- **User ruling of 2026-10-02:** parity is a mechanical process we strive for, not an invariant — something to be run, a checker or a review that can fail, rather than a guarantee. The reason it cannot be guaranteed is the ruling's own rationale: the runtimes this system targets move fast and things break, so parity drifts because its targets drift and not because the discipline was abandoned.
- **User ruling of 2026-10-02:** a partial rollout described as parity is not parity. The honest alternative to shipping incomplete is shipping declared-incomplete, and where a spec lands deliberately incomplete against this rule, the gap belongs in the spec's own surface rather than in a caveat.
- **Vision-level counterpart, linked rather than restated:** the applied-exploration posture and the strive-for framing added to `VISION.md` §What this is on 2026-10-02 carry this posture at vision level; the Principle above links that framing rather than repeating it (VISION principle 4).
- **Instance, recorded as evidence only:** the tester-role spec (AG03) declares itself non-conforming to the all-variants rule, states the absence in its own target state and observable surface, and treats the question of whether that runtime can dispatch a role agent as carried elsewhere. It is the first worked instance of the declared-gap clause, and it is a draft rather than a landed spec.
