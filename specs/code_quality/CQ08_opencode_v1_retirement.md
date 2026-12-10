---
code: CQ08
size: big
maturity: 10
modified_date: 2026-12-09
approaches: [spec-semantics, atomic-state-changes, runtime-idiom-parity, skills-location, meta-managed-separation]
implemented_git_tag: specs/code_quality/CQ08_opencode_v1_retirement.md/implemented
---

# Retire OpenCode V1 and promote V2 as the default variant

## Introduction

A method that ships an installable workflow owes an adopter one unambiguous default. When two installations of the same runtime are offered — one labelled the working track and one a trial — the adopter must decide which one the project actually stands behind, and every document that names both quietly shifts that decision onto the reader. The stake is a product claim: what the deployment script installs with no argument, and what the vision calls "the OpenCode variant", must be the same thing.

Project-locally, OpenCode V1 is the orchestrated tree installed by default, and OpenCode V2 is a transitory, opt-in track created by OpenCode V2 Deployment (CQ07) to trial the next runtime release while V1 kept the working machine. That track has served its purpose. This spec retires V1 and promotes V2 to the default and sole OpenCode variant, with pi unchanged; the parity set becomes V2 and pi. Four boundaries bind the change. First, promotion is as-is: no general V2-native prompt conversion is performed here, and the remaining conversion stays an open follow-up — V2 is not a pristine copy of V1, because Verifier as a Scoped V2 Tool (AG11) has already converted its verifier and cleanup slice to plugin tools and native permissions, and this spec claims no conversion beyond that. Second, the one named exception is atomic and consists of two files: the researcher prompt is carried from the V1 tree into `opencode_v2/researcher.md`, and the minimal idea-intake invocation and agreement relay is carried from `opencode_agentic/orchestrator.md:155–163` into `opencode_v2/orchestrator.md` in V2's own prompt idiom, so the role is actually reachable rather than merely present; Research at Idea Intake (UC01) described that role as V1-only, so this re-scoping is cited as an extension rather than a silent edit. Third, cleanup is repository-only: an existing installation may retain stale V1 files at its destinations, because the no-delete copy rule is untouched and this spec does not claim destination purging. Fourth, the vision's "preliminary draft" status line is not ratified here; only its variant statement changes. The governing themes are [Spec Semantics](../../approaches/spec-semantics.md), [Atomic State Changes](../../approaches/atomic-state-changes.md), [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md), [Skills Location](../../approaches/skills-location.md), and [Meta/Managed Separation](../../approaches/meta-managed-separation.md).

## Current state

`opencode_agentic/` is the V1 prompt tree and `opencode.jsonc` is its repository-root configuration. `opencode_v2/` is the V2 tree, `opencode_v2.jsonc` its separate root configuration, and `opencode_v2_plugin/` the scoped verifier-and-restore plugin AG11 added; the V2 configuration registers the plugin and carries the two global denies. The researcher prompt exists only at `opencode_agentic/researcher.md`, and its invocation and agreement relay exist only in `opencode_agentic/orchestrator.md:155–163`; `opencode_v2/orchestrator.md` has no researcher step, so the V2 tree currently carries no reachable researcher role.

`deployAgentSystem.sh` has three install shapes: no argument (V1 plus `opencode.jsonc`), `v2` (V2 plus its configuration installed under the conventional name, plus the plugin), and `pi`. Its help at L44–73 describes V1 as the default and V2 as a transitory, opt-in trial; its header at L5–18 repeats that framing and notes that replacing V1 is a follow-up decision. CQ07 owns this surface and is implemented and frozen.

`VISION.md:7` names `opencode_agentic/` and `pi/` as the variants; `VISION.md:3` still marks the document a preliminary draft. `approaches/runtime-idiom-parity.md:11,79` names the same two variants. `roadmaps/RM01_code_quality.md:10,96–97` treats `opencode_agentic/` as the canonical source of the planned single-source generator; `roadmaps/RM03_runtime_harnesses.md:16,23,128–133` records a two-variant parity set plus a transitory V2 track and leaves the V2-native idiom open. `PROJECT_PLAN.md:10,14,22,24`, `VOCABULARY.md:15`, and `TESTING.md:5–7` encode the same two-variant-plus-transitory shape. Historical approach loci — `approaches/variant-scope.md:11` and `approaches/planning-document-layers.md:52` — name V1 in past-tense records, and `approaches/shell-command-discipline.md:13,28,45–46` names V1 as evidence for a rule about compound commands.

