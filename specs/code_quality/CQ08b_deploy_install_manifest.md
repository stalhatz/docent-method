---
code: CQ08b
size: medium
maturity: 10
modified_date: 2026-12-25
approaches: [atomic-state-changes]
implemented_git_tag: specs/code_quality/CQ08b_deploy_install_manifest.md/implemented
---

# Destination install manifest and deployment transition report

## Introduction

A person who installs a tool more than once — on their own machine or into one project after another — needs to know what was already there before the tool overwrites it. Without that memory, every upgrade is an opaque copy burst: the person cannot tell which version they were running, cannot tell whether the new version actually differs from the old one, and has no calm basis for deciding whether to inspect what changed before letting the replacement proceed. That is a matter of trust and control for the adopter, not a cosmetic nicety; the cost of not knowing falls on the person who has to live with the result.

This project ships a deployment script that copies an agent system into a person's runtime directories or into a named project. The script already protects the destination transactionally and activates a running service once the copies are verified, but it keeps no record of which version, variant, or scope it installed, and it says nothing about the version being replaced. This spec adds a separate destination-side install-state file, written once per deployment root inside the existing transaction, and a user-facing transition report printed before any file is written. The report also notes, read-only, when files from the previous installation have been modified outside this deployer, so the person sees that the incoming version is not replacing an untouched baseline. The repository already has a Semantic Versioning file at its root and declares Conventional Commits; its working rule is that Git owns history and documents never embed changelogs, so the "check what changed" guidance points to version control rather than to generated release notes. The governing theme is [Atomic State Changes](../../approaches/atomic-state-changes.md), already extended on 2026-12-25 to record the user's confirmation that install-state metadata belongs inside the atomic deployment boundary. This spec extends the four-phase deployment and rollback contract of [Deployment activates a running OpenCode service after verified copies](CQ08a_deploy_reload_activation.md) without altering its activation guarantees or the copy contract of [Deployment script robustness](CQ01_deployment_script_robustness.md) and [Retire OpenCode V1 and promote V2 as the default variant](CQ08_opencode_v1_retirement.md).

## Current state

The deployment script validates its arguments, checks whether activation pre-flight must warn or abort, snapshots every affected destination, copies the selected variant, verifies each target, prints only verified copy counts, and then activates a running service with one bounded reload unless opted out or running the pi variant. If activation fails after the copies verified, it restores the snapshot and issues one further reload to settle the service on the previous files. Every destination ends at its initial state or its intended target state, never a partial mixture. Copying never purges stale files.

Nothing in that flow records what a successful deployment installed. Each run begins with no knowledge of the previous run's version, variant, or target scope, and prints no before-and-after comparison. The repository's version file and commit history exist, and the Atomic State Changes theme now states the confirmed rule for destination-side install-state metadata, but the deployment script has not yet implemented it.

## Target state

### One destination-side manifest per deployment root

Each successful deployment writes one manifest file at its deployment root: a state-directory location for user deployments and a project-local shared-agent location for project deployments. There is one manifest per deployment root, never one per destination directory, and embedded per-file version metadata is not used. The exact paths are pinned under Technical details.

The manifest carries a schema version, the repository version read from the root version file, the deployed variant (`default` or `pi`), the target scope (`user` or `project`), a timestamp, and an inventory of the files written by this deployment, each with its destination path relative to the deployment root and a checksum of the file as verified at the destination. The inventory is built from the files the deployment actually copied and verified, not from the source tree, and it does not list the manifest itself.

Because deployment is copy-only and never purges stale files, the manifest's claim is explicitly bounded: it attests to the last successful deployment to that root and the files that deployment wrote. It makes no claim about stale files left by earlier installs or about files changed out of band afterwards, and the checksummed inventory makes that boundary inspectable rather than assumed. The schema tolerates unknown keys so a manifest written by a newer deployment script remains readable by an older one.

### Transition report and read-only drift warning before writing

Before the first write of a real deployment, the script reports the transition to the operator using the prior manifest: the previously installed version, variant, and target scope alongside the version, variant, and scope being deployed. When no manifest exists, it reports that no install state was found and names the version being deployed, without inventing a before-and-after comparison. When a manifest exists but is corrupt or unparseable, it prints a warning, treats the prior state as unknown, and proceeds without aborting, so a damaged state file never blocks a deployment. On a same-version redeploy, it says plainly that the destination is already at that version and is being replaced with that version with no version change, and it still deploys and replaces the files; a deployment is never skipped on the strength of a matching version.

| Prior manifest state | Transition report | Deployment proceeds? |
| --- | --- | --- |
| Valid prior manifest | Previously installed version, variant, and scope → version, variant, and scope being deployed | Yes, replaces files; read-only drift check also runs |
| No manifest | "no install state found; deploying X" — no invented comparison | Yes |
| Corrupt or unparseable | Warning, prior state treated as unknown, version being deployed named | Yes, no abort |
| Same version as the repository version | "already at X; replacing with X (no version change)" | Yes, never skipped |

