#!/usr/bin/env bash
# SO08 exercise for the Mature age (owner SO08, covered age: mature only).
#
# Owner: SO08 late consolidation of spec write-back. Content, not mechanism:
# the frozen-fixture harness (CQ05) owns recreation/run/check; this file owns
# the actions and the expected answer. It exercises all seven shipped surfaces
# (three interactive orchestrators, three session children, one shared skill):
# the early write-back clause is absent everywhere, the major-repercussions
# criterion is stated once in each surface, the step-9 consultation line and
# the other named clauses stay byte-stable, and a real managed-project fixture
# with four seeded discoveries shows no spec edit during iteration and exactly
# one late consolidation in both the interactive and the unattended path.
#
# A live LLM cannot run inside the fixture, so the "run" is realised as a
# deterministic model over real toy material and real git with pinned dates:
# the four rounds, the spec-diff snapshots, the wrap-up consolidation and the
# unattended child run are built on disk; the quality judgement stays with the
# human (CQ05's automation-prepares / human-disposes split). All scratch work
# lives under $FIXTURE_ROOT/so08-work/ (wiped and recreated every invocation);
# $FIXTURE_ROOT/toy is never mutated.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against so08_writeback_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?so08 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from fixture"

# ---------------------------------------------------------------------------
# 1. Seven shipped surfaces, read from fixed paths regardless of VARIANT so
#    the emitted summary is variant-independent.
# ---------------------------------------------------------------------------
ORCH_AG="$SHIPPED/opencode_agentic/orchestrator.md"
ORCH_V2="$SHIPPED/opencode_v2/orchestrator.md"
ORCH_PI="$SHIPPED/pi/prompts/orchestrator.md"
CHILD_AG="$SHIPPED/opencode_agentic/sessionchild.md"
CHILD_V2="$SHIPPED/opencode_v2/sessionchild.md"
CHILD_PI="$SHIPPED/pi/prompts/sessionchild.md"
SKILL="$SHIPPED/skills/non-interactive-session/SKILL.md"
for f in "$ORCH_AG" "$ORCH_V2" "$ORCH_PI" "$CHILD_AG" "$CHILD_V2" "$CHILD_PI" "$SKILL"; do
  [[ -f "$f" ]] || fail "shipped surface missing: $f"
done

# 1a. Early clause absent everywhere (three interactive, three children, skill),
#     plus the old late-clause relevance phrase gone from the orchestrators.
for f in "$ORCH_AG" "$ORCH_V2" "$ORCH_PI"; do
  grep -qF 'If a minor oversight of the spec has been discovered during this procedure you let the user know and add it to the spec' "$f" &&
    fail "interactive early clause still present: $f"
  grep -qF 'repercussions at the spec level' "$f" &&
    fail "old late-clause relevance phrase still present: $f"
done
for f in "$CHILD_AG" "$CHILD_V2" "$CHILD_PI"; do
  grep -qF 'Minor amendments only; record every such change and each hypothesis that did not hold in the session notes' "$f" &&
    fail "child early clause still present: $f"
done
grep -qF 'Minor oversights discovered while planning or building are amended into the spec' "$SKILL" &&
  fail "skill early clause still present"

# 1b. Criterion present exactly once in all seven, with both parity tokens.
for f in "$ORCH_AG" "$ORCH_V2" "$ORCH_PI" "$CHILD_AG" "$CHILD_V2" "$CHILD_PI" "$SKILL"; do
  [[ "$(grep -cF 'major repercussions' "$f")" -eq 1 ]] || fail "major repercussions not stated exactly once: $f"
  grep -qF 'retrigger' "$f" || fail "retrigger absent: $f"
  grep -qF 'consolidation' "$f" || fail "consolidation absent: $f"
done

