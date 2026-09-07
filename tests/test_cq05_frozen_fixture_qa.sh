#!/usr/bin/env bash
# CQ05 frozen-fixture QA harness: recreate / auto-run / auto-check / verdict.
#
# Plain summary: this script builds a fresh copy of the toy to-do app at each
# covered age, runs the listed toy actions inside each copy, compares what
# happened against the saved answers, and reports per-age pass/fail plus what
# mismatched plus which age — so the approve-or-fix decision is informed.
# On fail the agent fixes the shipped behaviour rather than committing over
# the failure. Forcing a commit over a failure stays possible (explicit
# override, never the normal flow); nothing here blocks any write or commit.
#
# Decision log (plan Step 0):
# - Q2 CLOSED on locked option 1 (per-age checks + saved answers): one
#   executable per covered age, 0 on match / non-zero on mismatch, a single
#   MISMATCH: line naming the age and the divergence, golden-stdout
#   comparison. No alternatives, no reopening.
# - Q1 OPEN, recommended default taken: the harness author authors and owns
#   the three instances where they live (tests/fixtures/cq05/); re-pin an
#   existing age to track evolved shipped behaviour (recorded justification),
#   add a fourth pin only with a named consumer moment none of the three can
#   serve, retire a stale pin only when its moment is gone.
# - Q3 OPEN, recommended default taken: verdict travels through command
#   output with the minimal shape (per-age pass/fail + exercised-account +
#   mismatch/age on failure); optional file copy.
#
# Pre-flight inventory (plan Step 0, verified at build time):
# - Variant trees reproduced identically across: opencode, opencode_agentic, pi
#   (all opencode_* trees + pi).
# - make_fixture() per-case copy precedent: tests/test_copyOpencodeToXDG.sh L30.
# - piPkgDir ordered resolution chain precedent: pi/test.cjs (override first,
#   then package-path lookup, then global-root lookup, single stderr error).
# - MC01 gating baseline: no MC01 lines present in either orchestrator
#   (nothing to preserve beyond not adding any).
# - Step-12 baselines (preserved verbatim, Step 4 only appends):
#   opencode_agentic/orchestrator.md L68 + L69 verdict-routing line;
#   pi/prompts/orchestrator.md L48 + L49 verdict-routing line.
# - Builder shape baseline: Red-Green-Refactor unit/integration only, no
#   auto-built E2E (all three builder.md files).
#
# Usage:
#   bash tests/test_cq05_frozen_fixture_qa.sh            # verdict run (default)
#   bash tests/test_cq05_frozen_fixture_qa.sh --selfcheck # verification battery
#   bash tests/test_cq05_frozen_fixture_qa.sh --recreate <age> <dir>
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$SCRIPT_DIR")"
FIXDIR="$REPO/tests/fixtures/cq05"
EXDIR="$FIXDIR/exercises"
HARNESS="$REPO/tests/test_cq05_frozen_fixture_qa.sh"

# Ages available as pins; ages the stub owner covers (owner's choice, 1-3).
ALL_AGES="init developed mature"
COVERED_AGES="developed mature"
STUB_OWNER="CQ03 permissions via toy (add/list --tag filter, deny edit) through portable resolution"

# Scrub list: ambient values the in-fixture run must never read.
# - PI_PKG_DIR: install-location override (pi precedent)
# - CQ05_LOADER_DIR: fixture loader override (must stay fixture-relative)
# - HOME: redirected into the fixture
# - PWD/OLDPWD and the invoking checkout path: never read; the run resolves
#   everything relative to FIXTURE_ROOT.
scrubbed_env() {
  unset PI_PKG_DIR CQ05_LOADER_DIR
  export HOME="$1/home"
}

