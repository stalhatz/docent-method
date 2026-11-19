---
modified_date: 2026-11-17
approaches: [runtime-idiom-parity, skills-location, opt-in-skills]
---

# Roadmap: runtime harnesses (stub)

> Status: **stub** — research posture only. No new specs are created by this roadmap yet. Future specs are inscribed here only when a testable unit of change appears (functional E2E, refactor auto pass/fail, or docs by explicit agreement). The provision survey below is roadmap-level research, not a spec.

## Long‑term ambition

The same method runs natively and cheaply on every variant: each capability is sourced from the highest rung of VISION's capability sourcing ladder the harness serves (runtime provision → maintained plugin → shipped code), with only the irreducible remainder carried as this system's own prompts, configuration, or skills. "Exploit harness capabilities" means using what the runtime already provides; it never means cloning one runtime's feature list onto another.

## Current state

- The variant set is the two orchestrator-bearing trees, `opencode_agentic/` and `pi/`, and a transitory V2 deployment track (`opencode_v2/` plus its own repository-root configuration, CQ07) reuses the OpenCode destinations without joining the parity set. The non-agentic `opencode/` tree is retired by CQ06 (implemented; partially superseded by CQ07).
- Skills deploy once to the cross-harness `.agents/skills` location and are portable to other readers (Codex, Cursor, Copilot) with no parity owed.
- pi method parity (PI01, stub) names the gaps: no in-process subagents, so orchestration must be automatic in pi's idiom; no machine-readable agent catalogue; per-gap sourcing undecided. NS01's `pi -p` spawn precedent is the only proven pi-native orchestration shape, and it lives inside one capability.
- CQ04's rung-(a) recheck (does either runtime provide prompt composition or inheritance?) is open; its outcome constrains any future sourcing claims.

## Assumptions & constraints

- **Variant set = two.** Parity is measured over `opencode_agentic/` and `pi/` only. Other `.agents/skills` readers get portable skills per [skills-location](../approaches/skills-location.md); they are not owed roles, workflows, or artifacts. Stretching the set to *parity* (opencode v2 joining as a supported parity variant, emerging harnesses as supported variants) is a future user decision, not a commitment here — V2 now exists only as a transitory deployable track, and the rest are research watchpoints below.
- **Exploit ≠ clone** ([runtime-idiom-parity](../approaches/runtime-idiom-parity.md)): plan mode, to-dos, MCP are not manufactured for pi; no feature-list parity.
- **Efficiency within idiom.** The cheap port that bends a runtime into another's shape is rejected; each variant realises the method in its native idiom.
- **Directives over gates** (VISION): harness features (hooks, gates, CI-style checks) are never turned into enforcement machinery.
- **Use what you need** (VISION principle 7): nothing here imposes harness-specific workflow on managed projects.
- **Placement** ([opt-in-skills](../approaches/opt-in-skills.md)): shared bodies in skills, irreducible per-variant pieces in prompts/configuration.
- **Model-API standard (user decision 2026-09-16).** The OpenAI-compatible model API is the only attempt at a standard and therefore the entry ticket: a harness is an acceptable watchpoint only if it natively accepts a custom OpenAI-compatible endpoint (base URL + key + model). Vendor-locked harnesses are out of scope and are removed from the watchlist, not tracked.
- This roadmap carries no planning numbers; any sequencing is calendarized in the project plan, not here.

## Planned specs

No new specs yet — research first. Inscription is many-to-many: a spec inscribed here keeps its existing inscriptions elsewhere.

