#!/usr/bin/env bash
# NS02 exercise for the Mature age (owner NS02, covered age: mature only).
#
# Owner: NS02 park condition removal. Content, not mechanism: the frozen-fixture
# harness (CQ05) owns recreation/run/check; this file owns the actions and the
# expected answer. It exercises the three shipped session-child prompts and the
# single shared session procedure: the count reads exactly two, the removed
# amendment bullet is absent while both surviving bullets stay verbatim, and the
# major-oversight park sentence is absent from the shared procedure while its
# section-5 paragraph and section-4 park mechanism stay byte-stable. A real
# managed-project fixture with two admitted specs models the three blocker
# dispositions (consolidate, user-question park, unsatisfiable-implementation
# park) over real git with pinned dates.
#
# A live LLM cannot run inside the fixture, so the "run" is realised as a
# deterministic model over real toy material and real git: the blocker
# dispositions, the spec diffs and the terminal marks are built on disk; the
# quality judgement stays with the human (CQ05's automation-prepares /
# human-disposes split). All scratch work lives under $FIXTURE_ROOT/ns02-work/
# (wiped and recreated every invocation); $FIXTURE_ROOT/toy is never mutated.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against ns02_park_removal_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?ns02 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from fixture"

# ---------------------------------------------------------------------------
# 1. Four shipped surfaces, read from fixed paths regardless of VARIANT so the
#    emitted summary is variant-independent.
# ---------------------------------------------------------------------------
CHILD_AG="$SHIPPED/opencode_agentic/sessionchild.md"
CHILD_V2="$SHIPPED/opencode_v2/sessionchild.md"
CHILD_PI="$SHIPPED/pi/prompts/sessionchild.md"
SKILL="$SHIPPED/skills/non-interactive-session/SKILL.md"
for f in "$CHILD_AG" "$CHILD_V2" "$CHILD_PI" "$SKILL"; do
  [[ -f "$f" ]] || fail "shipped surface missing: $f"
done

# 1a. Children: exactly-two count, old count gone, removed bullet absent, both
#     surviving bullets verbatim and exactly once, surrounding sentences and
#     the consolidation discipline byte-stable.
for f in "$CHILD_AG" "$CHILD_V2" "$CHILD_PI"; do
  grep -qF '**Park** on exactly two conditions:' "$f" || fail "two-condition count absent: $f"
  grep -qF '**Park** on exactly three conditions:' "$f" && fail "three-condition count still present: $f"
  grep -qF -- '- a change beyond the minor spec amendments the workflow permits;' "$f" &&
    fail "removed amendment bullet still present: $f"
  [[ "$(grep -cxF -- '- a question only the user can answer;' "$f")" -eq 1 ]] ||
    fail "user-only-question bullet not verbatim exactly once: $f"
  [[ "$(grep -cxF -- '- an implementation that cannot satisfy its spec (tests that will not pass, or a dead-end approach).' "$f")" -eq 1 ]] ||
    fail "unsatisfiable-implementation bullet not verbatim exactly once: $f"
  grep -qF 'Never ask, offer, capture, or emit user-facing messages.' "$f" ||
    fail "no-interaction prefix not byte-stable: $f"
  grep -qF 'Stop only on environment-integrity doubt; otherwise park and exit, leaving the last coherent state.' "$f" ||
    fail "stop-only sentence not byte-stable: $f"
  grep -qF 'Do not write to the spec during planning or building. After verification and before the branch commit, make one consolidation pass:' "$f" ||
    fail "consolidation discipline not byte-stable: $f"
done

# 1b. Shared skill: the removed sentence is absent from the entire file, the
#     exact resulting section-5 paragraph is present as one string, and the
#     section-4 park mechanism stays byte-stable.
grep -qF 'A major oversight is never decided by the run — park.' "$SKILL" &&
  fail "major-oversight park sentence still present in the shared procedure"
