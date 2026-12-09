# VISION

> Status: **preliminary draft for discussion** — not yet ratified.

## What this is

A portable **agentic development system**: a set of role-separated agent prompts and analysis skills that turn an LLM coding assistant into a disciplined development team. The same methodology is encoded for multiple runtimes ("variants"): `opencode_agentic/` and `pi/`.

It is an **applied exploration, worked on in the open**, and the system develops itself: its own specs, plans, and implementation are produced by the roles it ships, dogfooding the method rather than describing it. That posture shapes what the documents are allowed to claim. The runtimes this system targets move fast, and things break; parity across variants is therefore a mechanical process we strive for and sometimes cannot achieve, so a declared gap recorded honestly is a legitimate state and a partial rollout described as parity is not.

## Why

LLM agents default to ad-hoc, conversational development: decisions evaporate with context windows, scope creeps silently, and quality depends on prompt luck. This project encodes a deliberate alternative — document-driven, role-separated, user-sovereign development — so that any project run through the system gains continuity (decisions live in versioned documents, not chat history), traceability (vision → roadmaps → specs → plans → code), and consistency (horizontal principles constrain all vertical work).

### Positioning

The 2025–2026 wave of spec-driven development (SDD) tools is the closest company: **GitHub Spec Kit** (constitution + specify→plan→tasks→implement), **BMAD-METHOD** (multi-agent role simulation with file-based handoffs), **Kiro** (spec-native IDE with event hooks), **OpenSpec**, **Tessl**, and the `agents.md` format. This project shares their premise — versioned documents, not chat history, drive implementation — but differs in kind, not degree:

- **Document epistemology first.** The system is organized around what each document *means* (levels of exposition, minimal overlap, auto-updating coherence) rather than around agent roles or phase scaffolding.
- **A horizontal layer.** Per-theme approach documents holding principles-with-rationale have no equivalent in the tools above; their constitutions are single static files.
- **Agentic by default.** Orchestration is first-class, not assembled by the adopter: the same role-separated agent team runs in every variant, so adopting the method yields a working development workflow rather than a pile of prompts to wire together.
- **Non-binding planning.** Projections are observability instruments, never commitments that mechanically reshape scope.

**Ancestry.** Beyond contemporary tooling, the system draws deliberately on classical project-management methods — **PRINCE2** foremost. Its separation of *management products* from *specialist products* prefigures our horizontal–vertical split (principle 5), and its documentation hierarchy (project brief → PID → stage plans → work packages) is the pattern for our layered documents: each level has its own exposition objective and stitches into the next by reference, not duplication. We hold a relative acceptance of hierarchical documentation that much of modern dev culture lacks; PM methods legitimize it.

## Core principles

1. **User sovereignty.** Every recorded decision originates from the user. Agents research, propose, and execute; only the user decides — interactively, never through automated inference. Nothing is written without explicit confirmation.
2. **The spec is the finest deliberate artifact.** It is the last place where we deliberate what we create: what ends up in a spec is what gets translated to code. A spec captures (a) the current state and (b) the developer's will for the target state. It need not be perfect when handed off — the planner may propose amendments where it finds unclear or counterfactual parts — but deliberation outside the spec must always flow back into it.
3. **Documentation auto-updates.** Apart from frozen documents (e.g. implemented specs), a change in one document should trigger a coherence check against the documents it relates to — spec ↔ approach, spec ↔ roadmap, roadmap ↔ project plan — resolving each tension by changing one side or the other, with the transitive property applying throughout. These checks are obligations on agents, never mechanical gates: advisory machinery (greppable conventions, stamps, read-only detectors) may make a check cheap, but never discharge it — resolution always belongs to the user.
4. **Minimal overlap, parsimony of exposition.** Every document has a particular level and objective of exposition, and this must be honoured with parcimony: what is described in a project plan is not redescribed in a roadmap, and vice versa. Documents link; they do not duplicate.
5. **Horizontal–vertical separation.** Approach documents carry horizontal, project-wide principles; specs, roadmaps, and plans carry vertical, scoped intent. Concrete tool selections appear only as evidence that a principle was applied.
6. **Planning is for observability and prioritization.** All projections are best-effort estimates, never commitments that mechanically affect spec scope, roadmaps, or project plans — those are determined interactively. Real planning projections (velocity, risks, deviations) belong in separate functional software; out of scope today, possible tomorrow.
7. **Use what you need.** No document is imposed. The minimum workflow is: (a) have a vision document, (b) use specs to describe what you are about to implement. Everything else — roadmaps, project plans, approaches — is a good-to-have. Agents may propose such documents when directly relevant, but must never push toward them: no constant solicitation, no nudging the user into structure they didn't ask for (e.g. a structured approach to risks within a roadmap or project plan may sound like a good idea, yet forcing it through repeated solicitation violates this principle), but must respect user preference to only use part of the documentation machinery.

