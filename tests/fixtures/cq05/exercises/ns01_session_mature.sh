#!/usr/bin/env bash
# NS01 exercise for the Mature age (owner NS01, covered age: mature only).
#
# Owner: NS01 non-interactive sessions. Content, not mechanism: the frozen-fixture
# harness (CQ05) owns recreation/run/check; this file owns the actions and the
# expected answer. It exercises the shipped shared skill (single copy, scoped
# variant parity), the two in-scope child personas, the two in-scope versionner
# session-commit modes, the runtime permission deltas, the scoped-out non-agentic
# tree carrying no NS01 delta, a deterministic four-axis selection over five toy
# specs (two admitted, three excluded with stated reasons), the mandate branch
# pre-creation, the git-only run mechanics (terminal marks, session notes, park,
# resume, no manifest), and run-mode suppression.
#
# A live LLM cannot run inside the fixture, so the "run" is realised as a
# deterministic model over real toy material and real git: the selection model,
# the run material, and the terminal marks are built on disk; the quality
# judgement stays with the human (CQ05's automation-prepares / human-disposes
# split). All scratch work lives under $FIXTURE_ROOT/ns01-work/ (wiped and
# recreated every invocation); $FIXTURE_ROOT/toy is never mutated.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against ns01_session_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?ns01 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from fixture"

# ---------------------------------------------------------------------------
# 1. Shared skill and scoped variant-parity surface (read from all shipped
#    trees regardless of VARIANT, so the emitted summary is variant-independent).
# ---------------------------------------------------------------------------
SKILL="$SHIPPED/skills/non-interactive-session/SKILL.md"
[[ -f "$SKILL" ]] || fail "shared skill missing at shipped/skills/non-interactive-session/SKILL.md"
for marker in "four axes" "branch list is the mandate" "NS-TERMINAL" "NS-STATUS" "--no-ff" "never proposes a session"; do
  grep -qF -- "$marker" "$SKILL" || fail "shared skill marker absent: $marker"
done

# Single shared copy: exactly one shipped file carries the shared body marker.
copies="$(grep -rlF -- "branch list is the mandate" "$SHIPPED" 2>/dev/null | wc -l)"
[[ "$copies" -eq 1 ]] || fail "shared skill not a single copy ($copies files carry the marker)"
for d in "$SHIPPED/opencode" "$SHIPPED/opencode_agentic" "$SHIPPED/pi"; do
  [[ ! -e "$d/non-interactive-session" ]] || fail "second skill copy under $(basename "$d")"
done

# No per-variant piece is restated inside the shared skill.
grep -qF 'implemented_git_tag' "$SKILL" && fail "skill restates the versionner step text"
grep -qF 'PI_PERSONA' "$SKILL" && fail "skill restates the launch command"
grep -qF 'opencode run' "$SKILL" && fail "skill restates the launch command"
grep -qF 'git checkout' "$SKILL" && fail "skill restates the child permission mechanics"

# Child personas x2 (the two in-scope orchestrator-bearing trees).
CHILD_AG="$SHIPPED/opencode_agentic/sessionchild.md"
CHILD_PI="$SHIPPED/pi/prompts/sessionchild.md"
[[ -f "$CHILD_AG" ]] || fail "opencode_agentic session-child persona missing"
[[ -f "$CHILD_PI" ]] || fail "pi session-child persona missing"
# Scoped-out negative: the non-agentic tree gains no child persona.
[[ ! -e "$SHIPPED/opencode/sessionchild.md" ]] || fail "scoped-out opencode/ carries a session-child persona"
# The opencode child allowlist omits the parent-owned branch/merge commands.
grep -Eq '"(git (checkout|switch|merge|rebase|push))' "$CHILD_AG" &&
  fail "opencode_agentic child allowlist grants a parent-owned git command"

# Versionner session-commit mode x2 (in-scope trees).
for v in "$SHIPPED/opencode_agentic/versionner.md" "$SHIPPED/pi/prompts/versionner.md"; do
  [[ -f "$v" ]] || fail "in-scope versionner missing: $v"
  grep -qF 'session commit' "$v" || fail "session-commit mode absent from $v"
  grep -qF 'does not freeze' "$v" || fail "non-freezing statement absent from $v"
  grep -qF 'no implementation tag' "$v" || fail "no-implementation-tag statement absent from $v"
