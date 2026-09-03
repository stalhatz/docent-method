---
code: CQ04
size: big
modified_date: 2026-08-31
---

# Prompt single-source-of-truth

## Introduction

The system's agent prompts exist in three parallel variants — `opencode/`, `opencode_agentic/`, and `pi/prompts/` — totalling ~9 prompt kinds each. They have already drifted semantically: e.g. `opencode/spec.md` is missing the whole "Creating a stub spec" section, and `opencode/roadmap.md` has different stub-creation semantics than the other two. This spec establishes a single generated source so the variants are reconciled and drift becomes detectable. Part of the [code quality roadmap](../roadmaps/code_quality.md).

## Current state

Three variant trees hold near-duplicate prompt files (`approach.md`, `builder.md`, `debugger.md`, `orchestrator.md`, `planner.md`, `projectplanner.md`, `roadmap.md`, `spec.md`, `versionner.md`; `opencode/` lacks an orchestrator and `projectplanner.md`). Hand-maintaining three copies has already produced semantic drift. The conceptual neighbor is the [document coherence roadmap](../../roadmaps/document_coherence.md) — this is a document-coherence problem for the prompt layer specifically. Preserves the behaviours of two implemented specs: MC01's directory-existence gating and AP01's approaches directives must survive unchanged (semantics unchanged, only storage changes).

## Target state

A Poetry + Python + Jinja2 generator, repo-internal only:

- `pyproject.toml` (dependency: `jinja2`);
- `generate.py` — manifest + render loop, with a `--check` mode that diffs generated output against the committed files (drift detection);
- `templates/` tree — base templates with `{% block %}` slots, per-variant child templates expressing only their deltas, shared partials.

**Canonical source:** `opencode_agentic/` (the fullest variant); `opencode/` and `pi/prompts/` are Jinja2 children expressing only their deltas.

**Constraints:** MC01's implemented directory-existence gating and AP01's approaches directives must be preserved exactly. The variant parity working rule (from AP01's rollout checklist) must hold.

Generated files are committed; `--check` runs as drift detection, not as a pre-write gate.

## Open questions

1. **Permission modeling.** How are the opencode frontmatter permission blocks vs the pi extension's `PERSONAS` bash allowlists modeled — as per-variant declared deltas, or as a single unified source?
2. **PERSONAS as stretch goal.** Should the `PERSONAS` table in `persona-permissions.ts` (and its README copy) eventually be generated from the same source?
3. **Generator placement.** Does the generator live under `generate/` or `tools/`?
4. **Delta granularity.** Are per-variant deltas expressed at the block level (Jinja2 `{% block %}` overrides) or as whole-file children? (Block-level is the working hypothesis.)
5. **Drift policy.** When `--check` detects drift, is the resolution "regenerate and commit" or "surface and ask"?

## Related specs

### Depends upon (if applicable)
- [MC01_directory_existence_gating](../minimal_configuration/MC01_directory_existence_gating.md) — the implemented directory-existence gating behaviour in the prompts must be preserved exactly (semantics unchanged, only storage changes).

### Enables (if applicable)
- [document coherence roadmap](../../roadmaps/document_coherence.md) — DC03 (coherence subagent): single-sourced prompts remove its 3-variant rollout tax (advisory sequencing input).

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.