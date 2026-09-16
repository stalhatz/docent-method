---
code: PI01
size: big
maturity: 3
modified_date: 2026-09-16
approaches: [runtime-idiom-parity, opt-in-skills, skills-location]
---

# pi method parity

## Introduction

The system's promise is that one method, encoded once, runs on the runtime the adopter already uses: a person chooses a runtime, not a workflow. That promise has a hard part. Runtimes differ in what they give an agent natively. One runtime provides in-process subagents, so an orchestrator can call a role agent directly, hand it a task, and receive its answer inside the same session. pi deliberately provides no in-process subagents, so its orchestrator cannot call a role agent at all: today it tells the person which role to run next and what to hand it. On paper pi carries the same method — the same role prompts, the same workflow steps, the same document artifacts — but a method whose every handoff must be carried by hand is not the working development workflow the project advertises when it says orchestration is first-class. The stake is user-facing: a person who picks pi should get the method, not a manual re-enactment of it. This spec asks what method-level parity for pi actually means, and how pi reaches it in pi's own idiom, without cloning features pi does not have. It is governed by the [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) approach theme, which records what parity across runtimes means and what it does not.

## Current state

The pi variant ships its persona instructions as prompt templates, a runtime extension that enforces per-persona tool permissions, a package manifest, a portability test, and a guide. The roles and workflow steps exist as text, and each persona runs as its own top-level session.

Because pi has no in-process subagents by design, the orchestrator's "Working in pi" section instructs it to delegate by telling the user exactly which persona to run next and what to hand it, or to do small steps itself within its permissions. Every handoff between roles is therefore a step the person performs, and no role invocation ever happens on the orchestrator's own initiative.

A parent/child shape is nonetheless proven inside one capability: Non-interactive Sessions (NS01) has a pi parent spawn child `pi -p` subprocesses through its bash tool — extensions also expose a process-execution surface — and coordinate with them through git alone. That precedent lives only inside the session capability, not in the ordinary role-by-role workflow.

The pi port also drops runtime features the other tree relies on: prompt frontmatter controlling mode, temperature, and colour is discarded; the webfetch tool does not exist; and subagent references in the templates are kept as wording while the personas remain separate top-level sessions. Permissions are enforced by the extension's persona table rather than declared in each prompt. Some capabilities the other runtime supplies are absent in pi by design — plan mode, to-do lists, and the model-context protocol (MCP) — and the method does not require them.

Finally, there is no machine-readable catalogue of the personas for the orchestrating model to read. The available personas are visible to the person through slash-command autocomplete and the guide, not to the model as a delegation surface, so nothing lets the orchestrator discover and dispatch a role agent automatically. The pending "description advertisement" discussion names this gap, and it has no artifact in the repository today.

## Target state (sketch)

Method-level parity is the goal: the same roles, the same workflow steps, and the same document artifacts, judged by whether a person running pi obtains a working loop rather than a set of prompts to carry by hand. Three limbs carry it:

- **Automatic orchestration in pi's idiom.** The pi orchestrator drives role agents itself — for example by spawning and supervising child pi sessions through pi's extension or process surface, following the precedent the session capability established — instead of instructing the person to run the next persona. User sovereignty is preserved: the orchestrator proposes and the person still decides what is written and accepted.
- **A capability catalogue the orchestrating model can read.** pi surfaces its agent capabilities as selectable material — at minimum each agent's name, a when-to-use description, and the shape of the handoff — so the orchestrator can choose a role and dispatch it. The working idea is an orchestration package that advertises an agent catalogue; whether that is shipped code, a plugin, or something pi already exposes is settled by the sourcing order below.
- **Capability sourcing for every gap.** Each gap between the method and pi's current state is closed by sourcing in strict order: first what pi already provides, then a popular, well-maintained plugin, then shipped code. The chosen rung is recorded per gap, and a gap is never closed by shipping code before the higher rungs have been shown not to serve.

Explicit non-goals: plan mode, to-do lists, and MCP are not manufactured for pi. Parity covers the method's capabilities, never a runtime's feature list.

## Open questions

