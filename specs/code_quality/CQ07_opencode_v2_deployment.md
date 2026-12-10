---
code: CQ07
size: medium
maturity: 9
modified_date: 2026-11-19
approaches: [atomic-state-changes, skills-location, runtime-idiom-parity, meta-managed-separation, spec-semantics]
implemented_git_tag: specs/code_quality/CQ07_opencode_v2_deployment.md/implemented
superseded: true
---

# OpenCode V2 deployment track

## Introduction

The method this repository ships is meant to travel across runtimes, and a runtime's next major release arrives while the current one is still doing the work. A person testing that release needs a way to put the new prompt set and its configuration into the same places the runtime already reads, on a machine dedicated to the trial — for example, a laptop testing V2 while a desktop keeps V1 — without disturbing the machine that keeps the day-to-day work going. The repository currently offers two deployable variants — the orchestrated first OpenCode track (V1) and the pi track — and no supported way to install a second OpenCode track at all. Testing OpenCode V2 today therefore means hand-copying files and hand-editing configuration, which is exactly the kind of ad hoc install that silently diverges from the repository and produces a trial that proves nothing about what the project actually ships.

This spec adds a **transitory** OpenCode V2 deployment track: an installation path that puts the new prompt tree and its own configuration into the conventional OpenCode destinations, so the trial machine can develop and test V2 while the working machine stays on V1. It is deliberately not a permanent third variant and not a permanent parity track — it is a measure to remain operational during the transition. Its prompt content starts as the first track's role set and is not yet converted to V2's native idiom; that conversion, and what follows it, belongs to a follow-up spec. The replacement condition is explicit: if V2 proves stable and complete it is intended to replace V1, and V1 is then retired. This spec does not perform that replacement or retire V1; until a replacement lands, V1 remains the default and V2 is opt-in through the `v2` token. The V2 track's declared gap is stated here, at the deployment surface, rather than hidden behind a claim of parity. pi is unchanged, and switching variants on one machine is a replacement at the shared destinations, not a side-by-side install.

## Current state

The deployment script offers a default install and one named variant: no variant argument installs the orchestrated V1 prompt tree together with the shared OpenCode configuration, an explicit `pi` argument installs the pi package, and the non-orchestrated tree that preceded V1 has already been retired. Both the user-level and project-level targets use the same OpenCode destinations for prompts and configuration; skills always deploy to the shared cross-harness location, and pi deliberately receives no OpenCode configuration because it is not an OpenCode runtime.

The V2 prompt tree does not exist in the repository, and the script has no token, help entry, target row, test case, or fixture for it. The deployment integration suite, the frozen-fixture harness, and the living documents that describe the install all encode the two-variant shape: default/V1 plus pi. The first-variant permission suite can be pointed at a different prompt root, but nothing in the normal test path exercises a second OpenCode tree. There is therefore no supported way to install an OpenCode V2 prompt set on a second machine, and no honest statement of what such an install would contain.

## Target state

### The transitory V2 deployment track

The repository grows a transitory deployment track for OpenCode V2, alongside the V1 orchestrated tree and the pi package. It is a directory tree in the repository, not a literal git branch. The deployment script accepts `v2` as a variant token in addition to the existing no-argument default and `pi`, and installs the V2 tree and the V2 configuration into the same OpenCode destinations the default install uses.

The V2 tree begins as a one-time copy of the V1 role set; it is a seed, not a live mirror of V1. It ships the same role files and, in particular, the tester role that the first variant's role set already carries. It is a seed, not a finished V2 encoding: the tree is expected to evolve into V2's native idiom, and converting the prompts and permissions is a separate follow-up spec; this spec owns only the deployment shape and variant wiring. The track's purpose is transition, not permanence: while the working machine stays on V1, the trial machine develops and tests V2; if V2 proves stable and complete, it is intended to replace V1, and V1 is then retired. That replacement and retirement are not performed here — a follow-up spec owns the V2-native conversion and, if the user decides, the replacement and retirement of V1. Until then V1 remains the default and V2 is opt-in. The V2 track is therefore a transitory deployable track with a declared gap, not a permanent third variant and not a permanent parity track; no VISION or parity-theme change is made here.

### Variant mapping

