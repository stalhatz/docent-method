---
modified_date: 2026-09-28
---

# Atomic State Changes

## Principle

State-mutating operations — notably deployments of this system's own assets (for example `deployAgentSystem.sh`) — must be **atomic**: the destination is always left at either its **initial** state or the **intended target** state, never a partially-applied state.

Atomicity is achieved via **snapshot-before-write + restore-on-failure**: snapshot each affected destination to a temp dir, apply the change, verify, and restore the snapshot if any verification fails. It does **not** rely on sync/`--delete` semantics. Synchronisation that removes stale destination files is explicitly **not** performed — atomicity comes from rollback, not deletion.

### Why (rationale)

A false "success" silently breaks adopter environments. This principle emerged from the CQ01 deployment-script bug (in the script now named `deployAgentSystem.sh`), where `opencode.jsonc` was never copied yet the script reported success. Fail-loud-or-rollback is safer than best-effort copy: a failed deployment must leave the environment exactly as it was, and a successful deployment must leave it exactly as intended — partial application is the worst outcome.

### Scope

This is a **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it constrains all vertical work that mutates external state, not a single feature. Any operation that writes outside the repository's own working tree must satisfy this contract.

## Objectives

- No deployment leaves a destination in a partially-applied state.
- Failures are loud (non-zero exit, clear message) or silent-rollback — never silent partial success.
- Stale files in the destination are preserved on rollback, not purged by sync.

## Hypotheses

- Snapshot-to-temp-dir + verify + restore is cheaper and safer than re-implementing idempotent sync logic for each asset class.
- Verification (confirming intended files exist at the destination) is sufficient to catch the "false success" class of bug that motivated this principle.

## Evidence

- CQ01 (deployment-script redesign, user-approved 2026-08-28) is the first spec that implements this principle: `deployAgentSystem.sh` now snapshots each destination, verifies, and restores on failure instead of best-effort copy.