When a valid prior manifest exists, the transition report also performs one read-only drift check before the first write: it recalculates checksums of the files listed in the prior manifest's inventory at their recorded destination paths and compares them with the recorded checksums. If any differ, it prints one warning line, "N installed files differ from version X (modified outside this deployer)", where N is the count of differing inventory files and X is the prior installed version. The warning never aborts the deployment, never auto-restores or repairs any file, and never skips the deployment; the incoming version replaces the files as usual. `--dry-run` performs and prints the same drift warning read-only, along with the same transition report.

The drift check's bound is the prior inventory: only files listed there, at their recorded destination paths, can be checked. Stale files left by earlier installs and files added out of band stay invisible to it; absence of the warning is not a claim that the destination root is untouched. Active drift tooling is explicitly out of scope for this spec: a `--status` or `--check` command, alien or unmanaged-file detection, and repair or restore options belong to a different spec.

When a known prior version differs from the version being deployed, the report also offers a pointer to the repository's Git history for that version range as a way to check what changed. Release notes are out of scope: no release-notes file is generated, stored, or required, and the pointer names Git history under Conventional Commits rather than a local changelog, in line with the working rule that Git owns history and documents never embed changelogs.

In a real run the transition report and its drift check are printed after argument validation and after the activation pre-flight warning gate has passed, so a pre-write abort never prints a misleading "deploying" claim for a run that wrote nothing. With `--dry-run`, the same transition report and drift warning are printed read-only as part of the copy plan, with no manifest writes, no snapshot, no writes, and no service contact. With `--no-reload`, the same transition report and drift warning are printed and the deployment proceeds copy-only with the manifest inside its snapshot and verify boundary.

### Inside the atomic boundary

The prior manifest is snapshotted before any write through the same per-target snapshot bookkeeping and exit cleanup as the copied destinations. The new manifest is written only after all copied files have verified, and is verified itself before the deployment is considered successful. On any copy-verification failure, the prior manifest is restored byte for byte — or removed if it did not previously exist — together with the restored files. On a reload-triggered rollback after copies have succeeded, the same restoration of the prior manifest happens alongside the file restore and the further reload trigger, so no failure path can leave a version stamp disagreeing with the files on disk.

```mermaid
flowchart TD
    A["Validate arguments"] --> B{"Dry run?"}
    B -->|"yes"| C["Read prior manifest, print transition report, drift warning and copy plan, exit 0"]
    B -->|"no"| D{"Activation pre-flight passes?"}
    D -->|"no"| X["Abort before any write"]
    D -->|"yes"| E["Read prior manifest, print transition report and read-only drift warning"]
    E --> F["Snapshot destinations including prior manifest"]
    F --> G["Copy and verify files"]
    G --> H["Write and verify new manifest"]
    H --> I{"All verifications passed?"}
    I -->|"no"| R["Restore snapshot including prior manifest, exit 1"]
    I -->|"yes"| J{"Activation succeeds or not applicable?"}
    J -->|"yes"| S["Discard snapshot, exit 0"]
    J -->|"no"| T["Restore snapshot including prior manifest, one further reload trigger, exit 1"]
```

### What stands

Every existing deployment guarantee stands unchanged: copy-only and no-purge behaviour, truthful verified copy counts, transactional snapshot and rollback, `--dry-run`, `--project`, help pre-scan precedence, activation pre-flight with its multi-session confirmation gate and fail-closed non-interactive behaviour, one bounded reload trigger, the pi copy-only path, and the exit-code table. Adding or updating a manifest, or printing a drift warning, never changes exit codes, never starts or stops a service, never restores or repairs files on its own, and never causes a deployment to be skipped.

## Observable surface

What an operator sees when running the deployment script:

- On the first deployment to a root, the script reports that no install state was found and names the version being deployed, with no before-and-after comparison, and writes one manifest recording that version, the variant, the target scope, a timestamp, a schema version, and the copied files with their checksums.
- On a later deployment, the script reports the previously installed version, variant, and scope followed by the version, variant, and scope being deployed before any file is written; when the versions differ, it also points the operator to Git history for that version range to check what changed, with no generated release notes involved.
- On a later deployment whose previous installation has been edited outside this deployer, the script prints one warning line naming the number of differing installed files and the prior version before writing, then still replaces the files without restoring or repairing anything; only files in the prior manifest's inventory are checked, so stale files from earlier installs and files added out of band are not reported.
- On a corrupt or unparseable manifest, the script prints a warning, treats the previous install state as unknown, and still deploys; it does not abort.
- On a same-version redeploy, the script reports that the destination is already at that version and is being replaced with that version with no version change, and it still replaces the files.
- `--dry-run` and `--no-reload` show the same transition report and drift warning; `--dry-run` writes nothing, while `--no-reload` deploys copy-only with the manifest inside its snapshot and verify boundary.
- If copying or activation fails and the deployment rolls back, the previous manifest is restored or removed along with the files, so the next run's transition report and drift check match the files actually on disk.