The mapping contract is below. Exact directory spellings are recorded under Technical details; the table names the roles so the contract reads without a second spec.

| Variant | Agent prompt source | Configuration source | User-level target | Project-level target |
| --- | --- | --- | --- | --- |
| default (V1) | the orchestrated V1 prompt tree | the shared OpenCode configuration owned at the repository root | shared skills location; V1 prompts in the user OpenCode agents directory; the shared configuration under the destination's OpenCode configuration name | shared project skills location; V1 prompts in the project OpenCode agents directory; the shared configuration under the project OpenCode configuration name |
| v2 | the transitory V2 track's prompt tree | the separate V2 configuration owned at the repository root, never inside the V2 tree | shared skills location; V2 prompts in the user OpenCode agents directory; the V2 configuration under the destination's OpenCode configuration name | shared project skills location; V2 prompts in the project OpenCode agents directory; the V2 configuration under the project OpenCode configuration name |
| pi | the pi package | none — pi receives no OpenCode configuration | shared skills location; the pi package in the user pi directory | shared project skills location; the pi package in the project pi directory |

Skills deploy unconditionally for every variant and both target levels; no variant receives a private skills copy. The configuration ownership is explicit: the V1 configuration remains the default track's file at the repository root, the V2 configuration is a separate repository-root file that belongs to the V2 track, and the V2 tree itself carries no configuration. Keeping the V2 configuration at the repository root leaves the V2 tree clean and lets the two OpenCode configurations diverge without one standing in for the other. At the destination the V2 file is installed under the conventional OpenCode configuration name, so the runtime finds it without a second discovery rule.

### Command line, validation, and help

The variant positional becomes three-valued: the empty value means default V1, `v2` means the transitory V2 track, and `pi` means pi. The token is `v2`; the directory tree's longer name is not an invocation. Any other token remains invalid and fails before any write. `--project`, `--dry-run`, and `--help` keep their existing shapes: the project target accepts the same three variants, the dry run prints the selected variant and the V2 target rows without writing or snapshotting, and help is pre-scanned so it wins regardless of position and exits successfully.

The help text names the three deployable tracks: the default V1 install, the transitory V2 trial track, and pi. It states that V2 is a transitory trial track, that V1 remains the default until a future replacement, and that replacement and retirement are a follow-up decision. It says which configuration accompanies the OpenCode variants and that pi receives none. It must not present V2 as a permanent third variant or a parity-complete track.

### Install replacement, not coexistence

There is no side-by-side install mode. V1 and V2 share the same OpenCode destinations, so a machine is on one OpenCode track at a time; the separate-machines arrangement — V1 on the working machine, V2 on the trial machine — is the normal case, not a coexistence feature. Deploying one variant after another writes the selected tree and its configuration over the shared destinations. This is replacement at the install surface, not coexistence, and it is distinct from the eventual replacement of V1 by V2: installing V2 to try it neither makes it the default nor retires V1. The script's existing no-delete copy semantics are unchanged, so a file that exists only in the previously installed variant is not purged; the guarantee is that the selected variant's files occupy the shared paths, not that the destination is a clean-room copy.

A failed V2 deployment is covered by the inherited transactional contract: every affected destination is snapshotted before any write, a post-copy verification failure restores the prior state, the command exits non-zero, and no snapshot is left behind. The V2 destinations participate in that contract; this spec changes what is deployed, never how failure is handled.

### Tests, fixtures, and living documents

The deployment integration suite gains V2 coverage for both target levels, the V2 configuration's installed name, the unchanged default and pi behaviour, the new help surface, dry-run, and rollback on a V2 failure. Because the V2 tree may start identical to V1's and the V2 configuration may begin with the same content as V1's, the suite must be able to distinguish them without adding a permanent marker to shipped content; a fixture-side sentinel or fixture-side mutation is the mechanism.

The frozen-fixture harness reproduces the third tree alongside the existing two, and its cross-variant exercises include the V2 tree. The first-variant permission suite is also run against the V2 prompt root to prove the seed inherits the tester role and the permission narrowing that role's spec established; the pi gap is unchanged and no AG03 or AG04 spec text is edited. Goldens are regenerated only where an exercise's captured output actually changes; an unchanged outcome is not rewritten merely because a third tree now sits beside it.

