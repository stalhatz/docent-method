---
code: CQ06
size: medium
maturity: 6
modified_date: 2026-09-16
approaches: [atomic-state-changes, skills-location, runtime-idiom-parity]
---

# Agentic-by-default deployment

## Introduction

The system ships an agent team and a set of skills that a person installs into their own environment, and the deployment script is the first thing that person runs. What that script installs by default is therefore a product statement: it decides which way of working the adopter receives without asking. The project has repositioned itself as agentic by default — orchestration is first-class, and adopting the method yields a working development workflow rather than a set of prompts to wire together — and its runtimes are now the orchestrated opencode tree and pi. The non-orchestrated opencode tree is no longer a variant the project supports, yet the deployment script still offers it as the default install, so a newcomer following the script receives the one configuration the product has moved away from. This spec retires that tree and makes the orchestrated tree the default install.

## Current state

The deployment script carries a variant positional with three effective settings: an empty value (the default), `agentic`, and `pi`. The default setting installs the non-orchestrated `opencode/` prompt tree and ships the shared opencode configuration file alongside it; `agentic` installs the `opencode_agentic/` tree instead; `pi` installs the pi package and deliberately does not install the opencode configuration file, which is opencode-specific. Both the user-level target and the project-level target carry the same three-way shape: skills always deploy to the shared cross-harness skills location, the configuration file and the prompt tree follow the selected variant.

The script has been rewritten and hardened (atomic snapshot/rollback, post-copy verification, `--dry-run`, `--project`), and it is covered by an integration suite whose cases exercise the default and explicit variants against sandboxed targets. The suite's default cases currently assert that the non-orchestrated tree is what lands when no variant is named, and the frozen-fixture QA harness reproduces all three trees — including the retired one — as shipped material for its exercises, with per-variant expectations that include the non-orchestrated tree as a scoped-out negative. Several living and frozen documents still describe the project as having three runtime variants.

## Target state

The non-orchestrated `opencode/` prompt tree is retired: it is removed from the repository and is no longer a deployable variant. The orchestrated `opencode_agentic/` tree becomes the default install, so running the deployment script without naming a variant is the same as naming the orchestrated variant. The variant positional becomes two-valued — the default orchestrated install and `pi` — and the shared opencode configuration file continues to accompany the orchestrated install only, never the pi install. The user-level and project-level mappings lose the retired tree's row and its separate "default" label; skills continue to deploy unconditionally to the shared cross-harness location.

The integration suite is updated to assert the new default — an unnamed run lands the orchestrated tree and its configuration file — and to carry no case, fixture, or expectation belonging to the retired tree. This spec also owns migrating the frozen-fixture QA harness and the fixtures and exercises that currently reproduce all three prompt trees as shipped material and assert per-tree expectations: bringing them into line with the two-variant world is part of retiring the non-agentic tree, not a separate follow-up.

The deployment script is renamed, because its current name describes only one of the things it installs while it actually deploys the whole agent system — the orchestrated opencode prompts, the pi package, and the shared skills. The exact new name is left to the implementation planner.

The script's transactional guarantees, verification, `--dry-run` preview, and project target are inherited unchanged from the deployment-script spec; this spec re-scopes only which tree and which mappings the script offers and what the script is called.

## Observable surface

What an adopter sees: running the deployment script with no variant argument installs the orchestrated agent tree and its configuration file, into the user's runtime configuration directory or, with the project option, into the named project. Naming pi installs the pi package and the shared skills, and no opencode configuration file. The help text describes two variants — an orchestrated default and pi — and names no retired tree, and the script itself is renamed to describe what it installs rather than naming only opencode. The non-orchestrated prompt tree is absent from the repository, so no mapping, dry-run preview, or deployment output can mention it. The integration suite reports green against the new default.

## QA

