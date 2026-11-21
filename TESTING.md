# Testing

| Suite | How to invoke | What it covers |
|---|---|---|
| Frozen-fixture QA harness | `bash tests/test_cq05_frozen_fixture_qa.sh` | Nine owner-age cases (CQ03, SO04, NS01, VS01, VS02, AG03, AG05, AG06) built from the current repo trees and compared byte-for-byte against saved goldens. |
| Deployment integration harness | `bash tests/test_deployAgentSystem.sh` | One hundred and twenty-seven assertions across core deployment for the three deployable tracks (default V1, transitory `v2`, `pi`), strict mode, argument validation, truthful counts, atomic rollback (including V2), dry-run, `--project` targeting (including V2), replacement-not-coexistence, concurrency, help, and AG06 verifier-grant shipping with no verifier-side floor in the shipped configuration and the pi gap unchanged. |
| AG03 permission model | `node tests/test_ag03_opencode_permissions.cjs` | Standalone Node suite for the AG03 permission model: tester, orchestrator, and session-child grants, the eleven history-writing refusals, and their ordering. |

The frozen-fixture harness also has a `--selfcheck` mode that verifies the harness itself.