Living documents that describe a two-variant install are brought into line: the script's own help and comments, the integration suite's header and fixture, the frozen-fixture harness's variant note, the testing document's suite description, the project plan's variant language, and the runtime-harnesses roadmap's install-mapping row. The parity claim made by this change covers V1 and pi; the V2 track is recorded as a transitory deployable track, with eventual replacement of V1 as its intended outcome, and is not yet a parity-owed variant. VISION and the runtime-idiom-parity theme are not edited.

## Observable surface

An adopter with the repository can now do the following.

- Run the deployment script with the V2 token and see the V2 prompt tree land in the OpenCode agents destination, the V2 configuration land under the OpenCode configuration name at that destination, and the shared skills land in the cross-harness skills location. The same run with the project option does the same inside the named project.
- Run the script with no variant and see V1 unchanged: the V1 prompt tree and the shared V1 configuration. Run it with the pi token and see pi unchanged: the pi package and skills, and no OpenCode configuration.
- Read the help and see the deployable tracks named — the default V1 install, a transitory V2 trial track, and pi — with V2 described as transitory and the default remaining V1.
- Run a dry run of a V2 deployment and see the planned V2 rows and destinations without any file being written or snapshotted.
- Deploy one variant after another on the same machine and see the selected variant's files written into the shared destinations; the two variants do not appear side by side, and files unique to the previously installed variant are not purged.
- Break a V2 deployment after the snapshot and see the destination return to its initial state, the command fail, and no snapshot directory remain.
- See the deployment integration suite pass with V2 cases, the frozen-fixture harness pass with the third tree reproduced and cross-variant outcomes consistent, and the first-variant permission suite pass against the V2 prompt root.
- See the living install documents describe the install as a default V1 track, a transitory V2 trial track, and pi, stating that V1 remains the default until a future replacement and that V2 is not a permanent third variant.

At landing the V2 prompt files may be identical to V1's, because the V2 tree is a seed; the separately owned V2 configuration and the declared transitory status are where the track starts to diverge, and the follow-up conversion is what makes the prompt content V2-native, with the replacement and retirement of V1 decided there. What does not change: V1 remains the default, pi receives no OpenCode configuration, skills remain cross-harness and shared, and the transactional, verification, count, dry-run, project, and help-pre-scan guarantees are inherited unchanged.

## QA

The exercise is a real deployment against the repository's own trees and a throwaway machine state, not a mock. It has six parts.

1. **Integration suite, V2 cases.** Run the deployment integration suite and confirm the V2 cases land the V2 prompt tree and V2 configuration at both the user and project targets; confirm the installed configuration is the V2 file under the OpenCode configuration name, not the V1 file; confirm the default and pi cases still assert V1 and pi unchanged; confirm the V2 token is accepted, the longer tree name and retired tokens are not, the dry run shows the V2 rows, and the help names all three deployable tracks and describes V2 as transitory.
2. **Manual user deployment.** With a throwaway home directory, deploy V2 and inspect the destination: the V2 prompt files are present in the OpenCode agents directory, the installed OpenCode configuration matches the V2 source rather than the V1 source, and the skills are present in the shared cross-harness location. Where the two configuration sources are identical at landing, the fixture-side V2 sentinel in the integration suite carries the source-selection proof. Then introduce a marker file into the V2-installed destination, deploy V1 into the same home, and inspect the same destinations: V1's files now occupy them, the two variants are not side by side, and the marker file that V1 does not ship is still present because the copy does not delete.
3. **Manual project deployment.** With a throwaway project directory, deploy V2 with the project option and inspect the project's OpenCode agents directory, the installed OpenCode configuration, and the project's shared skills location. Repeat mentally against the user target and confirm the two targets are the same shape rooted differently.
4. **Failed deployment rollback.** Pre-seed a destination with a marker, corrupt the V2 input that fails verification after an earlier V2 target has already been written, run V2, and confirm the command fails, the marker and the earlier destination are restored to their initial state, no partial V2 configuration remains, and no snapshot directory is left behind.
5. **Frozen fixture and seed fidelity.** Run the frozen-fixture harness and confirm it recreates the third tree, its recreate-twice check remains byte-identical, and its cross-variant exercises include the V2 tree with consistent outcomes; confirm any changed exercise output has a matching regenerated golden. Run the first-variant permission suite with its prompt root pointed at the V2 tree and confirm it passes, proving the V2 seed carries the tester role and the narrowed permission surface. Then introduce one deliberate V2-side fault and confirm the relevant check goes red rather than passing silently.
6. **Transitory framing in help and living documents.** Read the help text and the living install documents and confirm they describe V2 as a transitory trial track with an explicit replacement path — V1 remains the default until a future replacement, and replacement and retirement are a follow-up decision — rather than claiming a permanent third variant or a permanent parity track. Confirm the vision statement and the runtime-idiom-parity theme are unchanged by this deployable track.