done
# Scoped-out negative: the non-agentic versionner gains no session-commit delta.
grep -qF 'session commit' "$SHIPPED/opencode/versionner.md" &&
  fail "scoped-out opencode/versionner.md carries the session-commit delta"

# Runtime permission deltas.
grep -qF '"opencode *"' "$SHIPPED/opencode_agentic/orchestrator.md" ||
  fail "opencode_agentic orchestrator lacks the opencode * permission"
grep -qF '"pi *"' "$SHIPPED/pi/extensions/persona-permissions.ts" ||
  fail "pi orchestrator lacks the pi * permission"
grep -qF 'sessionchild' "$SHIPPED/pi/extensions/persona-permissions.ts" ||
  fail "pi extension lacks the sessionchild persona"
# Scoped-out negative: the non-agentic spec permission is untouched.
grep -qF '"opencode *"' "$SHIPPED/opencode/spec.md" &&
  fail "scoped-out opencode/spec.md gained an NS01 permission delta"

# ---------------------------------------------------------------------------
# 2. Real managed-project material: five candidate specs of varying maturity.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/ns01-work"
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
cat > "$PROJ/README.md" <<'EOF'
# Managed scratch project

A tiny project with a working test suite, used by the NS01 exercise.
EOF

cat > "$SPECS/AA01_alpha.md" <<'EOF'
---
code: AA01
size: small
maturity: 9
modified_date: 2026-09-14
approaches: []
---

# Alpha

## Introduction
A small, independent, mature candidate.

## Target state
The scratch project gains a predictable behaviour.

## Observable surface
The user sees the behaviour change.

## QA
A real exercise on the scratch project: run its test suite.

## Related specs

### Depends upon (if applicable)
None.
EOF

cat > "$SPECS/AA02_beta.md" <<'EOF'
---
code: AA02
size: small
maturity: 10
modified_date: 2026-09-14
approaches: []
---

# Beta

## Introduction
A second small, independent, fully mature candidate.

## Target state
The scratch project gains another predictable behaviour.

## Observable surface
The user sees the second behaviour change.

## QA
A real exercise on the scratch project: run its test suite.

## Related specs

### Depends upon (if applicable)
None.
EOF

cat > "$SPECS/AA03_gamma.md" <<'EOF'
---
code: AA03
size: medium
maturity: 4
modified_date: 2026-09-14
approaches: []
---

# Gamma

## Introduction
A lightly specified candidate, below the mandate threshold.

## Open questions

UNKNOWN: feasibility is not established.
EOF

cat > "$SPECS/AA04_delta.md" <<'EOF'
---
code: AA04
size: medium
maturity: 9
modified_date: 2026-09-14
approaches: []
---

# Delta

## Introduction
A mature candidate that nevertheless waits on an unapproved one.

## Target state
The scratch project gains a behaviour that needs Gamma first.

## Observable surface
The user sees the behaviour change.

## QA
A real exercise on the scratch project: run its test suite.

## Related specs

### Depends upon (if applicable)
- AA03 — must land before this can start.
EOF

cat > "$SPECS/AA05_epsilon.md" <<'EOF'
---
code: AA05
size: small
modified_date: 2026-09-14
approaches: []
---

# Epsilon

## Introduction
A candidate drafted without its maturity field.

## Target state
The scratch project gains a predictable behaviour.

## Observable surface
The user sees the behaviour change.

## QA
A real exercise on the scratch project: run its test suite.

## Related specs

### Depends upon (if applicable)
None.
EOF

# ---------------------------------------------------------------------------
# Deterministic four-axis selection over the mandate threshold (8).
# ---------------------------------------------------------------------------
fm_value() {
  local f="$1" key="$2"
  grep -m1 "^${key}:" "$f" | sed -E "s/^${key}:[[:space:]]*//"
}

dep_codes() {
  awk '/^### Depends upon/{f=1;next} /^### /{f=0} f' "$1" | grep -oE 'AA[0-9]{2}' | sort -u
}

CODES="AA01 AA02 AA03 AA04 AA05"
declare -A SP=(
  [AA01]="$SPECS/AA01_alpha.md"
  [AA02]="$SPECS/AA02_beta.md"
  [AA03]="$SPECS/AA03_gamma.md"
  [AA04]="$SPECS/AA04_delta.md"
  [AA05]="$SPECS/AA05_epsilon.md"
)
THRESHOLD=8
declare -A EXC=()