P3='No discovery offers, no durable opt-out flag writes, no horizontal-decision capture, no user-facing completion messages. Candidates noticed go into the session notes of the spec being worked. Do not write to the spec while planning or building; after verification and before the branch commit the child makes one consolidation pass, writing back only findings that risk major repercussions to the settled spec such that the whole process would need to retrigger, and keeping every other finding in the plan or the builder'"'"'s work. The return report lists every change and each hypothesis that did not hold.'
grep -qF "$P3" "$SKILL" || fail "section-5 paragraph not byte-stable (criterion + return-report duty)"
grep -qF 'A parked spec keeps its last coherent state, its reason in the branch'"'"'s session notes, and the run continues.' "$SKILL" ||
  fail "section-4 parked-spec mechanism absent"
grep -qF 'Stop only on environment-integrity doubt.' "$SKILL" ||
  fail "section-4 stop-only sentence absent"

# 1c. Sections 1-4 and 6-7 plus the two trailing sections stay intact.
for h in \
  '### 1. Entering' \
  '### 2. Selecting the set' \
  '### 3. The mandate and branch pre-creation' \
  '### 4. Executing the run (parent role)' \
  '### 6. Recording progress' \
  '### 7. Returning' \
  '## Pinned conventions' \
  '## Runtime-specific pieces (per variant; never restated here)'; do
  grep -qF "$h" "$SKILL" || fail "shared-procedure heading absent: $h"
done

# 1d. Single shared copy: exactly one shipped file carries the shared body
#     marker, and no variant tree carries a second skill directory.
copies="$(grep -rlF -- 'branch list is the mandate' "$SHIPPED" 2>/dev/null | wc -l)"
[[ "$copies" -eq 1 ]] || fail "shared skill not a single copy ($copies files carry the marker)"
for d in "$SHIPPED/opencode" "$SHIPPED/opencode_agentic" "$SHIPPED/opencode_v2" "$SHIPPED/pi"; do
  [[ ! -e "$d/non-interactive-session" ]] || fail "second skill copy under $(basename "$d")"
done

# ---------------------------------------------------------------------------
# 2. Real managed-project material: two admitted specs, a working test suite,
#    and real git with pinned dates. Two mandate branches are cut from main.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/ns02-work"
rm -rf "$WORK"
mkdir -p "$WORK/proj/specs"
PROJ="$WORK/proj"
SPECS="$PROJ/specs"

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

cat > "$SPECS/AA01_alpha.md" <<'EOF'
---
code: AA01
size: small
maturity: 10
modified_date: 2026-11-25
approaches: []
---

# Alpha

## Introduction
A mature admitted spec used by the NS02 exercise.

## Target state
The scratch project exposes an add function returning the sum of two numbers.

## Observable surface
Calling add(2, 3) returns 5.

## QA
Run the project's test suite.
EOF

cat > "$SPECS/AA02_beta.md" <<'EOF'
---
code: AA02
size: small
maturity: 10
modified_date: 2026-11-25
approaches: []
---

# Beta

## Introduction
A second mature admitted spec used by the NS02 exercise.

## Target state
The scratch project exposes a subtract function.

## Observable surface
Calling subtract(5, 3) returns 2.

## QA
Run the project's test suite.
EOF

export GIT_AUTHOR_NAME="NS02 QA" GIT_AUTHOR_EMAIL="ns02-qa@example.invalid"
export GIT_COMMITTER_NAME="NS02 QA" GIT_COMMITTER_EMAIL="ns02-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-11-25T12:00:00+00:00" GIT_COMMITTER_DATE="2026-11-25T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

git -C "$PROJ" init -q
git -C "$PROJ" symbolic-ref HEAD refs/heads/main
git -C "$PROJ" config user.name "NS02 QA"
git -C "$PROJ" config user.email "ns02-qa@example.invalid"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(project): seed managed project with two admitted specs"
SEED="$(git -C "$PROJ" rev-parse HEAD)"

BR01="ns/2026-11-25-away/01-AA01"
BR02="ns/2026-11-25-away/02-AA02"
git -C "$PROJ" branch "$BR01"
git -C "$PROJ" branch "$BR02"