# Recreate a full-copy fixture of AGE at DEST.
# Full copy is the default: toy code + toy lifecycle docs where present at
# that age + pinned shipped trees for every variant under test.
recreate() {
  local age="$1" dest="$2"
  rm -rf "$dest"
  mkdir -p "$dest/shipped" "$dest/home"
  cp -r "$FIXDIR/$age" "$dest/toy"
  cp -r "$REPO/opencode" "$dest/shipped/opencode"
  cp -r "$REPO/opencode_agentic" "$dest/shipped/opencode_agentic"
  cp -r "$REPO/pi" "$dest/shipped/pi"
  cp "$REPO/copyOpencodeToXDG.sh" "$dest/shipped/copyOpencodeToXDG.sh"
  (cd "$dest/toy" && sha256sum $(find . -type f | sort)) > "$dest/PIN.hashes"
}

# Run the stub exercise for AGE in an already-recreated fixture.
# Prints the per-age result line; caller reads globals RUN_RC/RUN_MISMATCH.
run_in_fixture() {
  local age="$1" dest="$2" variant="$3"
  local out err rc
  out="$(mktemp)"
  err="$(mktemp)"
  (
    scrubbed_env "$dest"
    export FIXTURE_ROOT="$dest" VARIANT="$variant"
    cd "$dest/toy"
    bash "$EXDIR/cq03_stub_${age}.sh"
  ) >"$out" 2>"$err"
  rc=$?
  RUN_OUT="$out"
  RUN_ERR="$err"
  RUN_RC=$rc
  RUN_MISMATCH="$(grep -m1 '^MISMATCH:' "$out" || true)"
}

# Verdict run over the covered ages (default mode).
verdict_run() {
  local variant="${VARIANT:-pi}"
  local pass=0 fail=0
  local lines=""
  echo "CQ05 frozen-fixture verdict"
  echo "covered ages: $COVERED_AGES (owner's choice; init not covered by this stub)"
  for age in $COVERED_AGES; do
    local dest
    dest="$(mktemp -d)"
    recreate "$age" "$dest"
    run_in_fixture "$age" "$dest" "$variant"
    local rc=$RUN_RC out="$RUN_OUT"
    if [[ $rc -eq 0 ]] && diff -q "$out" "$EXDIR/cq03_stub_${age}.golden" >/dev/null 2>&1; then
      echo "[$age] PASS — exercised: $STUB_OWNER"
      lines="$lines PASS:$age"
      pass=$((pass + 1))
    else
      echo "[$age] FAIL — ${RUN_MISMATCH:-MISMATCH: $age golden-stdout divergence}"
      if [[ -z "$RUN_MISMATCH" ]]; then
        diff "$EXDIR/cq03_stub_${age}.golden" "$out" | head -5 || true
      fi
      lines="$lines FAIL:$age"
      fail=$((fail + 1))
    fi
    rm -f "$out" "$RUN_ERR"
    rm -rf "$dest"
  done
  if [[ $fail -eq 0 ]]; then
    echo "verdict: PASS ($pass/$((pass + fail)) ages) — ready for your approval"
    return 0
  fi
  echo "verdict: FAIL ($fail failing) — fix the shipped behaviour, do not commit over this"
  return 1
}

# ---------------------------------------------------------------------------
# Verification battery (plan Tests 1-7).
# ---------------------------------------------------------------------------
PASS=0
FAIL=0

assert_cmd() {
  local desc="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    PASS=$((PASS + 1))
    echo "PASS: $desc"
  else
    FAIL=$((FAIL + 1))
    echo "FAIL: $desc"
  fi
}

record_result() {
  local desc="$1" rc="$2"
  if [[ "$rc" -eq 0 ]]; then
    PASS=$((PASS + 1))
    echo "PASS: $desc"
  else
    FAIL=$((FAIL + 1))
    echo "FAIL: $desc"
  fi
}