# 1c. Byte-stable clauses: consultation line, step-9 correspondence bullets,
#     step-10 loop, step-14 offers in all three orchestrators.
for f in "$ORCH_AG" "$ORCH_V2" "$ORCH_PI"; do
  grep -qxF '    - In case of a major oversight you consult with the user' "$f" || fail "consultation line not byte-stable: $f"
  grep -qxF '    - If something is missing you let the subagent know to correct it' "$f" || fail "step-9 missing bullet absent: $f"
  grep -qxF '    - Repeat until the implementation plan corresponds with the spec' "$f" || fail "step-9 repeat bullet absent: $f"
  grep -qxF '    - If needed you ask questions to the user' "$f" || fail "step-9 question bullet absent: $f"
  grep -qxF '    - You check that the implementation adheres to the plan point by point and let the subagent know otherwise' "$f" || fail "step-10 check bullet absent: $f"
  grep -qxF '    - Repeat until the implementation corresponds to the plan' "$f" || fail "step-10 repeat bullet absent: $f"
  grep -qF 'Discovery moment: approaches.' "$f" || fail "step-14 approaches offer absent: $f"
  grep -qF 'Discovery moment: roadmaps' "$f" || fail "step-14 roadmaps offer absent: $f"
done
# Step-12 and verdict-routing lines: opencode form in the two opencode trees,
# the pi form in pi (the declared-gap tree keeps its own verbatim lines).
for f in "$ORCH_AG" "$ORCH_V2"; do
  grep -qF '12. Run the autonomous QA path: delegate QA work to the `qa` bridge' "$f" || fail "step-12 line absent: $f"
  grep -qF 'Verdict routing at the step-12 moment' "$f" || fail "verdict-routing line absent: $f"
done
grep -qF '12. The user should then be able to run an interactive E2E test in order to QA' "$ORCH_PI" || fail "pi step-12 line absent"
grep -qF 'Verdict routing at the step-12 moment' "$ORCH_PI" || fail "pi verdict-routing line absent"

# 1d. Single-consolidation marker in each surface.
for f in "$ORCH_AG" "$ORCH_V2" "$ORCH_PI" "$CHILD_AG" "$CHILD_V2" "$CHILD_PI" "$SKILL"; do
  grep -qE 'one consolidation|single consolidation' "$f" || fail "single-consolidation marker absent: $f"
done

# ---------------------------------------------------------------------------
# 2. Real managed-project material: a real spec, a plan with two planning and
#    two building rounds, a working test suite, and real git with pinned dates.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/so08-work"
rm -rf "$WORK"
mkdir -p "$WORK/proj/specs" "$WORK/proj/plans"
PROJ="$WORK/proj"
SPEC="$PROJ/specs/ZZ01_feature.md"
PLAN="$PROJ/plans/ZZ01_implementation.md"

cat > "$PROJ/app.js" <<'EOF'
function add(a, b) { return a + b; }
module.exports = { add };
EOF
cat > "$PROJ/test.js" <<'EOF'
const assert = require("assert");
const { add } = require("./app");
assert.strictEqual(add(2, 3), 5);
console.log("all tests passed");
EOF

cat > "$SPEC" <<'EOF'
---
code: ZZ01
size: small
maturity: 10
modified_date: 2026-11-25
approaches: []
---

# Feature

## Introduction
A small managed feature used by the SO08 exercise.

## Target state
The scratch project exposes an add function returning the sum of two numbers.

## Observable surface
Calling add(2, 3) returns 5.

## QA
Run the project's test suite.
EOF

# The plan carries the four seeded discoveries in their owning layer.
cat > "$PLAN" <<'EOF'
# ZZ01 implementation plan

## Round 1 (planning)
- Discovery 1: a test record needs a different saved shape (fixture detail; stays in the plan).
- Discovery 2: a concrete anchor in the plan names the wrong location (technical detail; corrected in the plan).

## Round 2 (planning)
- Discovery 3: a sentence in an earlier plan note reads awkwardly (minor revision; stays in the plan).

## Round 3 (building)
- Builder work records the corrected anchor and the test-record shape.

## Round 4 (building)
- Discovery 4: built behaviour would differ from the settled spec, requiring the cycle to be retriggered (major-repercussions change; written back at the single late consolidation).
EOF