# Pass 1: maturity axis (missing field is a drafting failure; below threshold excluded).
for c in $CODES; do
  f="${SP[$c]}"
  if ! grep -q '^maturity:' "$f"; then EXC[$c]="missing-maturity"; continue; fi
  m="$(fm_value "$f" maturity)"
  if [[ "$m" -lt "$THRESHOLD" ]]; then EXC[$c]="below-threshold"; fi
done
# Pass 2: declared-dependence axis over the admissible remainder.
for c in $CODES; do
  [[ -n "${EXC[$c]:-}" ]] && continue
  for d in $(dep_codes "${SP[$c]}"); do
    if [[ -n "${EXC[$d]:-}" ]]; then EXC[$c]="depends-on-unapproved"; break; fi
  done
done

ADMITTED=""
for c in $CODES; do
  [[ -n "${EXC[$c]:-}" ]] || ADMITTED="$ADMITTED $c"
done
ADMITTED="${ADMITTED# }"
[[ "$ADMITTED" == "AA01 AA02" ]] || fail "selection admitted '$ADMITTED', expected 'AA01 AA02'"

# ---------------------------------------------------------------------------
# 3. Real git mechanics: shared branch, mandate branch pre-creation, run, park.
# ---------------------------------------------------------------------------
export GIT_AUTHOR_NAME="NS QA" GIT_AUTHOR_EMAIL="ns-qa@example.invalid"
export GIT_COMMITTER_NAME="NS QA" GIT_COMMITTER_EMAIL="ns-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-09-14T12:00:00+00:00" GIT_COMMITTER_DATE="2026-09-14T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

git -C "$PROJ" init -q
git -C "$PROJ" symbolic-ref HEAD refs/heads/main
git -C "$PROJ" config user.name "NS QA"
git -C "$PROJ" config user.email "ns-qa@example.invalid"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(project): seed managed project with five candidate specs"
MAIN_HEAD="$(git -C "$PROJ" rev-parse main)"

# Mandate: one line of work per admitted spec, cut from the shared branch.
BR01="ns/2026-09-14-away/01-AA01"
BR02="ns/2026-09-14-away/02-AA02"
git -C "$PROJ" branch "$BR01"
git -C "$PROJ" branch "$BR02"

# Child 1 (AA01): complete, with a minor amendment and full session notes.
git -C "$PROJ" checkout -q "$BR01"
cat >> "$SPECS/AA01_alpha.md" <<'EOF'

Minor amendment applied during the session: the QA names the affected test.
EOF
cat >> "$SPECS/AA01_alpha.md" <<'EOF'

## Session notes (non-interactive session)

NS-STATUS: completed-pending-judgment

MINOR-AMENDMENT: clarified the observable surface to name the affected test.
HYPOTHESIS-FAILED: the existing suite already covered the new case; it did not.
RUN-COMMENTARY: plan, build, verify, non-freezing commit, terminal mark.
CANDIDATE: one follow-up spec candidate noted for the return report.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q \
  -m "feat(aa01): implement AA01 alpha" \
  -m "Run-time commit in session-commit mode; does not freeze." \
  -m "NS-TERMINAL: completed-pending-judgment"

# Resumption model reads the branch list and finds the first non-terminal branch.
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
RESUME_BEFORE="$(first_nonterminal)"
[[ "$RESUME_BEFORE" == "$BR02" ]] || fail "resume found '$RESUME_BEFORE', expected '$BR02'"

# Child 2 (AA02): cannot complete (user-only question) -> park, last coherent state.
git -C "$PROJ" checkout -q "$BR02"
cat >> "$SPECS/AA02_beta.md" <<'EOF'

## Session notes (non-interactive session)

NS-STATUS: parked

PARKED-REASON: a question only the user can answer blocks completion.
HYPOTHESIS-FAILED: the deliberately failing test could be repaired automatically; it cannot.
RUN-COMMENTARY: kept the last coherent state, parked, and exited.
CANDIDATE: none.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q \
  -m "feat(aa02): park AA02 beta" \
  -m "Run-time commit in session-commit mode; does not freeze." \
  -m "NS-TERMINAL: parked"

RESUME_AFTER="$(first_nonterminal)"
[[ "$RESUME_AFTER" == "none" ]] || fail "resume after terminal found '$RESUME_AFTER', expected none"

