---
code: CQ06
size: medium
maturity: 9
modified_date: 2026-11-17
approaches: [atomic-state-changes, skills-location, runtime-idiom-parity]
implemented_git_tag: specs/code_quality/CQ06_agentic_default_deployment.md/implemented
superseded: true
---

# Agentic-by-default deployment

## Introduction

The system ships an agent team and a set of skills that a person installs into their own environment, and the deployment script is the first thing that person runs. What that script installs by default is therefore a product statement: it decides which way of working the adopter receives without asking. The project has repositioned itself as agentic by default — orchestration is first-class, and adopting the method yields a working development workflow rather than a set of prompts to wire together — and its runtimes are now the orchestrated opencode tree and pi. The non-orchestrated opencode tree is no longer a variant the project supports, yet the deployment script still offers it as the default install, so a newcomer following the script receives the one configuration the product has moved away from. This spec retires that tree and makes the orchestrated tree the default install.

## Current state

The deployment script carries a variant positional with three effective settings: an empty value (the default), `agentic`, and `pi`. The default setting installs the non-orchestrated `opencode/` prompt tree and ships the shared opencode configuration file alongside it; `agentic` installs the `opencode_agentic/` tree instead; `pi` installs the pi package and deliberately does not install the opencode configuration file, which is opencode-specific. Both the user-level target and the project-level target carry the same three-way shape: skills always deploy to the shared cross-harness skills location, the configuration file and the prompt tree follow the selected variant.

The script has been rewritten and hardened (atomic snapshot/rollback, post-copy verification, `--dry-run`, `--project`), and it is covered by an integration suite whose cases exercise the default and explicit variants against sandboxed targets. The suite's default cases currently assert that the non-orchestrated tree is what lands when no variant is named, and the frozen-fixture QA harness reproduces all three trees — including the retired one — as shipped material for its exercises, with per-variant expectations that include the non-orchestrated tree as a scoped-out negative. Several living and frozen documents still describe the project as having three runtime variants.

## Target state

The non-orchestrated `opencode/` prompt tree is retired: it is removed from the repository and is no longer a deployable variant. The orchestrated `opencode_agentic/` tree becomes the default install, so running the deployment script without naming a variant is the same as naming the orchestrated variant. The variant positional becomes two-valued — the default orchestrated install and `pi` — and the shared opencode configuration file continues to accompany the orchestrated install only, never the pi install. The user-level and project-level mappings lose the retired tree's row and its separate "default" label; skills continue to deploy unconditionally to the shared cross-harness location.

The integration suite is updated to assert the new default — an unnamed run lands the orchestrated tree and its configuration file — and to carry no case, fixture, or expectation belonging to the retired tree. This spec also owns migrating the frozen-fixture QA harness and the fixtures and exercises that currently reproduce all three prompt trees as shipped material and assert per-tree expectations: bringing them into line with the two-variant world is part of retiring the non-agentic tree, not a separate follow-up. The migration is structural: the harness's selfcheck mechanics hardcode cross-variant identical-outcome runs over all three trees, its negative cases write into the retired tree's shipped copies expecting red, and its golden outputs encode three-variant outcomes — all of it is redesigned and regenerated for the two-variant world rather than merely pruned.

The deployment script is renamed, because its current name describes only one of the things it installs while it actually deploys the whole agent system — the orchestrated opencode prompts, the pi package, and the shared skills. The exact new name is left to the implementation planner, with one binding constraint: the name must cover the whole agent system, not just opencode.

The documentation sweep is resolved by this change under the content-versus-metadata rule, following the precedent of VS02 declining to correct frozen VS01's stale claims: living documents that describe the present are corrected in the same change; implemented specs and their attendant plans are left as frozen history; a stub that names the retired mapping is flagged for a future refresh rather than corrected now. The precise document inventory lives under Technical details.

The script's transactional guarantees, verification, `--dry-run` preview, and project target are inherited unchanged from the deployment-script spec; this spec re-scopes only which tree and which mappings the script offers and what the script is called.

## Observable surface

What an adopter sees: running the deployment script with no variant argument installs the orchestrated agent tree and its configuration file, into the user's runtime configuration directory or, with the project option, into the named project. Naming pi installs the pi package and the shared skills, and no opencode configuration file. The help text describes two variants — an orchestrated default and pi — and names no retired tree, and the script itself is renamed to describe what it installs rather than naming only opencode; passing the former `agentic` token is no longer a valid invocation. The non-orchestrated prompt tree is absent from the repository, so no mapping, dry-run preview, or deployment output can mention it. The living documents an adopter reads — the pi package guide, the project plan, the roadmaps' mapping rows, and the deployment principle theme — describe the renamed script and the two-variant install consistently. The integration suite reports green against the new default, and the frozen-fixture gate passes under the migrated, two-variant harness.