## Working rules

- **Separation of roles.** Each agent has one job (spec, roadmap, planner, builder, debugger, versionner, projectplanner, approach, researcher), coordinated by a single interactive orchestrator. Subagents never talk to the user directly; the orchestrator mediates.
- **Roadmap semantics.** A roadmap represents an internally coherent capability for the product/project. It groups and orders the specs that enable this capability, making their dependencies and order explicit and justified. In this sense it is both a planning tool as well as an observability one. Specs can (and ideally should) belong to multiple roadmaps.
- **Spec semantics.** A spec is a notional unit of change, not a size slice — kept as small as possible under notional conciseness and E2E testability. A functional spec states its observable surface and nothing else: that surface is the whole claim a reader needs. Quality assurance is routed by the orchestrator after automatic testing, from a bounded numbered list of the newly added behaviour the tests did not check; refactor/testing specs are automatic pass/fail, and documentation changes only on explicit precise agreement. Same-level applies softly to siblings in the same roadmap/category only. An implemented spec freezes the **described system** — its scope, behaviour, constraints, and observable surface — not its text: the text may be revised at any time while it still describes the same system; a change to the described system needs a new spec, an **amendment spec**, that cites the implemented spec; and a **correction commit** that more correctly implements the same described system moves the implementation tag to that commit.
- **Directives over gates.** Behavioural obligations are phrased as directives agents must follow, not enforcement tooling that blocks writes.
- **Variant parity.** A capability exists only when present in all variants; partial rollouts are incomplete by definition. Each variant implements it in its runtime's native idiom. Parity covers the method's capabilities, never a runtime's feature list: a feature one runtime supplies and another lacks — plan mode, to-dos, MCP — is not manufactured for parity's sake.
- **Capability sourcing.** Source a capability in strict order: (a) what the runtime already provides; (b) a popular, well-maintained plugin; (c) shipped code. Drop to a lower rung only when the higher rung cannot serve.
- **Git owns history.** Documents never embed changelogs; version control is the sole history mechanism.

## Scope

**Included:** agent prompt definitions per variant and their runtime adapters (extensions, packages, configuration); shared analysis skills (spec selection, roadmap comparison, code reviews); deployment scripts; the document conventions available to managed projects — `VISION.md` and `specs/` form the required minimum (principle 7); `roadmaps/`, `approaches/`, and project plans are opt-in.

**Not included (yet):** planning-projection software (velocity/risks/deviations); automated enforcement tooling for the document workflows; evaluation/benchmarking of agent performance; pre-imposed templates or starter approaches that a project must adopt.

## Future directions

- Execute `roadmaps/RM02_document_coherence.md` (principle 3's economics).
- Planning-projection companion software (principle 6), when the need materializes.
- Tentative horizon: a **project event log** for what slips between documents and git — rejected alternatives, signed-off deviations from approaches, incident/QA narratives, decision chronology. Events, not state: must never become a changelog-in-disguise (PRINCE2's daily/lessons logs are the pattern). First spec stubbed as EL01, hosted by that roadmap.
- Tentative horizon: a project-scaffolding wizard (explicitly not a current feature).
- Additional runtime variants and analysis skills, as needs emerge.
- **Non-settled: what "portable" claims.** The shipped prompts are portable text, and a managed project can be set up by placing them by hand, so the method's documents travel anywhere. The convenience scripts are a separate matter: the deployment script and this repository's own QA harnesses assume a POSIX shell, and a managed project's testing entry point on Windows would be a `.ps1` or `.cmd` rather than a shell script. Whether *portable* in *What this is* means portable across runtimes — which is what variant parity defines and what the variants deliver — or portable across platforms is unsettled, and no document here claims a platform.