# --- Outside look: the shared branch never moved; marks and notes are on-branch.
MAIN_AFTER="$(git -C "$PROJ" rev-parse main)"
[[ "$MAIN_AFTER" == "$MAIN_HEAD" ]] || fail "shared branch main moved during the run"

T01="$(git -C "$PROJ" log -1 --format=%B "$BR01" | grep -m1 'NS-TERMINAL:' | sed 's/^NS-TERMINAL: //')"
T02="$(git -C "$PROJ" log -1 --format=%B "$BR02" | grep -m1 'NS-TERMINAL:' | sed 's/^NS-TERMINAL: //')"
[[ "$T01" == "completed-pending-judgment" ]] || fail "branch 01 terminal mark wrong: $T01"
[[ "$T02" == "parked" ]] || fail "branch 02 terminal mark wrong: $T02"

NOTES01="$(git -C "$PROJ" show "$BR01:specs/AA01_alpha.md")"
NOTES02="$(git -C "$PROJ" show "$BR02:specs/AA02_beta.md")"
grep -qF 'NS-STATUS: completed-pending-judgment' <<<"$NOTES01" || fail "branch 01 terminal status missing"
grep -qF 'MINOR-AMENDMENT:' <<<"$NOTES01" || fail "branch 01 minor amendment missing"
grep -qF 'HYPOTHESIS-FAILED:' <<<"$NOTES01" || fail "branch 01 failed hypothesis missing"
grep -qF 'RUN-COMMENTARY:' <<<"$NOTES01" || fail "branch 01 run commentary missing"
grep -qF 'CANDIDATE:' <<<"$NOTES01" || fail "branch 01 candidate observation missing"
grep -qF 'Minor amendment applied during the session' <<<"$NOTES01" || fail "minor amendment not amended into the spec body"
grep -qF 'NS-STATUS: parked' <<<"$NOTES02" || fail "branch 02 parked status missing"
grep -qF 'PARKED-REASON:' <<<"$NOTES02" || fail "branch 02 parked reason missing"
grep -qF 'HYPOTHESIS-FAILED:' <<<"$NOTES02" || fail "branch 02 failed hypothesis missing"

# --- Recording progress: the branch list is the state; no manifest anywhere.
MANIFEST="$(find "$PROJ" -name '*manifest*' -not -path '*/.git/*' 2>/dev/null | head -1)"
[[ -z "$MANIFEST" ]] || fail "a session manifest exists on disk: $MANIFEST"

# --- Suppression: no offer, no question, no preference-flag write, no message.
[[ ! -f "$PROJ/AGENTS.local.md" ]] || fail "a preference-flag file was written"
grep -rq --exclude-dir=.git -F 'never-ask-' "$PROJ" 2>/dev/null && fail "a durable opt-out flag line exists"
grep -rq --exclude-dir=.git -E 'DISCOVERY-OFFER|USER-FACING-MESSAGE|COMPLETION-MESSAGE' "$PROJ" 2>/dev/null &&
  fail "run material carries an offer, question, or completion marker"

# ---------------------------------------------------------------------------
# 4. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "NS01 non-interactive session Mature-age exercise"
echo "skill: non-interactive-session present once with shared markers"
echo "skill-markers: four axes, branch list is the mandate, NS-TERMINAL, NS-STATUS, --no-ff, never proposes a session"
echo "skill-no-duplication: no child-permission block and no versionner step text"
echo "parity: child personas x2 (opencode_agentic, pi); scoped-out opencode/ clean"
echo "parity: versionner session-commit mode x2; config permissions opencode*/pi*+sessionchild"
echo "selection: 5 candidates -> admitted AA01,AA02"
echo "selection: excluded AA03 below-threshold(4<8); AA04 depends-on-unapproved(AA03); AA05 missing-maturity"
echo "mandate: branches $BR01, $BR02 cut from main"
echo "run: shared main untouched -> true"
echo "run: branch 01 terminal completed-pending-judgment; branch 02 terminal parked"
echo "run: parked reason + failed hypothesis + run commentary + candidate in branch notes"
echo "run: minor oversight amended in place"
echo "resume: first non-terminal branch before park -> 02-AA02"
echo "resume: after all branches terminal -> none"
echo "run: no session manifest on disk"
echo "suppression: no offer, no question, no preference flag, no completion message"
exit 0