| Code | Spec | Inscription in this roadmap | Status |
|---|---|---|---|
| [CQ06](../specs/code_quality/CQ06_agentic_default_deployment.md) | Agentic-by-default deployment | Inscribed for its **variant-set limb** (retire `opencode/`, two-variant default); its deployment-correctness limb stays inscribed in code_quality | stub (in progress) |
| [PI01](../specs/pi_parity/PI01_pi_method_parity.md) | pi method parity | Inscribed as the **pi-limb instance** (automatic orchestration in pi idiom, catalogue, per-gap sourcing) | stub |
| CQ03 / CQ04 | Extension hardening / Prompt single-source | **Touchpoints, not inscribed.** CQ03's `PERSONAS` adapter surface and CQ04's permission-modeling + rung-(a) questions are seams this research reads; membership only if a testable unit of change emerges | — |
| — | *(no survey spec)* | The provision survey (what each harness provides) is roadmap-level research below, deliberately not a spec: per user rule, no spec that only produces spec text | research |

## Roadmap-level research (not specs)

Conducted in the roadmap document and discussion, before any spec is stubbed:

1. **Provision survey.** What do the two harnesses already provide that the method could source from — prompt composition/inheritance, subagent or session spawn, agent/catalogue advertisement, permission enforcement, skill loading? Per-gap rung recorded; descent to plugin/shipped code only on shown failure of the higher rung.
2. **Watchpoints (no commitments).** pi plugins, opencode v2, emerging harnesses: tracked for provisions that would change a rung decision or justify a variant-set stretch. A watchpoint becomes roadmap scope only by explicit user decision.
3. **Spec-formation rule.** A research finding becomes a stub spec only when it names a testable unit of change with an owner, an observable surface or pass/fail verdict, and a rung justification.

## Provision comparison (research in progress)

This comparison records one fact per row (harness + status + statement) so that every future sourcing-rung decision (runtime provision → maintained plugin → shipped code) is taken on evidence rather than assumed; each capability keeps its sourcing question as a paragraph below its table, and no table proposes a spec.

### Role prompt composition / inheritance (includes, partials, blocks)

| Harness | Status | Statement |
|---|---|---|
| opencode | known | Frontmatter shape (`description`, `mode: primary`, `color`, `temperature`, `permission:` blocks with per-tool allow/deny incl. bash glob lists) carries per-role deltas, e.g. `opencode_agentic/orchestrator.md` L1–23 |
| opencode | open | Whether opencode v2 provides any built-in prompt composition, include/partial, or inheritance mechanism beyond frontmatter + subagent dispatch |
| pi | known | Frontmatter-less headers (only `description`), e.g. `pi/prompts/orchestrator.md` L1–3; prompt deltas (dropped mode/temperature/colour, no webfetch) are hand-maintained per PI01 |
| pi | open | Whether pi exposes any template composition, extension-contributed prompt assembly, or `--prompt-template` composition beyond single-file load |

Sourcing question: if neither runtime provides composition, does the method keep a repo-internal generator (CQ04 candidate, rung c), and what plugin rung (b) must be checked first; watchpoint: opencode v2 template story.

### Orchestrator → role dispatch (how one role invokes another)

| Harness | Status | Statement |
|---|---|---|
| opencode | known | In-process subagents (`mode: subagent` vs `primary`, `task` permission `allow` in orchestrator frontmatter) |
| opencode | open | Exact opencode v2 subagent/registry API surface this system relies on vs. incidental wording in prompts |
| pi | known | No in-process subagents by design; current fallback is "Working in pi" delegation to the user (`pi/prompts/orchestrator.md` L96–103: name the next persona + handoff, or do small steps directly) |
| pi | known | Proven precedent only: NS01 pi parent spawns child `pi -p` subprocesses via bash with `--prompt-template <path>` |
| pi | open | Whether pi exposes an extension process/spawn surface or orchestration plugin that could carry dispatch without shelling out |

Sourcing question: which dispatch shape is genuinely pi-native (extension spawn vs. published orchestration package vs. prompt-driven delegation over a catalogue), and what is the opencode-limb equivalent baseline it is measured against for method parity?

### Agent / catalogue advertisement (listing + when-to-use + handoff shape, machine-readable)