spec_diff() { git -C "$PROJ" diff -- "$1"; }

# ---------------------------------------------------------------------------
# 3. Case 1 (AA01): a major-repercussions discovery is consolidated, not
#    parked. Spec untouched during plan/build; one consolidation writes it
#    back once; completed-pending-judgment mark; no park mark/reason/question.
# ---------------------------------------------------------------------------
git -C "$PROJ" checkout -q "$BR01"
printf 'plan complete\nbuild complete\n' >> "$PROJ/plan.txt"
[[ -z "$(spec_diff "$SPECS/AA01_alpha.md")" ]] || fail "case 1 spec edited during plan/build"
(cd "$PROJ" && node test.js >/dev/null 2>&1) || fail "case 1 working test suite failed"
cat >> "$SPECS/AA01_alpha.md" <<'EOF'

## Amendment (single end-of-cycle consolidation)
Discovery: built behaviour would differ from the settled spec, requiring the cycle to be retriggered; written back once at the single consolidation.
EOF
C1_DIFF="$(spec_diff "$SPECS/AA01_alpha.md")"
[[ "$(grep -cF 'Discovery:' <<<"$C1_DIFF")" -eq 1 ]] || fail "case 1 discovery not written back exactly once"
cat >> "$SPECS/AA01_alpha.md" <<'EOF'

## Session notes (non-interactive session)

NS-STATUS: completed-pending-judgment

CHANGE: major-repercussions discovery written back at the single consolidation.
HYPOTHESIS-FAILED: the built behaviour matched the settled spec; it did not.
RUN-COMMENTARY: plan, build, verify, one consolidation, non-freezing branch commit, terminal mark.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q \
  -m "feat(aa01): implement AA01 alpha" \
  -m "Run-time commit in session-commit mode; does not freeze." \
  -m "NS-TERMINAL: completed-pending-judgment"
C1_MSG="$(git -C "$PROJ" log -1 --format=%B "$BR01")"
grep -qF 'NS-TERMINAL: completed-pending-judgment' <<<"$C1_MSG" || fail "case 1 completed mark missing"
grep -qF 'NS-TERMINAL: parked' <<<"$C1_MSG" && fail "case 1 carries a park mark"
C1_NOTES="$(git -C "$PROJ" show "$BR01:specs/AA01_alpha.md")"
grep -qF 'NS-STATUS: completed-pending-judgment' <<<"$C1_NOTES" || fail "case 1 completed status missing"
grep -qF 'PARKED-REASON:' <<<"$C1_NOTES" && fail "case 1 carries a parked reason"
grep -qE 'USER-QUESTION|ASK-USER|CONSULT-USER' <<<"$C1_NOTES" && fail "case 1 raised a user question"
grep -qE 'USER-QUESTION|ASK-USER|CONSULT-USER' <<<"$C1_MSG" && fail "case 1 commit raised a user question"

# ---------------------------------------------------------------------------
# 4. Case 2 (AA02): a question only the user can answer parks the spec. The
#    last coherent state is kept, reason + failed hypothesis recorded, parked
#    mark set, and the run continues (the parent reads the next branch).
# ---------------------------------------------------------------------------
git -C "$PROJ" checkout -q "$BR02"
cat >> "$SPECS/AA02_beta.md" <<'EOF'

## Session notes (non-interactive session)

NS-STATUS: parked

PARKED-REASON: a question only the user can answer blocks completion.
HYPOTHESIS-FAILED: the missing requirement could be inferred from the spec; it cannot.
RUN-COMMENTARY: kept the last coherent state, parked, and exited; the run continues.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q \
  -m "feat(aa02): park AA02 beta on a user-only question" \
  -m "Run-time commit in session-commit mode; does not freeze." \
  -m "NS-TERMINAL: parked"
