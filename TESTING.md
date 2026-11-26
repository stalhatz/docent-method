# Testing

| Suite | How to invoke | What it covers |
|---|---|---|
| Frozen-fixture QA harness | `bash tests/test_cq05_frozen_fixture_qa.sh` | Twelve owner-age cases (CQ03, SO04, NS01, VS01, VS02, AG03, AG05, AG06, AG09, SO08, NS02) built from the current repo trees and compared byte-for-byte against saved goldens. |
| Deployment integration harness | `bash tests/test_deployAgentSystem.sh` | One hundred and thirty-one assertions across core deployment for the three deployable tracks (default V1, transitory `v2`, `pi`), strict mode, argument validation, truthful counts, atomic rollback (including V2), dry-run, `--project` targeting (including V2), replacement-not-coexistence, concurrency, help, and verifier-grant shipping (both `qa-verifier` and `qa-restore`) with no verifier-side floor or helper binary in the shipped configuration and the pi gap unchanged. |
| AG03 permission model | `node tests/test_ag03_opencode_permissions.cjs` | Standalone Node suite for the AG03 permission model: tester, orchestrator, and session-child grants, the eleven history-writing refusals, and their ordering. |
| Verifier provisioning probes | `bash provisionVerifier.sh --check` (add `--negative` for the opt-in negative proofs) | Nine real-machine probes of the provisioned verifier environment: floor removal, discouragement and `/tmp` directive, deny-list refusal, quoted pin guard, findings-only output contract, idempotence, wrapper contract, restore helper, and nothing-ships. |

The frozen-fixture harness also has a `--selfcheck` mode that verifies the harness itself.