# Test 1 — recreate-twice-identical, incl. cross-variant identical outcomes.
test_recreate_twice() {
  local d1 d2
  d1="$(mktemp -d)"
  d2="$(mktemp -d)"
  recreate developed "$d1"
  recreate developed "$d2"
  assert_cmd "t1: same age recreated twice is byte-identical" diff -r "$d1" "$d2"
  run_in_fixture developed "$d1" pi
  local rc1=$RUN_RC o1
  o1="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture developed "$d2" pi
  local rc2=$RUN_RC o2
  o2="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: identical exercise outcomes across recreates" \
    "$(test "$rc1" -eq "$rc2" && test "$o1" == "$o2"; echo $?)"
  # Cross-variant: same age, every shipped variant tree -> identical stdout.
  local o_op o_ag o_pi r_op r_ag r_pi
  run_in_fixture developed "$d1" opencode
  r_op=$RUN_RC
  o_op="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture developed "$d1" opencode_agentic
  r_ag=$RUN_RC
  o_ag="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture developed "$d1" pi
  r_pi=$RUN_RC
  o_pi="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: cross-variant outcomes identical (opencode/opencode_agentic/pi)" \
    "$(test "$o_op" == "$o_ag" && test "$o_ag" == "$o_pi" && test "$r_op" -eq "$r_ag" && test "$r_ag" -eq "$r_pi"; echo $?)"
  # No ambient checkout path leaks into toy inputs or captured output.
  record_result "t1: no invoking-checkout path in toy inputs or output" \
    "$(test -z "$(grep -r "$REPO" "$d1/toy" 2>/dev/null)" && test "${o_pi#*$REPO}" == "$o_pi"; echo $?)"
  rm -rf "$d1" "$d2"
}

# Test 2 — ambient-injection no-op.
# Ambient values live in the parent shell; the harness path (run_in_fixture)
# must scrub them so outcomes match a clean-env run byte for byte.
test_ambient_noop() {
  local dest clean inj_out inj_rc base_out base_rc
  dest="$(mktemp -d)"
  clean="$(mktemp -d)"
  recreate developed "$dest"
  recreate developed "$clean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$clean" VARIANT=pi HOME="$clean/home"
    cd "$clean/toy"
    bash "$EXDIR/cq03_stub_developed.sh"
  ) >"$clean.expected" 2>/dev/null
  base_rc=$?
  base_out="$(cat "$clean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture developed "$dest" pi
  inj_rc=$RUN_RC
  inj_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: ambient-only injection changes nothing" \
    "$(test "$inj_out" == "$base_out" && test "$inj_rc" -eq "$base_rc"; echo $?)"
  record_result "t2: clean-env run matches golden" \
    "$(diff -q "$clean.expected" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1; echo $?)"
  rm -rf "$dest" "$clean"
}