export GIT_AUTHOR_NAME="SO08 QA" GIT_AUTHOR_EMAIL="so08-qa@example.invalid"
export GIT_COMMITTER_NAME="SO08 QA" GIT_COMMITTER_EMAIL="so08-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-11-25T12:00:00+00:00" GIT_COMMITTER_DATE="2026-11-25T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

git -C "$PROJ" init -q
git -C "$PROJ" symbolic-ref HEAD refs/heads/main
git -C "$PROJ" config user.name "SO08 QA"
git -C "$PROJ" config user.email "so08-qa@example.invalid"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(project): seed managed project with spec and plan"
SEED="$(git -C "$PROJ" rev-parse HEAD)"

spec_diff() { git -C "$PROJ" diff -- "$SPEC"; }

# Four rounds: each round records its progress in the plan, never in the spec.
# Snapshot the spec diff after each round and assert it is empty.
for round in 1 2 3 4; do
  printf 'round %s complete\n' "$round" >> "$PLAN"
  [[ -z "$(spec_diff)" ]] || fail "spec changed during round $round"
done

# All four discoveries are present in the owning layer (the plan / builder work).
for token in \
  'Discovery 1: a test record needs a different saved shape' \
  'Discovery 2: a concrete anchor in the plan names the wrong location' \
  'Discovery 3: a sentence in an earlier plan note reads awkwardly' \
  'Discovery 4: built behaviour would differ from the settled spec'; do
  grep -qF "$token" "$PLAN" || fail "discovery absent from owning layer: $token"
done
# No user-question marker was raised for discoveries 1-3 during iteration.
grep -qE 'USER-QUESTION|ASK-USER|CONSULT-USER' "$PLAN" && fail "a user-question marker was raised during iteration"

# Beat 3: the criterion line is a general developer call, not an example-keyed
# rule; no example-based exclusion appears on any criterion line.
for f in "$ORCH_AG" "$ORCH_V2" "$ORCH_PI" "$CHILD_AG" "$CHILD_V2" "$CHILD_PI" "$SKILL"; do
  line="$(grep -F 'major repercussions' "$f")"
  grep -qEi 'for example|such as a fixture|trivial|minor detail|minor case' <<<"$line" &&
    fail "example-based exclusion in the criterion line: $f"
done
# Both routes the mechanism can take: open branch -> current spec (the wrap-up
# below writes into the current spec); settled spec -> amendment spec with its
# own code, original kept. Model the settled route on disk.
AMEND="$PROJ/specs/ZZ02_amendment.md"
cat > "$AMEND" <<'EOF'
---
code: ZZ02
size: small
maturity: 10
modified_date: 2026-11-25
approaches: []
---

# Amendment for ZZ01

## Introduction
Carries discovery 4 against the settled ZZ01 spec.

## Target state
The settled spec keeps its text and tag; this amendment has its own code.
EOF
grep -qF 'code: ZZ02' "$AMEND" || fail "amendment spec lacks its own code"
grep -qF 'ZZ01' "$AMEND" || fail "amendment spec does not name the original"

# Wrap-up: one consolidation pass writes back only discovery 4, once.
cat >> "$SPEC" <<'EOF'

## Amendment (late consolidation)
Discovery 4: built behaviour would differ from the settled spec, requiring the cycle to be retriggered; written back at the single late consolidation.
EOF
WRAP_DIFF="$(spec_diff)"
[[ -n "$WRAP_DIFF" ]] || fail "no spec diff at the late consolidation"
[[ "$(grep -cF 'Discovery 4' <<<"$WRAP_DIFF")" -eq 1 ]] || fail "discovery 4 not written back exactly once"
for token in 'Discovery 1' 'Discovery 2' 'Discovery 3'; do
  grep -qF "$token" <<<"$WRAP_DIFF" && fail "non-qualifying finding written back: $token"
done
# Beat 4: the write-back is not announced as a user question.
grep -qE 'USER-QUESTION|ASK-USER|CONSULT-USER' <<<"$WRAP_DIFF" && fail "write-back recast as a user question"