The tests encode the three-shape world: `tests/test_deployAgentSystem.sh` carries V1, V2, and pi cases; `tests/test_ag03_opencode_permissions.cjs:36,721` defaults to a V1 root and carries a V1-idiom branch; `tests/test_ag10_verifier_command_named_in_bridge_body.sh:14–30,44–45` carries a V1 leg beside the V2 content leg; and `tests/test_cq05_frozen_fixture_qa.sh` plus its exercises reproduce `opencode_agentic/`, `opencode_v2/`, and `pi/` trees, including exercises that assert the researcher is V1-only at `tests/fixtures/cq05/exercises/uc01_research_mature.sh:39–40,113–132`.

## Target state

### Deletion and promotion

`opencode_agentic/` and root `opencode.jsonc` are deleted from the repository. `opencode_v2/`, `opencode_v2.jsonc`, and `opencode_v2_plugin/` remain and become the canonical OpenCode material; their contents are not rewritten by this spec, except for the single atomic exception below. The `v2` opt-in token and every statement of V2's transitory, trial, or declared-gap status are retired. The parity set is `opencode_v2/` and `pi/`; pi is unchanged and still receives no OpenCode configuration. The V2-native conversion that CQ07 and AG11 defer remains deferred and is not claimed here — the V2 tree keeps the AG11 plugin conversion already in it, and the rest of the tree keeps the current wording.

### The deployment surface

The variant positional becomes two-valued: empty means the V2 default, `pi` means pi, and every other token — including `v2`, `agentic`, and the tree name `opencode_v2` — is rejected before any write. The no-argument install copies `./opencode_v2` into the OpenCode agents directory, `./opencode_v2.jsonc` into the OpenCode configuration directory under the conventional name `opencode.jsonc`, `./opencode_v2_plugin` into the plugin destination, and `./skills` into the shared cross-harness skills location, for both the user and `--project` targets. The pi branch keeps its current mapping. Help names the default V2 install and pi only, states which configuration the OpenCode variant receives and that pi receives none, and no longer describes a trial track, a V1 default, or a follow-up replacement. The transactional snapshot, verification, rollback, truthful-count, dry-run, help-pre-scan, and no-delete copy guarantees are inherited unchanged from CQ01 and CQ07; this spec changes what is deployed, never how failure is handled.

| Invocation | Prompt source | Configuration source | Other |
| --- | --- | --- | --- |
| no argument | `./opencode_v2` into the OpenCode agents directory | `./opencode_v2.jsonc` installed as `opencode.jsonc` | `./opencode_v2_plugin` into the plugin destination; `./skills` always |
| `pi` | `./pi` into the pi directory | none | `./skills` always |
| any other token | none — rejected before writing | none | non-zero exit |

### The researcher carry

The single atomic exception to as-is promotion consists of two files. `opencode_agentic/researcher.md` becomes `opencode_v2/researcher.md`, with its prompt text, least-privilege grants, structured output, and agreement beat unchanged. The minimal idea-intake invocation and agreement relay from `opencode_agentic/orchestrator.md:155–163` is added to `opencode_v2/orchestrator.md` in V2's own prompt idiom: at a firing moment the orchestrator invokes the `researcher` subagent with the pitch and the context it needs, relays the structured draft gist-first under Layered voice with the verbatim draft behind a pointer, asks the user "do you agree?", writes exactly one research-log entry on agreement and nothing on decline, fails fast when the draft reports that existing work already covers the pitch, surfaces an approach conflict with a proposed resolution and the question for the user, and states plainly when external retrieval is unavailable. The step names the same firing moments — new spec pitch, roadmap pitch, and vision change — and leaves bug fixes outside them as the source prompt does. Its purpose is that the role is reachable in V2, not merely present.

The researcher's described system in Research at Idea Intake (UC01) stands outside the tree question — the researcher still drafts external findings, never writes logs or talks to the user, and the orchestrator still owns the agreement beat — and pi keeps its declared gap because it has no external fetch. The deployment gains the prompt through the existing whole-tree V2 directory target, with no new file target and no count change. No other V2 prompt is converted by this exception.

### Documentation sweep