| Harness | Status | Statement |
|---|---|---|
| opencode | open | What opencode natively exposes as a machine-readable agent listing (subagent registry, description advertisement, slash-command metadata) beyond prompt files |
| opencode | open | What the orchestrating model reads when it chooses a delegate |
| pi | known | Nothing machine-readable exists in-repo; only human surfaces (slash-command autocomplete, `pi/README.md`, `PI_PERSONA` aliases in `persona-permissions.ts` header); working idea only: an orchestration package advertising an agent catalogue (PI01) |
| pi | open | What pi already exposes (prompt-template listing, command metadata, extension contributions) that a catalogue could build on |
| pi | open | Whether any maintained pi plugin already provides a catalogue |

Sourcing question: for each harness, is discovery already provided (rung a), available as a maintained plugin (rung b, watchpoint: pi plugins index), or must it be shipped (rung c) — and what is the minimal catalogue shape (name + when-to-use + handoff) the orchestrator needs?

### Permission enforcement (per-persona tool allowlists)

| Harness | Status | Statement |
|---|---|---|
| opencode | known | Declarative `permission:` frontmatter blocks per prompt file (read/glob/grep/edit/task/bash with allow/deny), enforced by the runtime itself |
| pi | known | No built-in per-agent sandbox; enforced at runtime by shipped extension intercepting `tool_call` (`pi.on("tool_call")`) against the `PERSONAS` table in `pi/extensions/persona-permissions.ts` (bash prefix matches, write/edit path globs, `askTools`, `UNRULED_TOOL_DEFAULT = "allow"`) |
| pi | open | Whether any maintained pi plugin now provides per-agent permissions so the shipped extension could move up a rung |

Sourcing question: does the pi extension stay bottom-rung shipped code, or does a runtime provision or maintained plugin now serve; and how are opencode frontmatter blocks vs. `PERSONAS` allowlists modelled without duplicating the source (CQ04 open Q1/Q2 seam, read here, owned there)?

### Session / child execution surface (bash / process for spawning subordinate runs)

| Harness | Status | Statement |
|---|---|---|
| opencode | open | What opencode exposes for a parent run to spawn and supervise child sessions (subagent task surface vs. shell-out) |
| opencode | open | Which surface NS01's opencode path actually uses |
| pi | known | NS01 pi path uses bash tool to run child `pi -p` invocations coordinated through git alone, plus `sessionchild` persona and its permission rows as the existing example |
| pi | open | Whether pi extensions expose a first-class process-execution surface distinct from the bash tool |
| pi | open | What the supervision/relay limits of any such surface are |

Sourcing question: which execution surface per harness is the native idiom for subordinate runs (in-process call vs. child session vs. extension spawn), and does ordinary orchestration reuse the NS01 precedent or need its own answer (PI01 Q2/Q5)?

### Skill loading + placement (shared capability bodies)

| Harness | Status | Statement |
|---|---|---|
| opencode | known | Skills deploy once to cross-harness `.agents/skills` per skills-location |
| opencode | open | Exact opencode skill discovery/loading semantics (which parent paths read, precedence, on-demand vs. always-loaded) for current as well as v2 |
| pi | known | pi reads `.agents/skills` natively per skills-location |
| pi | open | pi's exact skill discovery/loading semantics (paths, precedence, on-demand loading behaviour) |
| pi | open | Whether any pi plugin alters skill loading |

Sourcing question: is there any per-harness skill-loading delta the method must respect (placement, naming, precedence), or does single-deploy to `.agents/skills` cover both variants with zero per-runtime branches?

### Deployment / install mapping (what lands where per variant)