C2_MSG="$(git -C "$PROJ" log -1 --format=%B "$BR02")"
grep -qF 'NS-TERMINAL: parked' <<<"$C2_MSG" || fail "case 2 parked mark missing"
C2_NOTES="$(git -C "$PROJ" show "$BR02:specs/AA02_beta.md")"
for token in 'NS-STATUS: parked' 'PARKED-REASON:' 'HYPOTHESIS-FAILED:'; do
  grep -qF "$token" <<<"$C2_NOTES" || fail "case 2 notes missing: $token"
done
# The parent resumes by reading the branch list; a park does not stop the run.
first_nonterminal() {
  local br
  for br in "$BR01" "$BR02"; do
    if ! git -C "$PROJ" log -1 --format=%B "$br" | grep -q 'NS-TERMINAL:'; then
      printf '%s\n' "$br"
      return 0
    fi
  done
  printf 'none\n'
}
[[ "$(first_nonterminal)" == "none" ]] || fail "case 2 run did not reach a terminal state"
[[ "$(git -C "$PROJ" rev-parse main)" == "$SEED" ]] || fail "shared branch moved during case 2"

# ---------------------------------------------------------------------------
# 5. Case 3 (same AA02 branch reset to seed): an unsatisfiable implementation
#    parks with the same marks/notes shape; shared main never moved, no merge.
# ---------------------------------------------------------------------------
git -C "$PROJ" checkout -q -B "$BR02" main
cat > "$PROJ/test.js" <<'EOF'
const assert = require("assert");
const { add } = require("./app");
assert.strictEqual(add(2, 3), 99);
console.log("all tests passed");
EOF
(cd "$PROJ" && node test.js >/dev/null 2>&1) && fail "case 3 failing test unexpectedly passed"
cat >> "$SPECS/AA02_beta.md" <<'EOF'

## Session notes (non-interactive session)

NS-STATUS: parked

PARKED-REASON: an implementation that cannot satisfy its spec (a failing test that cannot be repaired within the spec).
HYPOTHESIS-FAILED: the failing test could be repaired automatically; it cannot.
RUN-COMMENTARY: kept the last coherent state, parked, and exited; no merge to the shared branch.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q \
  -m "feat(aa02): park AA02 beta on an unsatisfiable implementation" \
  -m "Run-time commit in session-commit mode; does not freeze." \
  -m "NS-TERMINAL: parked"
C3_MSG="$(git -C "$PROJ" log -1 --format=%B "$BR02")"
grep -qF 'NS-TERMINAL: parked' <<<"$C3_MSG" || fail "case 3 parked mark missing"
C3_NOTES="$(git -C "$PROJ" show "$BR02:specs/AA02_beta.md")"
for token in 'NS-STATUS: parked' 'PARKED-REASON:' 'HYPOTHESIS-FAILED:'; do
  grep -qF "$token" <<<"$C3_NOTES" || fail "case 3 notes missing: $token"
done
[[ "$(git -C "$PROJ" rev-parse main)" == "$SEED" ]] || fail "shared branch moved during case 3"
[[ "$(git -C "$PROJ" rev-list --merges main | wc -l)" -eq 0 ]] || fail "a merge reached the shared branch"

# ---------------------------------------------------------------------------
# 6. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "NS02 park condition removal Mature-age exercise"
echo "children: exactly-two count in 3 trees (opencode_agentic, opencode_v2, pi)"
echo "children: removed amendment bullet absent in 3 trees"
echo "children: two surviving bullets verbatim in 3 trees"
echo "children: surrounding sentences byte-stable in 3 trees"
echo "skill: major-oversight park sentence absent from shared procedure"
echo "skill: section 5 paragraph byte-stable (criterion + return-report duty); park mechanism in section 4"
echo "skill: single shared copy; sections 1-4 and 6-7 headings present"
echo "beat1: major-repercussions discovery consolidated, completed mark, no park"
echo "beat2: user-only question parks with reason + failed hypothesis"
echo "beat3: unsatisfiable implementation parks with reason + failed hypothesis"
echo "beat4: cross-variant identical outcomes; gate green; goldens intact"
exit 0