| Surface | Change |
| --- | --- |
| `VISION.md:7` | Name `opencode_v2/` and `pi/` as the variants. Leave the status line at L3, the researcher role at L38, and all working rules untouched. |
| `approaches/runtime-idiom-parity.md:11,77,79` | Name V2 as the OpenCode variant; keep the method-level parity, native-idiom, capability-sourcing, and declared-gap principles. |
| `approaches/shell-command-discipline.md`, `approaches/variant-scope.md:11`, `approaches/planning-document-layers.md:52` | No edit. Their V1 mentions are past-tense evidence and superseded loci, not current variant claims. |
| `roadmaps/RM01_code_quality.md:10,96–97` | Make `opencode_v2/` the canonical source of the planned generator and adjust the two-variant maintenance claim. |
| `roadmaps/RM03_runtime_harnesses.md:16,23,38,128–133` | Replace the transitory-track row with the V2 default; parity covers V2 and pi; the install-mapping row names the single OpenCode track and the plugin destination. The V2-native idiom and provision questions stay open and are attributed to the separate follow-up. |
| `PROJECT_PLAN.md:10,14,22,24` | Replace two-variant-plus-transitory language with V2 default plus pi; keep the plan's projections and decision points otherwise unchanged. |
| `VOCABULARY.md:15` | Name the orchestrated OpenCode variant as V2 in the variant row; keep the researcher, role, and freeze rows. |
| `TESTING.md:5–7` | Describe the two-deployable-track suite, the single OpenCode root for AG03, the V2-only bridge test, and the researcher assertion at the V2 tree. |
| `README.md` | No edit; it does not name V1. |

### Tests and fixtures sweep

| Surface | Change |
| --- | --- |
| `tests/test_deployAgentSystem.sh` | Drop V1 fixtures and cases; make no-argument cases assert V2 tree, configuration, plugin, researcher, and skills; reject the `v2`, `agentic`, and tree-name tokens; re-scope counts, rollback, dry-run, project, help, and QA-tool assertions; update assertion count and header. |
| `tests/test_ag03_opencode_permissions.cjs:36,721` | Default the prompt root to `opencode_v2`; remove the dual-root and V1-idiom branches; keep tester, orchestrator, session-child, history-refusal, and native V2 qa tool assertions. |
| `tests/test_ag10_verifier_command_named_in_bridge_body.sh:14–30,44–45,259–274` | Retire the V1 leg; keep the V2 content assertions as the single bridge check and remove the byte-parallel baseline that named V1. |
| `tests/test_cq05_frozen_fixture_qa.sh` and `tests/fixtures/cq05/exercises/*` | Reproduce V2 and pi trees; update the variant note, owner registry, `recreate()`, cross-variant runs, and negatives; re-scope exercises that enumerate trees (`ns01_session_mature.sh`, `vs01_contract_mature.sh`, `vs02_landing_mature.sh`, `so04_maturity_init.sh`, `cq03_stub_developed.sh`, `cq03_stub_mature.sh`, `ag05_qa_bridge_mature.sh`, `ag06_active_qa_mature.sh`, `ag09_containment_mature.sh`, `ag03_tester_mature.sh`) and the researcher exercise at `uc01_research_mature.sh`; regenerate a golden only where captured output actually changes. |
| `tests/test_ag11_qa_tools_plugin.cjs` | No behavioural change; the plugin it tests is unchanged. |

### Frozen-spec handling

CQ07 is cited under `## Supersedes` for its V1-default, transitory-V2, opt-in-token, and parity-set surface; it gains `superseded: true` and a `## Superseded by` link naming this spec, and its implementation tag stays on commit `54e9621`. Its transactional, configuration-ownership, and plugin-target guarantees are inherited, not replaced. UC01 is cited under `## Extends`: its researcher system stands, and only the tree in which the prompt and its invocation ship is re-scoped; UC01 gains no supersession marker, and its tag stays on its own implementing commit. AG11's and AG10's V1 byte-parallel and V1-leg statements become history; beside those named statements a parenthetical correction records that V1 was deleted by this spec, with tags and maturity unchanged and no further amendment. CQ01, CQ06, CQ05, SO09, and every other implemented spec that names V1 are left as frozen history under the established boundary; plans attached to implemented specs are likewise untouched. CQ04 is unimplemented, so its `opencode_agentic/` canonical-source wording and the matching roadmap row are updated in place, with no amendment.

### Repository-only boundary

"Completely" means the repository: no V1 tree, configuration, mapping, fixture, or living-document claim remains. It does not mean destination cleanup. CQ01's no-delete copy rule stays untouched, so a machine that previously installed V1 may keep stale V1 files at its OpenCode destinations after installing V2; the script copies the selected variant into the shared paths and does not purge files unique to a previous variant. This is stated as present fact in the observable surface rather than hidden behind a claim that an existing installation is cleaned.

## Observable surface

What an adopter sees change:

- Running the deployment script with no argument lands the V2 prompt tree in the OpenCode agents destination, the V2 configuration under the conventional OpenCode configuration name, the QA tools plugin at its destination, the researcher prompt once in the agents directory, and the shared skills in the cross-harness location, for both the user and project targets.
- Passing `v2`, `agentic`, or `opencode_v2` is rejected before any write, and the help names only the V2 default and pi, with no transitory, trial, or replacement language.
- On a new spec pitch, roadmap pitch, or vision change, the V2 orchestrator invokes the researcher, relays its draft under Layered voice with the agreement question, and writes exactly one research-log entry on agreement and none on decline; an "existing work already covers this pitch" finding stops drafting until the user answers.
- The repository contains no `opencode_agentic/` tree and no root `opencode.jsonc`; the vision, parity theme, project plan, vocabulary record, testing record, and both relevant roadmaps name V2 as the OpenCode variant beside pi, while the vision's status line remains a preliminary draft.
- The deployment suite, AG03 permission suite, AG10 bridge test, and frozen-fixture harness pass against the V2 and pi trees, with the researcher assertion at V2 and no V1 root or fixture remaining.
- An installation made before this change can still show stale V1 files at its destinations after a V2 install; the script does not remove them, and no document claims that it does.

This is a functional spec: deployment inputs, outputs, errors, and repository contents change, so it is judged by the user after automatic testing. The documentation limbs move under the explicit precise agreement already given in the pitch and its confirmations; this is not a refactor/testing spec because the observable surface is not unchanged.

## Open questions

None.

## Related specs

### Depends upon (if applicable)

None. The freeze and code rules this spec applies are already implemented.

### Enables (if applicable)

- The remaining V2-native prompt and permission conversion named by [CQ07_opencode_v2_deployment](./CQ07_opencode_v2_deployment.md) and [AG11_verifier_as_scoped_v2_tool](../agent_governance/AG11_verifier_as_scoped_v2_tool.md). This spec promotes the current V2 tree as-is and does not perform that conversion.

### Extends (if applicable)

- [UC01_research_at_idea_intake](../UC01_research_at_idea_intake.md) — Research at Idea Intake (UC01), implemented and frozen. Its researcher system stands unchanged: the draft of external findings, the agreement beat, the no-write and no-user-contact boundary, and pi's declared gap. This spec changes only the tree in which the prompt and its invocation ship, from the V1 tree to V2, and the researcher's continued presence there. UC01 gains no `superseded: true`, keeps its tag, and its text is not rewritten.

### Supersedes (if applicable)

- [CQ07_opencode_v2_deployment](./CQ07_opencode_v2_deployment.md) — OpenCode V2 Deployment (CQ07), implemented and frozen. This spec supersedes its V1-default, transitory-V2, `v2`-opt-in, parity-set, help, and living-document-framing surface only. CQ07's transactional deployment contract, configuration ownership, plugin target, and deployment mechanics remain in force and are inherited unchanged. CQ07 gains `superseded: true` and cites this spec under `## Superseded by`; its tag stays on commit `54e9621`.

### Superseded by (if applicable)

None.

### Touchpoints / constraints

- [CQ01_deployment_script_robustness](./CQ01_deployment_script_robustness.md) — supplies the transactional, verification, dry-run, project, help-pre-scan, and no-delete copy contract inherited unchanged; its mapping rows remain frozen history.
- [CQ06_agentic_default_deployment](./CQ06_agentic_default_deployment.md) — already marked superseded by CQ07; its retirement of the non-agentic tree and renamed script remain in force, and its V1-default mapping is history.
- [CQ05_frozen_fixture_qa](./CQ05_frozen_fixture_qa.md) — its described system is variant-agnostic; the harness and goldens are implementation artifacts updated here, with no amendment to the frozen spec.
- [AG11_verifier_as_scoped_v2_tool](../agent_governance/AG11_verifier_as_scoped_v2_tool.md) and [AG10_verifier_command_named_in_bridge_body](../agent_governance/AG10_verifier_command_named_in_bridge_body.md) — their V1 byte-parallel and V1-leg statements become history; the V2 content and plugin tools stay in force. AG11's `## Extends` citations and AG10's tag are untouched.
- [CQ04_prompt_single_source_of_truth](./CQ04_prompt_single_source_of_truth.md) and [PI01_pi_method_parity](../pi_parity/PI01_pi_method_parity.md) — unimplemented plans; CQ04's canonical tree and the roadmap row naming it are refreshed in place, and pi receives no new work.
- [SO06_implemented_spec_freeze](../spec_organization/SO06_implemented_spec_freeze.md) and [SO10_spec_amendment_codes](../spec_organization/SO10_spec_amendment_codes.md) — supply the described-system/text rule, the parenthetical route, and the code-selection rule applied below.
- [RM01_code_quality](../../roadmaps/RM01_code_quality.md) and [RM03_runtime_harnesses](../../roadmaps/RM03_runtime_harnesses.md) — living documents updated in place; neither gains a planned-spec row for this spec.
- [Atomic State Changes](../../approaches/atomic-state-changes.md), [Skills Location](../../approaches/skills-location.md), [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md), [Meta/Managed Separation](../../approaches/meta-managed-separation.md), [Spec Semantics](../../approaches/spec-semantics.md) — governing themes.