The judgement is the user's read of what actually landed: the V2 prompt set and configuration in the OpenCode destinations, the shared skills in the shared location, the default and pi surfaces unchanged, and the declared gap and transitory status visible rather than concealed behind a parity or permanence claim.

## Open questions

No blocking questions. The following are resolved working assumptions, stated here so the implementation does not re-litigate them:

1. **Configuration ownership.** The V2 configuration is a separate repository-root file rather than a file inside the V2 tree. This keeps the tree clean and lets V2's configuration diverge from V1's; at the destination it is installed under the conventional OpenCode configuration name. This choice is flagged for the user's awareness in the drafting report, not left open.
2. **Transitory-track framing.** V2 is a transitory deployable track with a declared gap — not a permanent third variant and not a permanent parity track. It exists so V2 work can continue while V1 keeps the working machine; if V2 proves stable and complete it is intended to replace V1, and V1 is then retired. That conversion, replacement, and retirement belong to a follow-up spec, not this one, which performs neither. VISION and the runtime-idiom-parity theme are unchanged. This framing is flagged for the user's awareness.

## Related specs

### Depends upon (if applicable)

- [CQ01_deployment_script_robustness](./CQ01_deployment_script_robustness.md) — supplies the transactional snapshot/rollback, post-copy verification, truthful counts, dry-run, project target, and help pre-scan that this spec inherits unchanged.
- [CQ05_frozen_fixture_qa](./CQ05_frozen_fixture_qa.md) — supplies the frozen-fixture harness and exercises this spec extends to a third tree.
- [CQ06_agentic_default_deployment](./CQ06_agentic_default_deployment.md) — supplies the current two-variant deployment surface and the retired-tree state; its retained portions are the baseline this spec builds on, while its variant-set, destination, and help portion is partially superseded below.

### Enables (if applicable)

- A follow-up V2-native conversion and V1 replacement decision spec (not yet written; code to be assigned) — the transitory V2 track and its installation exist first, so that follow-up can convert the seed to V2's native idiom and then, if the user decides, replace V1 with V2 and retire V1. This spec does not perform that replacement or retire V1.

### Extends (if applicable)

None.

### Supersedes (if applicable)

- [CQ06_agentic_default_deployment](./CQ06_agentic_default_deployment.md) — partially supersedes the variant-set, destination-mapping, and help-text portion only. CQ06's retirement of the non-orchestrated tree, its renamed deployment script, and its frozen-fixture migration remain in force. CQ06 is marked `superseded: true` and cites this spec under `## Superseded by`; its transactional and migration guarantees are inherited, not replaced.

### Superseded by (if applicable)

- [CQ08_opencode_v1_retirement](./CQ08_opencode_v1_retirement.md) — supersedes this spec's V1-default, transitory-V2, `v2`-opt-in, parity-set, help, and living-document-framing surface only. CQ07's transactional deployment contract, configuration ownership, plugin target, and deployment mechanics remain in force and are inherited unchanged.

### Constrained by (if applicable)

- [Atomic State Changes](../../approaches/atomic-state-changes.md) — the V2 deployment is another state-mutating operation and inherits snapshot-before-write, verification, and restore-on-failure; no non-atomic path is added.
- [Skills Location](../../approaches/skills-location.md) — skills continue to deploy once to the shared cross-harness location for both targets and all variants, never to a per-variant skills path.
- [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) — the V2 track is a declared-gap transitory track, not a permanent third variant or a claim that a third variant has reached method parity; the pi variant's declared gap is unchanged, the parity claim made by this change covers V1 and pi only, and the eventual replacement of V1 is a future described-system change outside this spec.
- [Meta-Managed Separation](../../approaches/meta-managed-separation.md) — this spec shapes this repository's own deployment and test surface; it creates no new consult-and-comply duty on shipped prompts.
- [Spec Semantics](../../approaches/spec-semantics.md) — the spec stays one medium unit under notional conciseness and E2E testability, its QA uses a real deployment rather than mocks, and the frozen AG03/AG04 spec texts are left untouched.