1. **Depth of "the same workflow".** The theme fixes roles, workflows, and artifacts as the unit. How deep does sameness reach for a workflow step whose pi realisation differs — for example a step the other tree performs by calling a subagent and pi might perform by spawning a child session? Which differences are legitimate native idiom, and which are parity gaps?
2. **Automatic orchestration idiom.** How does the pi orchestrator drive a role agent without in-process subagents: an orchestration extension spawning child pi sessions, a published pi package, or prompt-driven delegation over a catalogue? Which of these is genuinely pi-native rather than an imitation of the other runtime?
3. **Capability sourcing per gap.** For each gap — agent discovery/dispatch, inter-agent relay, permission enforcement, session spawning, and the eventual catalogue — decide the rung: what does pi already provide, what plugin already exists, and only then what must be shipped? Which gaps turn out to need no code at all?
4. **Description advertisement / agent catalogue.** How should pi surface agent capabilities to the orchestrating model — an orchestration package's advertised agent catalogue, an extension contribution, or a generated manifest? What does pi already expose (prompt-template listing, command autocomplete, extension contributions) that a catalogue could build on rather than duplicate?
5. **Human handoff versus automatic dispatch.** Today the orchestrator names the next persona to the person. At what point should that become automatic dispatch, and what still requires the person's approval? How is user sovereignty kept intact when the orchestrator selects its own next role?
6. **Method equivalents for absent features.** The theme already refuses feature-list parity: plan mode, to-do lists, and MCP are not manufactured. Where one of those features currently carries part of the method in the other tree — for example a workflow step that assumes a to-do list — how is that part of the method expressed in pi's idiom without cloning the feature?
7. **Drift detection.** How is parity kept as the other tree evolves? Does this depend on the prompt single-source-of-truth work, or does it need its own check?
8. **Division of labour with the theme.** The Runtime Idiom Parity theme now fixes method-level parity, the native-idiom rule, the no-feature-manufacture rule, and the strict sourcing ladder. Which decisions remain this spec's own — in particular, the orchestration idiom and the catalogue design — and which must be read from the theme rather than re-litigated here?
9. **Comparison baseline.** With the theme fixing the variants at the two orchestrator-bearing trees and parity binding over the whole set, what is the baseline pi is measured against — the orchestrated opencode tree's roles, workflows, and artifacts as they stand — and who judges when a divergence is a legitimate native-idiom difference rather than a parity gap?
10. **Definition of done.** What exercise demonstrates parity to the user — a full workflow run on pi with no manual role invocation, a side-by-side artifact comparison, or something else — and who judges it?

## Related specs

### Depends upon (if applicable)

- Non-interactive Sessions (NS01) — implemented; it proves the pi parent/child spawn model and the extension-based permission enforcement this spec would reuse for ordinary orchestration.
- [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) — the horizontal theme that governs what parity means across the two runtime variants and how each capability is sourced.

### Enables (if applicable)

None yet.

### Extends (if applicable)

None.

### Supersedes (if applicable)

None.

### Constrained by (if applicable)

- [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) — parity is measured at the method level over the whole two-variant set, and pi must reach the method's roles, workflows, and artifacts in pi's own idiom rather than by copying the other runtime's feature set; the sourcing ladder the theme carries governs every gap closure here.
- [Opt-In Skills](../../approaches/opt-in-skills.md) — any user-demand-gated procedure this spec adds lands as a skill, with only irreducible per-variant pieces in prompts or configuration.
- [Skills Location](../../approaches/skills-location.md) — shared capability bodies deploy once to the cross-harness skills location, never per-runtime forks.

## Technical details

Anchors for the implementation planner:

- **pi package surface.** `pi/prompts/` holds the persona templates (orchestrator, projectplanner, planner, builder, spec, roadmap, versionner, debugger, sessionchild); `pi/extensions/persona-permissions.ts` holds the `PERSONAS` permission table; `pi/package.json` is the package manifest; `pi/test.cjs` is the portability/behaviour test; `pi/README.md` documents install, aliases, and the permission table.
- **Current delegation model.** The "Working in pi" section of `pi/prompts/orchestrator.md` (L96–103) is where handoffs are delegated to the person today; it names the two fallbacks (delegate to the user, or do a small step directly).
- **Spawn precedent.** NS01's pi path verifies that `pi -p` starts a fresh top-level session per invocation and that `--prompt-template <path>` loads a persona template; pi has no in-process subagents, but a parent runs child `pi -p` instances through its bash tool (extensions also expose a process-execution surface). The session-child persona and its permission rows are the existing example.
- **Dropped/absent features.** Frontmatter mode/temperature/colour and webfetch are already dropped in the pi port; plan mode, to-do lists, and MCP are absent by design and are explicit non-goals, named here so a planner does not reintroduce them under a parity banner.
- **Catalogue gap.** No machine-readable agent catalogue exists in the repository; the only current surfaces are the slash-command autocomplete listing and `pi/README.md`. The orchestration package's advertised agent catalogue is a working idea, not an existing artifact.
- **Variant set.** The non-orchestrated `opencode/` tree is being retired by [CQ06_agentic_default_deployment](../code_quality/CQ06_agentic_default_deployment.md); the parity surface is pi against the orchestrated opencode tree.
- **Approach theme status.** `approaches/runtime-idiom-parity.md` now exists and declares itself the successor to the retired `variant-scope` theme; it fixes method-level parity, the native-idiom rule, the no-feature-manufacture rule, and the strict sourcing ladder. This spec declares it in frontmatter and reads those definitions from it rather than restating them; what remains spec-level is the orchestration idiom and the catalogue design.
