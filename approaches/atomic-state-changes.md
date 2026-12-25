---
modified_date: 2026-12-25
---

# Atomic State Changes

## Principle

State-mutating operations — notably deployments of this system's own assets (for example `deployAgentSystem.sh`) — must be **atomic**: the destination is always left at either its **initial** state or the **intended target** state, never a partially-applied state.

Atomicity is achieved via **snapshot-before-write + restore-on-failure**: snapshot each affected destination to a temp dir, apply the change, verify, and restore the snapshot if any verification fails. It does **not** rely on sync/`--delete` semantics. Synchronisation that removes stale destination files is explicitly **not** performed — atomicity comes from rollback, not deletion.

**Destination install-state metadata is inside the same atomic boundary as the deployed files, never an external annotation of them.** Any manifest recording what is installed at a destination root must be snapshotted before the write (restored to its prior contents, or removed if it did not previously exist), verified together with the copied files, and rolled back with them on any verification failure or reload-triggered rollback after copies have succeeded. No failure path may leave a version stamp disagreeing with the files on disk. Because deployment is copy-only and never purges stale files, a deployed-file inventory also **bounds what a version claim means**: it attests to the last successful deployment to that destination root and the files that deployment wrote, not to a guarantee about every file present there. Stale files from earlier installs and out-of-band changes stay outside the claim, and the inventory makes that boundary inspectable rather than implied.

### Why (rationale)

A false "success" silently breaks adopter environments. This principle emerged from the CQ01 deployment-script bug (in the script now named `deployAgentSystem.sh`), where `opencode.jsonc` was never copied yet the script reported success. Fail-loud-or-rollback is safer than best-effort copy: a failed deployment must leave the environment exactly as it was, and a successful deployment must leave it exactly as intended — partial application is the worst outcome.

### Scope

This is a **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it constrains all vertical work that mutates external state, not a single feature. Any operation that writes outside the repository's own working tree must satisfy this contract.

## Objectives

- No deployment leaves a destination in a partially-applied state.
- Failures are loud (non-zero exit, clear message) or silent-rollback — never silent partial success.
- Stale files in the destination are preserved on rollback, not purged by sync.
- Destination install-state metadata (version, variant, target scope, deployed-file inventory) is snapshotted, written, verified, and rolled back in the same transaction as the files it describes, including on reload-triggered rollback.
- A version claim's meaning is bounded by its inventory: the last successful deployment to that root and the files it wrote, never an assertion about every file present.

## Hypotheses

- Snapshot-to-temp-dir + verify + restore is cheaper and safer than re-implementing idempotent sync logic for each asset class.
- Verification (confirming intended files exist at the destination) is sufficient to catch the "false success" class of bug that motivated this principle.
- A single destination-side manifest written once per deployment root is easier to keep inside the snapshot/verify/restore boundary than metadata embedded in every deployed artifact, and needs no touch of every file on a copy-only update.
- Recording the deployed-file inventory with checksums makes the gap between a version claim and the files actually present at the root delimitable instead of silently assumed away.

## Evidence

- CQ01 (deployment-script redesign, user-approved 2026-08-28) is the first spec that implements this principle: `deployAgentSystem.sh` now snapshots each destination, verifies, and restores on failure instead of best-effort copy.

- **Confirmed user decision of 2026-12-25** — destination install-state metadata belongs inside the atomic deployment boundary. A deployment writes a destination-side manifest recording the version (from `VERSION`), the variant (`default`/`pi`), the target scope (`user` XDG vs `--project <dir>`), and an inventory of the files that deployment wrote with checksums, so a deploy can report the previously installed version before replacing it. The pre-existing manifest is snapshotted before any copy, the new manifest is verified with the copied files, and both are restored together on any verification failure or reload-triggered rollback, so a failed deploy can never leave a version stamp disagreeing with the files on disk. Under the copy-only, no-purge contract the inventory bounds the version claim to the last successful deployment to that root and the files it wrote, not a guarantee about every file present; stale files from earlier installs may remain and sit outside the claim.