## QA

The exercise enabling good user judgement is a real deployment on a sandboxed machine state, using the repository's own trees rather than mocks. The user runs the integration suite, whose default-variant cases assert that the orchestrated tree and its configuration file land in both the user-level and the project-level targets; then performs one manual deployment with no variant argument against a throwaway home directory and inspects the destinations, confirming the orchestrated prompts and configuration are present, that the skills landed in the shared cross-harness location, and that nothing from the retired tree exists or is referenced. A second manual run names pi and confirms the pi package and skills land while the opencode configuration file does not. The judgement is the user's read of what actually landed.

Because the change also migrates the frozen-fixture QA harness and the script it deploys, the frozen-fixture gate runs before the work is presented as done: the harness's own recreated fixtures reproduce the two-variant world, its selfcheck and negative-role exercises pass under the redesigned cross-variant mechanics, and its regenerated golden outputs match the migrated exercises' real output.

## Open questions

None (resolved):

1. **Exact new name.** The rename is decided; the name itself is delegated to the implementation planner under the binding constraint that it covers the whole agent system — the orchestrated opencode prompts, the pi package, and the shared skills — not opencode alone. Candidate directions noted at a survey level: an agents-focused compound (e.g. `deployAgents.sh`), a system-install phrasing (e.g. `deploy_agent_system.sh`, `install-agents.sh`). The resolved touchpoint inventory of the rename is recorded under Technical details.
2. **Documentation sweep.** Resolved per the content-versus-metadata rule for implemented specs, on the VS02 precedent (VS02 declined to correct frozen VS01's stale claims). Living documents are corrected in the same change; implemented specs, their plans, and one historical approaches note stay frozen; a stub reference is flagged for future refresh. The ruling and its full document inventory are recorded under Technical details.

## Related specs

### Depends upon (if applicable)

None. The project's repositioning to two runtimes is an existing decision, not pending work.

### Enables (if applicable)

- [PI01_pi_method_parity](../pi_parity/PI01_pi_method_parity.md) — removing the third tree simplifies the parity surface pi must match.

### Extends (if applicable)

- [CQ05_frozen_fixture_qa](./CQ05_frozen_fixture_qa.md) — this spec migrates the frozen-fixture harness, its fixtures, and its exercises to the two-variant world. CQ05 itself stays frozen; the two-variant harness it becomes is owned by this spec.

### Supersedes (if applicable)

- [CQ01_deployment_script_robustness](./CQ01_deployment_script_robustness.md) — supersedes the destination-mapping and default-variant portion only. CQ01's transactional snapshot/rollback, post-copy verification, truthful counts, `--dry-run` preview, project target, and file-versus-directory copy semantics remain in force and are inherited unchanged. CQ01 stays frozen as the historical record of the deployment contract.

### Superseded by (if applicable)

- [CQ07_opencode_v2_deployment](./CQ07_opencode_v2_deployment.md) — partially supersedes this spec's variant-set, destination-mapping, and help-text portion only. CQ06's retirement of the non-orchestrated tree, its renamed deployment script, and its frozen-fixture migration remain in force; the two-variant deployment surface it defines is replaced by the three-variant surface described there.

### Constrained by (if applicable)

- [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) — the theme records the ruling that the non-agentic tree is dropped and measures parity over the whole two-variant set; this spec implements the drop as a deployment surface.
- [Atomic State Changes](../../approaches/atomic-state-changes.md) — the deployment stays atomic; this spec changes what is deployed, never how failure is handled.
- [Skills Location](../../approaches/skills-location.md) — skills continue to deploy to the shared cross-harness location for both targets and all variants.

## Technical details

Anchors for the implementation planner:

- **Deployment script.** `copyOpencodeToXDG.sh`: three-valued variant positional validation; the default branch installs the non-orchestrated tree at L136–142; the help heredoc (two-variant help text must be rewritten there) at L32–49. Hardened features present and inherited unchanged: atomic snapshot/rollback at L168–222, post-copy verification at L238–263, `--dry-run`, `--project`. The snapshot-directory formula embeds the script's current name (`copyOpencodeToXDG.$$` at L17); after the rename the snapshot root follows the new name, and any suite assertion on snapshot-dir naming follows it.
- **Renamed surface inventory.** The rename touches: the script file itself; the integration suite file (which also renames its embed-usage across `SCRIPT=`, fixture copy, snapshot counting, and the three `Usage:` help assertions pointing at the old name — at the suite's L7, L48, L57, L261, L266, L276); `pi/README.md` L93 (install instruction); `PROJECT_PLAN.md` L110; `roadmaps/RM01` L14 and L57; `approaches/atomic-state-changes.md` L9, L15, L34 and its frontmatter vocabulary. Since the suite file is renamed, the frozen-fixture harness's copy of the script into recreated fixtures (`tests/test_cq05_frozen_fixture_qa.sh` L158) copies the renamed file, and the harness-mechanics note there (L71) follows.
- **Integration suite migration.** `tests/test_copyOpencodeToXDG.sh`: the default-variant cases in the core group (L63–73) and project group (L199–205) currently assert the non-orchestrated `opencode/` tree; they become the new-default assertions for the orchestrated tree. `make_fixture` (L30–40) copies all three source trees and drops the retired one. The dry-run variant loop `for variant in "" agentic pi` (L172) is a dry-run-group mechanic, not the live per-variant coverage — live per-variant coverage exists as separate cases — so shortening the loop to the two survivor settings does not reduce live variant coverage; it must nonetheless stay consistent with it. The `atomic_rollback` case corrupts `$fx/opencode` (L152) to force a later-target failure; it needs a replacement corruption target in the two-variant world (e.g. `$fx/opencode_agentic` or another later-mapped target) so the rollback exercise keeps its later-target failure shape. The invalid-argument group should extend to cover the now-rejected `agentic` token.
- **Frozen-fixture harness migration — structural.** `tests/test_cq05_frozen_fixture_qa.sh`: `recreate()` (L149–160) copies all three trees and stops. The migration is structural, not fixture-pruning: the t1 selfcheck (L276–379) hardcodes cross-variant identical-outcome runs over the non-orchestrated/orchestrated/pi set and must be redesigned for the two-variant world; the t7 negative exercises write into `shipped/opencode/*` expecting red (at L772, L782, L832, L874) and need shipped-copy targets that survive the retirement (the orchestrated tree's shipped copies, analogously); and all golden outputs that encode three-variant outcomes are regenerated against the migrated exercises' actual two-variant output.
- **Exercises.** All six exercise owners under `tests/fixtures/cq05/exercises/` touch the retired tree's shipped copies: `cq03_stub_developed`/`cq03_stub_mature` (L37), `so04_maturity_init` (L125), `ns01_session_mature` (L67, L80–81, L91–92), `vs01_contract_mature` (L42, L66–97), `vs02_landing_mature` (L45, L159–179). Each owner's shipped-tree references re-point to the orchestrated tree's copies, or the relevant assertions re-scope; the scoped-out-negative readings become two-variant readings.
- **Shared configuration file.** `opencode.jsonc` remains the orchestrated tree's configuration and is deployed for the default (orchestrated) variant only; pi deliberately does not receive it (unchanged semantics, inherited from CQ01).
- **Variant-token ruling.** The two-valued positional means the literal `agentic` token moves from variant name to invalid argument. Should the planner prefer keeping it as an accepted synonym for the orchestrated default instead, that is a deviation from this spec's stated two-variant surface and needs explicit sign-off; the default reading here is rejection.
- **Documentation sweep — corrected in the same change (living documents describing the present).** `pi/README.md` install instruction; `PROJECT_PLAN.md` suite-name reference; `roadmaps/RM01` script-name and suite-link lines (its past-tense third-tree mentions stay as history); `roadmaps/RM03` "default/agentic mapping" row (L128) and pi row (L130) re-scoped to the two-variant mapping; `approaches/atomic-state-changes.md` script-name references. Already clean and needing no changes: `README.md`, `VISION.md`, `VOCABULARY.md`, `roadmaps/RM02`, `CONTRIBUTING.md`, and most other approaches documents.
- **Documentation sweep — left as frozen history.** All implemented specs naming the retired tree, the script, or three-variant parity: CQ01, NS01, VS01, VS02, DM01, MC01, SO02, SO03, SO04, AP01, CM01, DO01, DC06; `plans/*.md` attached to implemented specs; and the historical "superseded loci" note in `approaches/planning-document-layers.md` (it describes a past state). The content-versus-metadata rule for implemented specs governs: frozen documents are not corrected to describe a state they never shipped.
- **Documentation sweep — flagged for future refresh.** `EL01` (stub, event-log roadmap) L103 names the `opencode/` embedded-twin mapping (via its dependency on DM01's moment-to-prompt mapping, DM01 L71/L75, where the retired tree's directive-only embedded-twin subsections originate); this is noted in the spec's text for refresh when EL01 is elaborated, not corrected now. Likewise DM01's embedded-twin mapping rows become historical when the tree disappears; DM01 is frozen and the future refresh is EL01's (and any successor's) to handle.
- **Roadmap/plan touchpoint.** The code-quality roadmap and the project plan have been re-synced to the two-variant world; they record this spec outside the roadmap's original four-row table, with its placement relative to CQ04 still pending as a plan decision. This spec claims no roadmap membership of its own, beyond RM03's variant-set limb reading and RM01's deployment-correctness reading already inscribed there.