This is a functional spec: deployment outputs and destination state change, so it is judged by the user after automatic testing.

## Open questions

None requiring the user. The manifest paths, contents, atomic boundary, transition-report cases, read-only drift warning and its bound, out-of-scope active drift tooling, out-of-scope release notes, and unchanged deployment guarantees are settled. Exact JSON field names, the checksum algorithm, the relative-path base per scope, and exact wording beyond the settled phrases are planner pins.

## Related specs

### Depends upon (if applicable)

- [CQ01_deployment_script_robustness](./CQ01_deployment_script_robustness.md) — Deployment script robustness, implemented and frozen. Its snapshot-before-write, verify, rollback, truthful-count, `--dry-run`, `--project`, and help-pre-scan contract is the transaction this spec places the manifest inside; that contract is inherited unchanged.
- [CQ08_opencode_v1_retirement](./CQ08_opencode_v1_retirement.md) — Retire OpenCode V1 and promote V2 as the default variant, implemented and frozen. Its two-valued variant surface and user/project destination mappings define what the manifest records. CQ01 and CQ08 are cited under Depends upon and do not count toward the amendment-code rule.

### Enables (if applicable)

None.

### Extends (if applicable)

- [CQ08a_deploy_reload_activation](./CQ08a_deploy_reload_activation.md) — Deployment activates a running OpenCode service after verified copies, implemented and frozen. This spec extends its four-phase order and its retained-snapshot rollback boundary so install-state metadata is snapshotted, written, verified, and rolled back together with the copied files, including on reload-triggered rollback. CQ08a's activation pre-flight, warning gate, single bounded reload, failure semantics, opt-out, and exit codes remain in force; CQ08a gains no supersession marker and its implementation tag stays on its own implementing commit. This is the single counted citation that makes `CQ08b` the required amendment code under SO10.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [Atomic State Changes](../../approaches/atomic-state-changes.md) — governing theme, already extended on 2026-12-25 with the user's confirmed decision; cited as an already-updated theme, not edited here.
- [VISION.md](../../VISION.md) (working rule: Git owns history, documents never embed changelogs), [CONTRIBUTING.md](../../CONTRIBUTING.md) (root version file and Conventional Commits), and [VS01_versionner_commit_contract](../versioning/VS01_versionner_commit_contract.md) (version-bump ownership) — supply the version source and the git-history pointer; release notes stay outside this spec.
- [SO10_spec_amendment_codes](../spec_organization/SO10_spec_amendment_codes.md) and [SO06_implemented_spec_freeze](../spec_organization/SO06_implemented_spec_freeze.md) — supply the amendment-code and described-system freeze rules applied here.
- [CQ05_frozen_fixture_qa](./CQ05_frozen_fixture_qa.md) — harness gate for the deployment script's recreated fixtures.
- [logs/competition.md](../../logs/competition.md) and [logs/learnings.md](../../logs/learnings.md) (2026-12-25 entries) — intake findings establishing destination-side install manifests and transition UX as prior art, the manifest-versus-embedded-metadata trade-off, and tolerant handling of missing or corrupt state.
- [RM01_code_quality](../../roadmaps/RM01_code_quality.md) and [RM03_runtime_harnesses](../../roadmaps/RM03_runtime_harnesses.md) — nearest roadmap homes; no roadmap row is claimed by this amendment.

## Technical details

Anchors for the implementation planner; line numbers are orientation and must be re-read before implementing.