| Harness | Status | Statement |
|---|---|---|
| opencode | known | Deployment script installs the orchestrated tree + `opencode.jsonc` as the default mapping (two-variant install: orchestrated default, `pi`); mapping tables documented in CQ01/CQ06; a transitory V2 track installs `opencode_v2/` and its own configuration under the same OpenCode destinations, the configuration landing as `opencode.jsonc` (CQ07) |
| opencode | open | Whether opencode v2 changes install locations, config names, or variant conventions the mappings assume — answered for the transitory track, which reuses the same destinations and configuration name; the V2-native idiom and provisions stay open |
| pi | known | `pi` mapping installs the pi package + shared skills and deliberately no `opencode.jsonc` (CQ06) |
| pi | open | Whether pi's packaging/install story (`pi install`, manifest shape, global vs. local) is changing in ways that affect the `pi` mapping or the portability contract (CQ02 chain) |

Sourcing question: do the mappings stay as CQ06/CQ07 scope them (the transitory V2 track reusing the OpenCode destinations), or does either harness move underneath (pi packaging, a future V2-native idiom) — and who detects that drift?

### Staleness / drift-detection hooks (anything the harness offers for coherence or parity checks)

| Harness | Status | Statement |
|---|---|---|
| opencode | open | Whether opencode provides any hook, event, or API surface (commit hooks, file watchers, change events, `--check`-like primitives) that advisory coherence/drift machinery could consume without becoming enforcement |
| pi | open | Whether pi provides any hook, event, or extension lifecycle surface usable for advisory staleness/parity signals |
| pi | open | Whether any maintained pi plugin offers change-event or catalogue-refresh primitives |

Sourcing question: is there any harness-native trigger surface for advisory checks (DC04 consumers, CQ04 `--check` analogues), or do all triggers stay repo-side directives with the harness offering nothing — with explicit non-goal: no blocking gates either way?

### Other harnesses of interest (watchpoints only, OpenAI-compatible entry ticket)

Only harnesses that natively accept a custom OpenAI-compatible endpoint are tracked; vendor-locked harnesses are out of scope per the constraint above and are listed under Rejected, not tracked. None below is a supported variant and none is owed parity — a watchpoint becomes scope only by explicit user decision.

| Harness | Why interesting | What to watch |
|---|---|---|
| OpenAI Codex | CLI + cloud delegate agent with custom `[model_providers]` (base URL + Responses wire API); terminal long-run strength | Prompt composition story; agent registry/listing; spawn/supervision surfaces; skill loading paths and precedence; packaging/install conventions; caveat: Responses-only, generic Chat Completions endpoints do not serve |
| Cursor (Anysphere) | Most widely used AI-native IDE; Composer multi-file edits + Background Agents; BYOK + custom base URL + gateway providers; already named as `.agents/skills` reader | Skill discovery/loading semantics and precedence; Composer/agent dispatch primitives; permission/sandbox model; catalogue surfaces; pricing/usage has no bearing on sourcing |
| Cline / RooCode | VS Code agentic runners with dedicated OpenAI Compatible provider (base URL + key + model, `/v1/models` auto-detect); praised for explicit context control | What explicit context controls teach us about catalogue/handoff shape; native tool-calling requirements; skill compatibility; hook surfaces |
| Kilo Code | Dedicated OpenAI Compatible provider with full endpoint URL support and model auto-detect; same lineage as Cline/RooCode | Provider configuration shapes worth borrowing for our own docs; skill compatibility; hook/event primitives |
| Aider | Terminal baseline with `OPENAI_API_BASE` + `OPENAI_API_KEY` documented path; long-lived open source; minimal harness surface | What the method needs with almost no provisions; skill compatibility; model-warning behaviour for unfamiliar models |

Rejected as watchpoints (vendor-locked, no native custom endpoint): Claude Code (Anthropic-shaped only; OpenAI use needs forks or proxies), GitHub Copilot + Agent HQ (account-routed, no generic endpoint), Windsurf + Devin (vendor planes), Gemini CLI / Google Antigravity, Kiro / AWS (method precedent only, not a provision source), Zencoder, JetBrains Junie, Amazon Q Developer.

### What we still need to find out