## Technical details

### Code choice

`CQ08` is a base code, not `CQ07a`. Under Amendment-spec codes (SO10), a suffixed code is reserved for a spec citing exactly one other spec across `## Supersedes` and `## Extends`; this spec cites two distinct specs there — CQ07 under `## Supersedes` and UC01 under `## Extends` — so a suffix is invalid and the next free identifier in `code_quality` applies. CQ01–CQ07 exist, no CQ08 appears in the corpus or in git history, and the category directory is the live practice. The file is `specs/code_quality/CQ08_opencode_v1_retirement.md`; at landing the tag is `specs/code_quality/CQ08_opencode_v1_retirement.md/implemented`, and CQ07's tag is not moved.

### Concrete anchors

- Repository: delete `opencode_agentic/` and `opencode.jsonc`; keep `opencode_v2/`, `opencode_v2.jsonc`, `opencode_v2_plugin/`, `pi/`, `skills/`, and `provisionVerifier.sh`. `opencode_v2.jsonc:11–15` already registers the plugin and the two global denies and is not rewritten.
- `deployAgentSystem.sh`: header L5–18, help L44–73, parsing L104–117, configuration selection L146–155, agents and plugin targets L163–178. The `add_target` destination-name mechanism at L125–130 stays; the V2 branch becomes the default branch. Do not add a purge or sync path.
- Researcher, file one: source `opencode_agentic/researcher.md`, destination `opencode_v2/researcher.md`; its frontmatter grants, structured-output blocks, and retrieval-limitation wording stay as they are. The deployment already copies the whole V2 tree, so no new target row is needed.
- Researcher, file two: source `opencode_agentic/orchestrator.md:155–163`, destination `opencode_v2/orchestrator.md`, inserted beside the V2 idea-intake and New-spec-workflow region around L97–105 and ahead of the Discovery initiative at L153. The carried step keeps the three firing moments, the invocation, the gist-first relay under Layered voice with the verbatim draft behind a pointer, the "do you agree?" question, the log-write-on-agreement rule, the fail-fast on `NOVELTY: covered`, the approach-conflict route, and the retrieval limitation, expressed in the V2 orchestrator's own idiom; it names no V1 tree. The V2 prompt already has a Layered voice section around L214, so the relay refers to it rather than restating it.
- Anchors for the document and test sweep are the lines named in Target state; all line numbers are orientation only and must be re-read at implementation time.

### Freeze and change discipline

On implementation this spec freezes its described system: the deletion of V1 from the repository, V2 as the default and sole OpenCode variant, the two-valued token set, the deployed V2 configuration and plugin mapping, the two-file researcher carry and its V2 invocation, the repository-only cleanup boundary, and the documented parity set. A later change to any of those needs a further amendment spec with its own code; wording, structure, and citation improvements that preserve the same system are text revisions; a defective implementation of the unchanged system is a correction commit that moves this spec's tag. The parenthetical corrections in AG11 and AG10 are text revisions beside named statements and do not describe a new system.

### Harness gate

Because shipped prompts and the deployment script change, `tests/test_cq05_frozen_fixture_qa.sh` and `tests/test_deployAgentSystem.sh` run before the work is presented as done. A golden changes only where an exercise's captured output actually changes; no check is weakened or deleted to accommodate the smaller tree set. The frozen-fixture recreate-twice check and cross-variant identity checks stay green over V2 and pi.

### Roadmap and corpus notes

No roadmap table gains a row for this spec. The code is assigned at drafting; no other draft claims CQ08. The `UC` holding prefix is not used because the live categorized practice places code-quality specs in `specs/code_quality/`, and VISION's preliminary status line is explicitly not changed by this spec.