- **Code and location.** `specs/code_quality/CQ08b_deploy_install_manifest.md`, code `CQ08b`. Under Amendment-spec Codes (SO10), a suffixed code belongs to a spec citing exactly one other spec across `## Supersedes` and `## Extends`; this spec cites CQ08a under `## Extends` only, so the suffix is required. The `CQ08` family contains `CQ08` and `CQ08a` and no `CQ08b` in the corpus or git history, so `b` is the first free letter and `CQ09` does not apply. The file lives beside CQ08a in `specs/code_quality/`; at landing the implementation tag is `specs/code_quality/CQ08b_deploy_install_manifest.md/implemented`, and no existing spec's tag or frontmatter is changed. Recheck the family at landing in case another draft claimed `CQ08b` meanwhile.
- **Manifest paths.** User deploys: `${XDG_STATE_HOME:-$HOME/.local/state}/docent-method/install-manifest.json`. Project deploys (`--project <dir>`): `<project>/.agents/docent-method-install.json`. There is exactly one manifest per deployment root, not one per destination directory. The user path follows the existing XDG state-home precedent already used by the activation pre-flight's service-registration lookup (`${XDG_STATE_HOME:-$HOME/.local/state}/opencode/service.json`), in its own `docent-method` subdirectory; the project path sits beside the shared `.agents/skills` destination and does not overlap any copied target.
- **Manifest schema.** A schema-version integer for forward compatibility, the repository version read from root `VERSION`, `variant` (`default`/`pi`), `target_scope` (`user`/`project`), an ISO-8601 timestamp, and a `files` array of `{path, checksum}` entries for every file the deployment copied and verified, with `path` relative to the deployment root. Exact field spellings, the checksum algorithm, and the relative-path base for user deploys are planner pins. Unknown keys must be ignored on read; an unparseable file or missing required fields counts as corrupt and triggers the warning-plus-unknown path rather than an abort. The drift check recomputes checksums with the same algorithm the inventory uses.
- **Drift-check placement and bound.** Run the read-only check only when a valid prior manifest was read, before any snapshot or write in a real run and inside the dry-run plan output. For each `{path, checksum}` entry in the prior inventory, resolve the path against the deployment root, recalculate the checksum, and count mismatches and missing files; print exactly one warning line when the count is non-zero: "N installed files differ from version X (modified outside this deployer)". No restore, repair, abort, or skip branch is attached to this warning, and exit codes are unchanged. Entries whose files no longer exist count as differing. Files not listed in the prior inventory, including stale files from earlier installs and files added out of band, are neither read nor reported.
- **Script anchors.** `deployAgentSystem.sh`: header and `print_help` L5–100 (document the manifest, transition report, and read-only drift warning in help text while keeping help pre-scan precedence); argument parsing and dry-run short-circuit L113–235 (the read-only transition report and drift warning join the dry-run plan output); activation pre-flight L237–361 (transition report and drift check run after the gate passes and before the first write); snapshot bookkeeping and `restore_snapshot` / `cleanup` / `trap cleanup EXIT` L387–422 (the prior manifest joins the `SNAP_KEY` / `EXISTED` / `DST_FINAL_ARR` arrays as one more snapshotted destination, so the existing restore path covers it automatically); copy loop and `SUCCESS=1` L424–end (new manifest is written and verified after all file verifications and before `SUCCESS=1` is set, while the snapshot root still exists; on reload-triggered rollback the shared `restore_snapshot` restores or removes it before the further reload trigger). Do not add a purge path, a `--status`/`--check` command, alien-file detection, or repair options, and do not change the exit-code table.
- **Version-history pointer.** Read the root `VERSION` file for the deploying version; when a known prior version differs, format the pointer as a Git history range under Conventional Commits (for example a version range between the prior and deploying tags) without generating or requiring a local changelog file, consistent with `VISION.md:44` and `CONTRIBUTING.md`.
- **Deployment suite sweep.** `tests/test_deployAgentSystem.sh`: extend under its existing bounded-extension mechanism with throwaway homes, per-case fixtures, and `XDG_STATE_HOME` pinned as today; keep every existing assertion green. Add assertions for: first deploy writing exactly one manifest at the pinned root with schema version, `VERSION` value, variant, scope, timestamp, and relative paths plus checksums for both default and pi and for both user and project targets; the no-manifest wording; a second deploy reporting the prior version/variant/scope and the new version/variant/scope with a git-history pointer when versions differ; the exact same-version redeploy wording while confirming the files are still replaced; corrupt manifest warning and non-abort; prior manifest restored byte-for-byte on copy-verification failure and on CQ08a reload failure (including the second-trigger-failure leg), and removed on rollback of a first deploy; `--dry-run` and `--no-reload` printing the same transition report with `--dry-run` writing no manifest; and help documenting the manifest, transition report, and drift warning. Drift legs: seed a valid prior manifest, modify one or two listed destination files out of band, and confirm the exact single warning line naming the differing-file count and prior version, that deployment still replaces the files with exit 0 and no restore of the edited files, and that a stale file from an earlier install plus a newly added out-of-band file produce no drift warning; confirm the same read-only warning under `--dry-run` with no writes. Negative proofs: a manifest left behind by a rolled-back first deploy, a stale version claim after rollback, a skipped same-version deploy, an aborted or restored drift leg, or a drift warning that triggers on unlisted files each turns its leg red.
- **Frozen-fixture harness.** `tests/test_cq05_frozen_fixture_qa.sh`: `deployAgentSystem.sh` is copied into recreated fixtures and invoked by `tests/fixtures/cq05/exercises/uc01_research_mature.sh` with its output discarded, and `ag06_active_qa_mature.sh` greps only source-tree copy lines. No shipped prompt text changes, so no new owner row, exercise, or golden is expected; run the harness as the gate and regenerate a golden only where captured output actually changes.