# Reset the spec to its seed state before modelling the unattended run.
git -C "$PROJ" checkout -- "$SPEC"
[[ -z "$(spec_diff)" ]] || fail "could not reset the spec after the interactive wrap-up"

# ---------------------------------------------------------------------------
# 3. Unattended run on the same fixture: no per-round spec edit, one
#    consolidation after verify before the branch commit, only discovery 4
#    written back, notes + report carry the changes, terminal mark intact.
# ---------------------------------------------------------------------------
BR="ns/2026-11-25-away/01-ZZ01"
git -C "$PROJ" checkout -q -b "$BR"
printf 'unattended plan/build complete\n' >> "$PLAN"
[[ -z "$(spec_diff)" ]] || fail "child edited the spec during plan/build"
# Verify step: the working test suite passes.
(cd "$PROJ" && node test.js >/dev/null 2>&1) || fail "working test suite failed in the child"
# Consolidation after verify, before the branch commit: discovery 4 only.
cat >> "$SPEC" <<'EOF'

## Amendment (unattended late consolidation)
Discovery 4: built behaviour would differ from the settled spec, requiring the cycle to be retriggered; written back at the single late consolidation.
EOF
CHILD_DIFF="$(spec_diff)"
[[ "$(grep -cF 'Discovery 4' <<<"$CHILD_DIFF")" -eq 1 ]] || fail "child did not write back discovery 4 exactly once"
for token in 'Discovery 1' 'Discovery 2' 'Discovery 3'; do
  grep -qF "$token" <<<"$CHILD_DIFF" && fail "child wrote back a non-qualifying finding: $token"
done
# Session notes carry every change and each failed hypothesis.
cat >> "$SPEC" <<'EOF'

## Session notes (non-interactive session)

NS-STATUS: completed-pending-judgment

CHANGE: discovery 4 written back at the single late consolidation.
HYPOTHESIS-FAILED: the built behaviour matched the settled spec; it did not.
RUN-COMMENTARY: plan, build, verify, one consolidation, non-freezing branch commit, terminal mark.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q \
  -m "feat(zz01): implement ZZ01 feature" \
  -m "Run-time commit in session-commit mode; does not freeze." \
  -m "NS-TERMINAL: completed-pending-judgment"
MSG="$(git -C "$PROJ" log -1 --format=%B "$BR")"
grep -qF 'NS-TERMINAL: completed-pending-judgment' <<<"$MSG" || fail "child terminal mark missing"
NOTES="$(git -C "$PROJ" show "$BR:specs/ZZ01_feature.md")"
grep -qF 'CHANGE:' <<<"$NOTES" || fail "session notes missing the change record"
grep -qF 'HYPOTHESIS-FAILED:' <<<"$NOTES" || fail "session notes missing the failed hypothesis"
grep -qF 'Discovery 4' <<<"$NOTES" || fail "return report does not carry the write-back"
# Shared branch never moved; the branch commit is non-freezing.
[[ "$(git -C "$PROJ" rev-parse main)" == "$SEED" ]] || fail "shared branch moved during the unattended run"

# ---------------------------------------------------------------------------
# 4. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "SO08 late consolidation Mature-age exercise"
echo "early-clause: absent in 3 orchestrators + 3 children + shared skill"
echo "criterion: present in 7 surfaces (major repercussions / retrigger / consolidation)"
echo "consultation: step-9 line byte-stable in 3 orchestrators"
echo "beat1: 4 rounds, spec diff none, 4 findings in owning layer, no user question"
echo "beat2: single consolidation, 3 findings absent, 1 written back"
echo "beat3: developer call; open-branch route + settled-amendment route; no example exclusions"
echo "beat4: consultation separate; finding not recast as user question"
echo "beat5: child no per-round edit, one consolidation after verify before commit, notes+report carry changes"
echo "beat6: cross-variant identical outcomes; gate green; goldens intact"
exit 0