## Technical details

Concrete anchors for the implementation planner. The script is `deployAgentSystem.sh`; the V2 tree is `opencode_v2/`; the V2 configuration is `opencode_v2.jsonc`.

Exact destination mapping:

| Variant | Source | User destination | Project destination |
| --- | --- | --- | --- |
| default (V1) | `./opencode_agentic` | `~/.config/opencode/agents` | `<dir>/.opencode/agents` |
| default (V1) | `./opencode.jsonc` | `~/.config/opencode/opencode.jsonc` | `<dir>/.opencode/opencode.jsonc` |
| v2 | `./opencode_v2` | `~/.config/opencode/agents` | `<dir>/.opencode/agents` |
| v2 | `./opencode_v2.jsonc` | `~/.config/opencode/opencode.jsonc` | `<dir>/.opencode/opencode.jsonc` |
| pi | `./pi` | `~/.pi` | `<dir>/.pi` |
| all | `./skills` | `~/.agents/skills` | `<dir>/.agents/skills` |

- **Script: variant parsing.** `deployAgentSystem.sh` L65–97 parses the positional; the only accepted named variant today is `pi` at L84–91. Add `v2` as an accepted token, keep `pi`, keep the empty default, and keep everything else (including the retired `agentic` token and the tree-name `opencode_v2`) an error. The "only one variant" guard at L85–88 stays.
- **Script: help.** The usage line and variant list at L35–53 must show `[v2|pi]` (or an equivalent three-valued form), describe the default V1 install, the transitory V2 trial track (including that V1 remains the default until a future replacement), and pi, and state that both OpenCode variants receive an OpenCode configuration while pi receives none. The help pre-scan at L55–63 is unchanged.
- **Script: target building.** The config block at L117–124 currently copies `./opencode.jsonc` for every non-pi variant; it becomes source-selecting: `./opencode.jsonc` for the default, `./opencode_v2.jsonc` for `v2`, and no config for `pi`, with the same destination directories. The agents block at L126–139 adds an `opencode_v2` branch that targets the same OpenCode agents directory as the default branch. `add_target` at L104–108 gains an optional fourth destination-name argument backed by a `DST_NAME` array; `dst_final_for` at L142–149 uses that name for file targets and falls back to `basename(SRC)` for every existing target; `copy_to` passes the name for file targets. This is required because the V2 configuration must land as `opencode.jsonc`, not `opencode_v2.jsonc`; the default and pi targets keep byte-identical behaviour.
- **Script: inherited machinery.** Dry-run L151–163, snapshot L165–219, and the truthful-count rule are unchanged and automatically cover V2 once the target list contains it. The copy/verify block L221–260 keeps its snapshot, verification, restore, and bookkeeping behaviour and gains only the destination-name pass-through for file targets. The snapshot root formula at L21 and the `SUCCESS`/restore bookkeeping stay as they are. Do not add a variant-specific snapshot path.
- **Repository shape.** Create `opencode_v2/` as a copy of the V1 role set (the files under `opencode_agentic/`), and create `opencode_v2.jsonc` at the repository root. The V2 configuration is not placed inside `opencode_v2/`. The tree may be identical to V1 at landing; the follow-up V2-native conversion spec owns its divergence and the replacement decision. Do not add a marker file to shipped V2 content solely to make tests distinguishable.
- **Integration suite.** `tests/test_deployAgentSystem.sh`: extend `make_fixture` at L30–39 to copy `opencode_v2/` and `opencode_v2.jsonc`; the current fixture copies only `opencode_agentic/`, `pi/`, `skills/`, and `opencode.jsonc`. Add a V2 distinction mechanism in the fixture (a sentinel edit or content mutation in the fixture's V2 copies), since the shipped V2 tree may start identical to V1 and the configuration may too. Cover V2 in the core group (around L62–73), argument validation (L85–113), truthful counts (L118–139), atomic rollback (L144–163), dry-run (L168–192, especially the variant loop at L173), project target (L197–216), and help (L248–277). The rollback case currently corrupts `$fx/opencode_agentic` at L153; add a V2 analogue that corrupts the V2 agents source so a later V2 target fails and the earlier V2 config write is rolled back. Update the suite's header comment at L2 and any assertion counts.
- **Frozen-fixture harness.** `tests/test_cq05_frozen_fixture_qa.sh`: `recreate()` at L202–212 must also copy `opencode_v2/` into `$dest/shipped/opencode_v2`. The cross-variant test 1 at L308–433 currently compares `opencode_agentic` and `pi` per owner; include `opencode_v2` in those runs and assert the V2 outcome matches the seed. The owner registry at L154–160 and the harness variant note at L121–123 should mention the third tree. The negative group at L1026–1132 currently targets `shipped/opencode_agentic` and `shipped/pi`; add at least one V2-targeted negative that proves the V2 shipped copy is actually read (for example, mutating the V2 tester copy and requiring the seed-fidelity/AG03 check to go red), or place that proof in the AG03 seed-fidelity check.
- **Exercise touchpoints.** The exercises that explicitly enumerate shipped trees need a V2 decision, because the harness now reproduces it: `ns01_session_mature.sh` L51–53 loops over `shipped/opencode`, `opencode_agentic`, and `pi` and must include `opencode_v2` in the no-second-skill-copy check; `vs01_contract_mature.sh` L7 and L41–65 and `vs02_landing_mature.sh` L42–57 assert the two parity variants twice and should stay about the parity pair unless the claim is "every shipped tree"; `so04_maturity_init.sh` L124–125 and `cq03_stub_developed.sh`/`cq03_stub_mature.sh` L37 choose candidate trees explicitly and should not silently treat V2 as the parity pair. Where an exercise's captured output changes, regenerate the corresponding golden under `tests/fixtures/cq05/exercises/*.golden`; where the outcome is unchanged, leave the golden alone.
- **AG03 seed fidelity.** `tests/test_ag03_opencode_permissions.cjs` reads `AG03_PROMPT_ROOT` at L36 and defaults to `opencode_agentic`; the negative proofs copy the prompt root at L574–575. Run it from the repository root with an absolute V2 path: `AG03_PROMPT_ROOT="$PWD/opencode_v2" node tests/test_ag03_opencode_permissions.cjs`. This is the seed-fidelity check; it proves the V2 copy carries the tester role and the narrowed permission surface. Do not edit AG03 or AG04 spec text.
- **Living-document sweep.** Update the script header and help at `deployAgentSystem.sh` L5–9 and L35–53; the integration-suite header and fixture at `tests/test_deployAgentSystem.sh` L2 and L30–39; the frozen-harness variant note and `recreate` at `tests/test_cq05_frozen_fixture_qa.sh` L121–123 and L202–212; `TESTING.md` L6 (suite description and assertion count); `PROJECT_PLAN.md` L10, L14, L22, and L24 (two-variant language becomes two parity-owed variants plus a transitory V2 deployable track); and `roadmaps/RM03_runtime_harnesses.md` L16, L23, L128–130, and L133 (V2 moves from a watchpoint to a transitory deployable track whose intended outcome is eventual replacement of V1; the parity set remains two and V2 is not a permanent third parity variant; the install-mapping row gains the `v2` transitory track; the open question about V2 install locations is answered for this track because it reuses the OpenCode destinations). `pi/README.md` L111–113 stays valid as written; `README.md`, `VISION.md`, `VOCABULARY.md`, and `approaches/runtime-idiom-parity.md` are not changed by this spec. `roadmaps/RM01_code_quality.md` uses parity language rather than install mapping and is left alone unless it is found to state a two-variant install.
- **Frozen-spec boundary.** Only CQ06 is touched, and only with `superseded: true` plus a `## Superseded by` link naming this spec. No other frozen spec is edited; their two-variant statements remain as history.
- **Roadmap membership.** This spec belongs to the code-quality category (`CQ07`). No roadmap table is edited by this spec, consistent with CQ06's placement outside `roadmaps/RM01_code_quality.md`'s original table; the roadmap may inscribe it later if the user wants that order recorded.