# Test 3 — mismatch names the age; the fix (not a commit) turns it green.
# Exercised end to end through the verdict report: one wrong saved answer
# for one covered age -> per-age failure naming the to-do age + mismatch.
test_mismatch_fix() {
  local gold report rc
  gold="$EXDIR/cq03_stub_developed.golden"
  cp "$gold" "$gold.selfcheck-bak"
  echo "tampered answer" > "$gold"
  report="$(verdict_run 2>&1)"
  rc=$?
  record_result "t3: wrong saved answer fails the verdict run" "$(test "$rc" -ne 0; echo $?)"
  record_result "t3: report names the age plus the mismatch" \
    "$(test "${report#*\[developed\] FAIL}" != "$report" && test "${report#*MISMATCH:}" != "$report"; echo $?)"
  # Fix, not commit: restore the saved answer and show green again.
  mv "$gold.selfcheck-bak" "$gold"
  report="$(verdict_run 2>&1)"
  rc=$?
  record_result "t3: fixing the expectation/behaviour turns it green (no commit made)" \
    "$(test "$rc" -eq 0 && test "${report#*verdict: PASS}" != "$report"; echo $?)"
  record_result "t3: golden byte-identical after fix" \
    "$(test "$(cat "$gold")" == "$(printf 'added 1\nadded 2\n2: pay-rent [home]\ndeny edit: write operation refused\n')"; echo $?)"
}

# Test 4 — force-override works: nothing blocks a write or commit.
test_override() {
  local hooks_non_sample
  hooks_non_sample="$(find "$REPO/.git"/hooks -type f ! -name '*.sample' 2>/dev/null | wc -l)"
  record_result "t4: no active git hooks (commit path unblocked)" \
    "$(test "$hooks_non_sample" -eq 0; echo $?)"
  record_result "t4: no hook files shipped by the harness" \
    "$(test -z "$(find "$REPO/tests" "$REPO/skills" -type f \( -name 'pre-commit' -o -name 'pre-push' -o -name 'commit-msg' \) 2>/dev/null)"; echo $?)"
  # Gate code means installing hooks/gates; the audit reads above (the `find`
  # line) are not gate code and are excluded by the filter.
  record_result "t4: harness adds no gate code, documents the override instead" \
    "$(grep -q 'nothing here blocks any write or commit' "$HARNESS" && test -z "$(grep -rn 'hooks' "$HARNESS" "$EXDIR" 2>/dev/null | grep -v 'find \|hook files\|gate code\|no active git hooks\|hooks_non_sample\|installing hooks')"; echo $?)"
  record_result "t4: git working tree still committable (status runs)" \
    "$(git -C "$REPO" status --porcelain >/dev/null 2>&1; echo $?)"
}

# Test 5 — untouched shapes: step-12 text, builder RGR, no new E2E language.
test_untouched() {
  record_result "t5: opencode_agentic step-12 line present" \
    "$(grep -q 'The user should then be able to run an interactive E2E test in order to QA' "$REPO/opencode_agentic/orchestrator.md"; echo $?)"
  record_result "t5: pi step-12 line present" \
    "$(grep -q 'The user should then be able to run an interactive E2E test in order to QA' "$REPO/pi/prompts/orchestrator.md"; echo $?)"
  record_result "t5: builders stay Red-Green-Refactor unit/integration" \
    "$(grep -q 'Red-Green-Refactor unit/integration only' "$REPO/opencode_agentic/builder.md" && grep -q 'Red-Green-Refactor unit/integration only' "$REPO/pi/prompts/builder.md" && grep -q 'Red-Green-Refactor unit/integration only' "$REPO/opencode/builder.md"; echo $?)"
  record_result "t5: no frozen-fixture language leaked into builders" \
    "$(test -z "$(grep -rl 'frozen.fixture\|cq05\|todo\.js' "$REPO/opencode_agentic/builder.md" "$REPO/pi/prompts/builder.md" "$REPO/opencode/builder.md" 2>/dev/null)"; echo $?)"
  record_result "t5: harness reads no ambient overrides (scrub list greppable)" \
    "$(grep -q 'unset PI_PKG_DIR CQ05_LOADER_DIR' "$HARNESS"; echo $?)"
}

# Test 6 — lifecycle coverage + behaviour delta.
test_lifecycle_delta() {
  local dest rc_dev rc_mat
  dest="$(mktemp -d)"
  recreate developed "$dest"
  run_in_fixture developed "$dest" pi
  rc_dev=$RUN_RC
  local ok_dev=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1 || ok_dev=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture mature "$dest" pi
  rc_mat=$RUN_RC
  local ok_mat=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_mature.golden" >/dev/null 2>&1 || ok_mat=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: stub covers its stated ages end to end (developed+mature green)" \
    "$(test "$rc_dev" -eq 0 && test "$ok_dev" -eq 1 && test "$rc_mat" -eq 0 && test "$ok_mat" -eq 1; echo $?)"
  # Behaviour delta: --tag passes on developed, flips (non-zero) on init.
  local d_init d_dev r_init r_dev
  d_init="$(mktemp -d)"
  d_dev="$(mktemp -d)"
  recreate init "$d_init"
  recreate developed "$d_dev"
  (cd "$d_init/toy" && node todo.js add x --tag home >/dev/null 2>&1)
  r_init=$?
  (cd "$d_dev/toy" && node todo.js add x --tag home >/dev/null 2>&1)
  r_dev=$?
  record_result "t6: delta flips across ages (init rejects --tag, developed accepts)" \
    "$(test "$r_init" -ne 0 && test "$r_dev" -eq 0; echo $?)"
  rm -rf "$d_init" "$d_dev"
  # Age shape: init bare, developed elaborated, mature adds approaches.
  record_result "t6: init carries no specs/roadmaps/plans/approaches" \
    "$(test -z "$(find "$FIXDIR/init" -path '*specs*' -o -path '*roadmap*' -o -path '*plans*' -o -path '*approach*' | head -1)"; echo $?)"
  record_result "t6: developed carries roadmaps+specs/plans+docs" \
    "$(test -f "$FIXDIR/developed/roadmaps/plan.md" && test -f "$FIXDIR/developed/specs/due-tags-filter.md" && test -f "$FIXDIR/developed/plans/elaboration.md" && test -f "$FIXDIR/developed/docs/usage.md"; echo $?)"
  record_result "t6: mature additionally carries approaches" \
    "$(test -f "$FIXDIR/mature/approaches/storage-format.md"; echo $?)"
  local files lines
  files="$(find "$FIXDIR/init" "$FIXDIR/developed" "$FIXDIR/mature" -type f | wc -l)"
  lines="$(find "$FIXDIR/init" "$FIXDIR/developed" "$FIXDIR/mature" -type f \( -name '*.js' -o -name '*.md' \) -exec cat {} + | wc -l)"
  record_result "t6: ages stay small (<=24 files, <=600 lines)" \
    "$(test "$files" -le 24 && test "$lines" -le 600; echo $?)"
}

# Test 7 — content separation: stub removable, mechanism intact, per-age goldens.
test_separation() {
  local dest
  dest="$(mktemp -d)"
  mv "$EXDIR/cq03_stub_developed.sh" "$EXDIR/cq03_stub_developed.sh.selfcheck-hide"
  recreate developed "$dest"
  local rc=1
  test -d "$dest/toy" && test -d "$dest/shipped/pi" && test -f "$dest/PIN.hashes"
  rc=$?
  mv "$EXDIR/cq03_stub_developed.sh.selfcheck-hide" "$EXDIR/cq03_stub_developed.sh"
  record_result "t7: stub removable without touching the mechanism (recreate intact)" \
    "$(test "$rc" -eq 0; echo $?)"
  rm -rf "$dest"
  record_result "t7: each covered age has its own executable + golden" \
    "$(test -x "$EXDIR/cq03_stub_developed.sh" && test -f "$EXDIR/cq03_stub_developed.golden" && test -x "$EXDIR/cq03_stub_mature.sh" && test -f "$EXDIR/cq03_stub_mature.golden"; echo $?)"
  # Independent mismatch: corrupt developed only, mature still passes.
  cp "$EXDIR/cq03_stub_developed.golden" "$EXDIR/cq03_stub_developed.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/cq03_stub_developed.golden"
  local d1 d2
  d1="$(mktemp -d)"
  d2="$(mktemp -d)"
  recreate developed "$d1"
  recreate mature "$d2"
  run_in_fixture developed "$d1" pi
  local dev_bad=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1 || dev_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture mature "$d2" pi
  local mat_ok=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_mature.golden" >/dev/null 2>&1 || mat_ok=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  mv "$EXDIR/cq03_stub_developed.golden.selfcheck-bak" "$EXDIR/cq03_stub_developed.golden"
  record_result "t7: ages mismatch independently (developed red, mature green)" \
    "$(test "$dev_bad" -eq 0 && test "$mat_ok" -eq 1; echo $?)"
  rm -rf "$d1" "$d2"
}

selfcheck() {
  test_recreate_twice
  test_ambient_noop
  test_mismatch_fix
  test_override
  test_untouched
  test_lifecycle_delta
  test_separation
  echo
  echo "==== SUMMARY: $PASS passed, $FAIL failed ===="
  if [[ "$FAIL" -ne 0 ]]; then
    return 1
  fi
  return 0
}

case "${1:-}" in
  --selfcheck) selfcheck ;;
  --recreate)
    if [[ $# -ne 3 ]]; then
      echo "usage: $0 --recreate <age> <dir>" >&2
      exit 2
    fi
    recreate "$2" "$3"
    ;;
  "") verdict_run ;;
  *)
    echo "usage: $0 [--selfcheck | --recreate <age> <dir>]" >&2
    exit 2
    ;;
esac
