---
code: CQ04
size: big
maturity: 3
modified_date: 2026-09-16
approaches: [meta-managed-separation, runtime-idiom-parity, opt-in-skills]
---

# Prompt single-source-of-truth

## Introduction

The system encodes one development method as agent role prompts, and it ships that method for more than one runtime: each runtime's variant tree carries its own copy of the same prompt kinds. Two copies of the same instructions never stay equal by themselves — one tree gains a section or a behaviour and the other silently lags, so the method a user actually gets depends on which runtime they happened to choose, for reasons no reader of either tree can see. This spec gives the role prompts a single generated source so the variants are reconciled once and drift becomes detectable instead of invisible. Part of the [code quality roadmap](../../roadmaps/RM01_code_quality.md).

## Current state

The `opencode_agentic/` and `pi/prompts/` trees hold near-duplicate prompt files (`approach.md`, `builder.md`, `debugger.md`, `orchestrator.md`, `planner.md`, `projectplanner.md`, `roadmap.md`, `spec.md`, `versionner.md`, plus the session-child prompt introduced by non-interactive sessions). Hand-maintaining the copies has already produced semantic drift while a third tree still existed, and nothing in the current layout prevents it recurring between the remaining two. The conceptual neighbor is the [document coherence roadmap](../../roadmaps/RM02_document_coherence.md) — this is a document-coherence problem for the prompt layer specifically. Preserves the behaviours of two implemented specs: DM01's flag-and-moment discovery governance and AP01's approaches directives must survive unchanged (semantics unchanged, only storage changes).

## Target state

**Required first step — mechanism sourcing.** Before keeping any generator, the spec must establish whether either runtime already provides built-in prompt composition or inheritance — a built-in include or partial, template inheritance, or an equivalent mechanism. This is the Capability sourcing rule's rung (a): what the runtime already provides is tried first, and only if it does not serve do the lower rungs apply. The pre-existing decision to build a generator is therefore **under review**, not settled; the Poetry + Python + Jinja2 generator below is the shipped-code fallback (rung (c)) and stands as the working candidate pending that step. If a runtime built-in suffices for a single authoritative source across the two variants, the generator is **dropped**; if no built-in serves, the plugin rung (b) is checked before the generator is kept.

A Poetry + Python + Jinja2 generator, repo-internal only (kept only if the first step shows no built-in or plugin serves):

- `pyproject.toml` (dependency: `jinja2`);
- `generate.py` — manifest + render loop, with a `--check` mode that diffs generated output against the committed files (drift detection);
- `templates/` tree — base templates with `{% block %}` slots, per-variant child templates expressing only their deltas, shared partials.

**Canonical source:** `opencode_agentic/` (the fullest tree); `pi/prompts/` is the single Jinja2 child, expressing only its deltas.

**Constraints:** DM01's implemented flag-and-moment governance and AP01's approaches directives must be preserved exactly. Variant parity, read through the [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) theme over the two runtime variants, must hold.

Generated files are committed; `--check` runs as drift detection, not as a pre-write gate.

## Open questions

1. **Permission modeling.** How are the opencode frontmatter permission blocks vs the pi extension's `PERSONAS` bash allowlists modeled — as per-variant declared deltas, or as a single unified source?
2. **PERSONAS as stretch goal.** Should the `PERSONAS` table in `persona-permissions.ts` (and its README copy) eventually be generated from the same source?
3. **Generator placement.** Does the generator live under `generate/` or `tools/`?
4. **Delta granularity.** Are per-variant deltas expressed at the block level (Jinja2 `{% block %}` overrides) or as whole-file children? (Block-level is the working hypothesis.)
5. **Drift policy.** When `--check` detects drift, is the resolution "regenerate and commit" or "surface and ask"?
6. **Drift detection without a generator.** If the required first step drops the generator in favour of a runtime built-in, how is drift between the two trees detected? A built-in composition or inheritance mechanism may not offer the generator's diff-based `--check`; does drift detection then need its own answer, or is composition-by-construction sufficient?

## Related specs

### Depends upon (if applicable)
- [DM01_discovery_moments](../discovery_moments/DM01_discovery_moments.md) — the implemented flag-and-moment governance in the prompts must be preserved exactly (semantics unchanged, only storage changes).

### Enables (if applicable)
- [document coherence roadmap](../../roadmaps/RM02_document_coherence.md) — DC03 (coherence subagent): single-sourced prompts remove its cross-variant rollout tax (advisory sequencing input).

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.