- Check opencode docs + v2 changelog for prompt composition (includes/partials/inheritance), subagent registry/listing APIs, skill discovery paths and precedence, session-spawn surfaces, and hook/event surfaces; record version-checked negatives where nothing exists.
- Check pi docs, extension API reference, and package/CLI reference for template loading (`--prompt-template` semantics), extension process/spawn surfaces, prompt-template listing or command-metadata APIs, skill loading paths and precedence, packaging/install conventions, and any hook/event lifecycle; record version-checked negatives where nothing exists.
- Survey maintained pi plugins and opencode v2 plugin/extension ecosystems for catalogue advertisement, per-agent permissions, orchestration/spawn helpers, and change-event primitives; each candidate recorded with maintenance signals, never adopted without a rung justification.
- Track emerging harnesses (anything beyond the two variants + the named `.agents/skills` readers) as watchpoints only: note skill-format compatibility and any provision that would change a rung decision, without committing to a variant-set stretch.
- Confirm the no-manufacture boundary per row (plan mode, to-dos, MCP and their future equivalents): where a harness lacks a feature the other tree's workflow step assumes, phrase the research question as "what is the native-idiom method equivalent" rather than "how do we port the feature".

## Selected scenario — stub

**Research → testable specs later** (selected; the only scenario at stub stage). The survey and watchpoints above complete first; specs are stubbed only under the formation rule; ordering of any inscribed specs follows dependency (CQ06's variant set first, idiom decisions before catalogue/adapter work). Alternative orderings are premature until the survey exists and are therefore not enumerated here.

## Spec-by-spec assessment (stub)

- **CQ06 (variant-set limb).** Fixes the parity surface everything else is measured against; hence first by dependency. Value and risk are assessed in the code_quality roadmap; this inscription adds only the variant-set reading.
- **PI01 (pi limb).** The first full instance of this roadmap's ambition; its ten open questions (orchestration idiom, catalogue design, per-gap sourcing, done-criterion) are this roadmap's research agenda for pi, not to be re-litigated here. No assessment beyond that until the survey lands.
- **CQ03 / CQ04 (seams).** Read, not inscribed: CQ03's permission table as the adapter-surface example; CQ04's rung-(a) recheck as the gating precedent for all future "does the harness already provide it?" claims.

## Relationship to existing specs and roadmaps

- **[code_quality roadmap](RM01_code_quality.md)** — neighbour. That roadmap keeps deployment correctness, test runnable-ness, extension correctness, and prompt dedup; this one reads the variant-set and adapter consequences. CQ06 is dually inscribed; CQ02/CQ05 stay there (CQ05's future `TI` inscription unaffected).
- **[document_coherence roadmap](RM02_document_coherence.md)** — neighbour, no overlap. Shared instincts only (advisory machinery, Directives over gates).
- **Future testing-infrastructure (`TI`) group** — explicitly distinct. That planned group owns the *test/QA harness* sense (CQ05 mechanism and followers); this roadmap owns the *runtime harness* sense. The shared word "harness" is the reason for this roadmap's `runtime_` name.
- **Themes.** [runtime-idiom-parity](../approaches/runtime-idiom-parity.md) governs parity/sourcing readings (referenced, never restated); [skills-location](../approaches/skills-location.md) fixes the portable skill path and the no-parity-owed line for other readers; [opt-in-skills](../approaches/opt-in-skills.md) fixes the skill/prompt placement boundary.
- **VISION.md** — Scope/Included (prompts per variant + runtime adapters) charters this work; Variant parity + Capability sourcing are its working rules; additional variants remain a Future-direction item.

## Defer/drop candid assessment

- **Deferred by design:** everything testable. No stub spec is warranted until the provision survey names one under the formation rule.
- **Not deferrable:** the disambiguation this stub records (sense R, two variants, TI group untouched) — it is the stub's whole point.
- **Dropped:** none. **Rejected:** a survey-as-spec (violates the no-spec-text-only rule).