The exercise enabling good user judgement is a real deployment on a sandboxed machine state, using the repository's own trees rather than mocks. The user runs the integration suite, whose default-variant cases must assert that the orchestrated tree and its configuration file land in both the user-level and the project-level targets; then performs one manual deployment with no variant argument against a throwaway home directory and inspects the destinations, confirming the orchestrated prompts and configuration are present, that the skills landed in the shared cross-harness location, and that nothing from the retired tree exists or is referenced. A second manual run names pi and confirms the pi package and skills land while the opencode configuration file does not. The judgement is the user's read of what actually landed.

Because the change also migrates the frozen-fixture QA harness and the script it deploys, the frozen-fixture gate runs before the work is presented as done; the harness's own recreated fixtures must reproduce the two-variant world and pass under the migrated exercises.

## Open questions

1. **Exact new name.** The rename is decided; the name itself is left to the implementation planner. The choice touches the script file, the integration suite, the pi package guide, and any document that names the script.
2. **Documentation sweep.** Living and frozen documents across the repository still describe three runtime variants. Which of those are corrected in the same change (living documents) and which are left as frozen history (implemented specs), and who owns the distinction?

## Related specs

### Depends upon (if applicable)

None. The project's repositioning to two runtimes is an existing decision, not pending work.

### Enables (if applicable)

- [PI01_pi_method_parity](../pi_parity/PI01_pi_method_parity.md) — removing the third tree simplifies the parity surface pi must match.

### Extends (if applicable)

None.

### Supersedes (if applicable)

- [CQ01_deployment_script_robustness](./CQ01_deployment_script_robustness.md) — supersedes the destination-mapping and default-variant portion only. CQ01's transactional snapshot/rollback, post-copy verification, truthful counts, `--dry-run` preview, project target, and file-versus-directory copy semantics remain in force and are inherited unchanged. CQ01 stays frozen as the historical record of the deployment contract.

### Constrained by (if applicable)

- [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) — the theme records the ruling that the non-agentic tree is dropped and measures parity over the whole two-variant set; this spec implements the drop as a deployment surface.
- [Atomic State Changes](../../approaches/atomic-state-changes.md) — the deployment stays atomic; this spec changes what is deployed, never how failure is handled.
- [Skills Location](../../approaches/skills-location.md) — skills continue to deploy to the shared cross-harness location for both targets and all variants.

## Technical details

Anchors for the implementation planner:

- **Variant selection and mappings.** The variant validation accepts `agentic` and `pi` and treats an empty value as the default; the default branch installs the non-orchestrated tree (`copyOpencodeToXDG.sh` L136–142, with the help text at L32–49). The user and project mapping tables this spec supersedes are documented in the deployment-script spec (CQ01 §Destination mappings).
- **Integration suite.** `tests/test_copyOpencodeToXDG.sh` carries the default-variant cases in its core and project groups (e.g. the core "agents populated" assertion and the project default block) and a variant loop over the empty/`agentic`/`pi` settings.
- **Frozen-fixture harness.** `tests/test_cq05_frozen_fixture_qa.sh` recreates the fixture by copying the variant trees as shipped material (`recreate()`, copying `opencode`, `opencode_agentic`, and `pi`); the per-owner exercises under `tests/fixtures/cq05/exercises/` assert per-variant expectations, several of which name the non-orchestrated tree as a scoped-out negative, with matching golden output.
- **Shared configuration file.** `opencode.jsonc` remains the opencode-orchestrated tree's configuration and is deployed for the default/agentic variant only; pi deliberately does not receive it (unchanged semantics).
- **Retirement dependencies.** Deleting `opencode/` makes references in living and frozen documents historical at once; the content-versus-metadata rule for implemented specs governs which are corrected and which stay frozen as history.
- **Roadmap/plan touchpoint.** The code-quality roadmap and the project plan have been re-synced to the two-variant world; they record this spec outside the roadmap's original four-row table, with its placement relative to CQ04 still pending as a plan decision. This spec claims no roadmap membership of its own.
