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
# - SO04 bounded extension (plan Step 5): exercise owners are now a registry
#   (owner | covered ages | executable prefix | description). CQ03 keeps
#   developed+mature; SO04 adds init. recreate() also pins skills/ under
#   shipped/skills so selection-skill exercises read the real shipped text.
#   The CQ05 contract (one executable per covered age, single MISMATCH: line,
#   golden-stdout comparison, per-age report, no blocking gate) is unchanged.
#   This mechanism extension stays inside SO04 and is flagged for the future
#   testing roadmap (CQ05 section 8 coherence touchpoint); no TI spec created.
# - NS01 bounded extension (plan Step 6): a third owner row (NS01) covers the
#   Mature age with its own executable+golden. The exercise asserts the shared
#   session skill (single copy), the two in-scope child/versionner/permission
#   deltas, and the scoped-out non-agentic tree carrying no NS01 delta. No new
#   age is added; extra material is created at runtime under the fixture's own
#   ns01-work/ scratch, so the CQ05 contract and the existing shape budgets are
#   unchanged.
# - VS01 bounded extension (plan Step 6): a fourth owner row (VS01) covers the
#   Mature age with its own executable+golden. The exercise asserts the versionner
#   role contract in all three variant trees (bump policy, CONTRIBUTING.md
#   reading, freeze preserved, session exemption x2) and the coordinator duties
#   only in the two coordinator-bearing trees (hardened closing beat, version-file
#   and CONTRIBUTING.md ownership, safety net), with the scoped-out opencode/ tree
#   asserted clean. No new age is added; the managed-project material (version
#   convention, version artifact, working test suite, real git) is created at
#   runtime under the fixture's own vs01-work/ scratch, so the CQ05 contract and
#   the existing shape budgets are unchanged. This mechanism extension stays
#   inside VS01 and is flagged for the future testing roadmap (CQ05 section 8
#   coherence touchpoint); no TI spec created.
# - VS02 bounded extension (plan Step 7): a fifth owner row (VS02) covers the
#   Mature age with its own executable+golden. The exercise asserts the role
#   contract x2 (landing duties, branch-commit mode rename), the orchestrator
#   duties x2 (spec/<CODE> entry beat, landing bump authoring, conflict orders,
#   safety net re-targeted), the shared skill's NS01 accept beat re-scoped to
#   squash, the scoped-out opencode/ tree clean of all VS02 deltas, builder
#   denies intact, and the spec's real-git QA beats 1-12. No new age is added;
#   runtime material lives under the fixture's own vs02-work/ scratch, so the
#   CQ05 contract (one executable per covered age, single MISMATCH: line,
#   golden-stdout comparison, no blocking gate) and the existing shape budgets
#   are unchanged. The designed-red fix for the session->branch mode rename is
#   the two presence-grep token swaps recorded in the ns01/vs01 exercises
#   (goldens byte-identical, success stdout unchanged). This mechanism extension
#   stays inside VS02 and is flagged for the future testing roadmap (CQ05
#   section 8 coherence touchpoint); no TI spec created.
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

# Ages available as pins; ages each exercise owner covers (owner's choice, 1-3).
ALL_AGES="init developed mature"

# Owner registry: one row per exercise owner. Pipe-separated fields:
#   owner-id | covered ages | executable prefix | description
# The executable for OWNER covering AGE is "$EXDIR/${prefix}_${age}.sh"; its
# saved answer is the same path with .golden. Owners select the ages they cover
# (CQ05 section 3); covering all three is never required.
OWNER_REGISTRY="\
CQ03|developed mature|cq03_stub|CQ03 permissions via toy (add/list --tag filter, deny edit) through portable resolution
SO04|init|so04_maturity|SO04 spec maturity score drafting, selection, and implementation freeze (creation-time)
NS01|mature|ns01_session|NS01 non-interactive session: shared skill, x2 in-scope child/versionner/permission deltas, scoped-out opencode/ tree asserted clean, four-axis selection (5 specs -> 2 admitted), git-only run, terminal marks, session notes, suppression, park, resume
VS01|mature|vs01_contract|VS01 commit contract: role contract x3 (bump policy, CONTRIBUTING.md reading, freeze preserved, session exemption x2); coordinator duties x2 (hardening, version-file/CONTRIBUTING.md ownership, safety net); scoped-out opencode/ tree asserted clean of coordinator duties
VS02|mature|vs02_landing|VS02 spec branch landing: role duties x2 (squash landing, highest-wins bump, coherence on full branch diff, conflict surfacing, selective staging, branch-commit mode rename); orchestrator duties x2 (spec/<CODE> opening, landing bump authoring, conflict orders, safety net re-targeted); NS01 accept beat re-scoped to squash in the shared skill; scoped-out opencode/ tree asserted clean of all VS02 deltas; real-git beats 1-12"

# Print the ids of every registered owner, one per line.
owner_ids() {
  local row
  while IFS= read -r row; do
    printf '%s\n' "${row%%|*}"
  done <<< "$OWNER_REGISTRY"
}

# Print field IDX (1=id, 2=ages, 3=prefix, 4=description) of OWNER.
owner_field() {
  local want="$1" idx="$2" row i f
  while IFS= read -r row; do
    [[ "${row%%|*}" == "$want" ]] || continue
    i=1
    local IFS='|'
    for f in $row; do
      if [[ "$i" -eq "$idx" ]]; then
        printf '%s' "$f"
        return 0
      fi
      i=$((i + 1))
    done
  done <<< "$OWNER_REGISTRY"
  return 1
}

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
  cp -r "$REPO/skills" "$dest/shipped/skills"
  cp "$REPO/copyOpencodeToXDG.sh" "$dest/shipped/copyOpencodeToXDG.sh"
  (cd "$dest/toy" && sha256sum $(find . -type f | sort)) > "$dest/PIN.hashes"
}

# Run OWNER's exercise for AGE in an already-recreated fixture.
# Prints the per-age result line; caller reads globals RUN_RC/RUN_MISMATCH.
run_in_fixture() {
  local owner="$1" age="$2" dest="$3" variant="$4"
  local prefix out err rc
  prefix="$(owner_field "$owner" 3)" || {
    echo "unknown exercise owner: $owner" >&2
    return 2
  }
  out="$(mktemp)"
  err="$(mktemp)"
  (
    scrubbed_env "$dest"
    export FIXTURE_ROOT="$dest" VARIANT="$variant"
    cd "$dest/toy"
    bash "$EXDIR/${prefix}_${age}.sh"
  ) >"$out" 2>"$err"
  rc=$?
  RUN_OWNER="$owner"
  RUN_AGE="$age"
  RUN_OUT="$out"
  RUN_ERR="$err"
  RUN_RC=$rc
  RUN_MISMATCH="$(grep -m1 '^MISMATCH:' "$out" || true)"
}

# Verdict run over every owner and its covered ages (default mode).
verdict_run() {
  local variant="${VARIANT:-pi}"
  local pass=0 fail=0
  local row owner ages prefix desc age dest
  echo "CQ05 frozen-fixture verdict"
  echo "owners: $(owner_ids | tr '\n' ' ')(owner's choice of ages; covering all three never required)"
  while IFS= read -r row; do
    owner="${row%%|*}"
    ages="$(owner_field "$owner" 2)"
    prefix="$(owner_field "$owner" 3)"
    desc="$(owner_field "$owner" 4)"
    for age in $ages; do
      dest="$(mktemp -d)"
      recreate "$age" "$dest"
      run_in_fixture "$owner" "$age" "$dest" "$variant"
      local rc=$RUN_RC out="$RUN_OUT"
      if [[ $rc -eq 0 ]] && diff -q "$out" "$EXDIR/${prefix}_${age}.golden" >/dev/null 2>&1; then
        echo "[$owner/$age] PASS — exercised: $desc"
        pass=$((pass + 1))
      else
        echo "[$owner/$age] FAIL — ${RUN_MISMATCH:-MISMATCH: $owner/$age golden-stdout divergence}"
        if [[ -z "$RUN_MISMATCH" ]]; then
          diff "$EXDIR/${prefix}_${age}.golden" "$out" | head -5 || true
        fi
        fail=$((fail + 1))
      fi
      rm -f "$out" "$RUN_ERR"
      rm -rf "$dest"
    done
  done <<< "$OWNER_REGISTRY"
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
  run_in_fixture CQ03 developed "$d1" pi
  local rc1=$RUN_RC o1
  o1="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture CQ03 developed "$d2" pi
  local rc2=$RUN_RC o2
  o2="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: identical exercise outcomes across recreates" \
    "$(test "$rc1" -eq "$rc2" && test "$o1" == "$o2"; echo $?)"
  # Cross-variant: same age, every shipped variant tree -> identical stdout.
  local o_op o_ag o_pi r_op r_ag r_pi
  run_in_fixture CQ03 developed "$d1" opencode
  r_op=$RUN_RC
  o_op="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture CQ03 developed "$d1" opencode_agentic
  r_ag=$RUN_RC
  o_ag="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture CQ03 developed "$d1" pi
  r_pi=$RUN_RC
  o_pi="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: cross-variant outcomes identical (opencode/opencode_agentic/pi)" \
    "$(test "$o_op" == "$o_ag" && test "$o_ag" == "$o_pi" && test "$r_op" -eq "$r_ag" && test "$r_ag" -eq "$r_pi"; echo $?)"
  # SO04 init: recreated twice byte-identical, cross-variant outcomes identical.
  local d3 d4
  d3="$(mktemp -d)"
  d4="$(mktemp -d)"
  recreate init "$d3"
  recreate init "$d4"
  assert_cmd "t1: SO04/init recreated twice is byte-identical" diff -r "$d3" "$d4"
  local s_op s_ag s_pi sr_op sr_ag sr_pi
  run_in_fixture SO04 init "$d3" opencode
  sr_op=$RUN_RC
  s_op="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture SO04 init "$d3" opencode_agentic
  sr_ag=$RUN_RC
  s_ag="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture SO04 init "$d3" pi
  sr_pi=$RUN_RC
  s_pi="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: SO04/init cross-variant outcomes identical" \
    "$(test "$s_op" == "$s_ag" && test "$s_ag" == "$s_pi" && test "$sr_op" -eq "$sr_ag" && test "$sr_ag" -eq "$sr_pi"; echo $?)"
  record_result "t1: each fixture carries shipped/skills with both selection skills" \
    "$(test -f "$d3/shipped/skills/next-specs-candidates/SKILL.md" && test -f "$d3/shipped/skills/best-next-spec/SKILL.md"; echo $?)"
  # NS01 mature: recreated twice byte-identical; cross-variant outcomes identical
  # (the exercise reads every shipped tree, so the summary is variant-independent).
  local d5 d6 n_op n_ag n_pi nr_op nr_ag nr_pi
  d5="$(mktemp -d)"
  d6="$(mktemp -d)"
  recreate mature "$d5"
  recreate mature "$d6"
  assert_cmd "t1: NS01/mature recreated twice is byte-identical" diff -r "$d5" "$d6"
  run_in_fixture NS01 mature "$d5" opencode
  nr_op=$RUN_RC
  n_op="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture NS01 mature "$d5" opencode_agentic
  nr_ag=$RUN_RC
  n_ag="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture NS01 mature "$d5" pi
  nr_pi=$RUN_RC
  n_pi="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: NS01/mature cross-variant outcomes identical" \
    "$(test "$n_op" == "$n_ag" && test "$n_ag" == "$n_pi" && test "$nr_op" -eq "$nr_ag" && test "$nr_ag" -eq "$nr_pi"; echo $?)"
  # VS01 mature: recreated twice byte-identical; cross-variant outcomes identical
  # (the exercise reads every shipped tree, so the summary is variant-independent).
  local d7 d8 v_op v_ag v_pi vr_op vr_ag vr_pi
  d7="$(mktemp -d)"
  d8="$(mktemp -d)"
  recreate mature "$d7"
  recreate mature "$d8"
  assert_cmd "t1: VS01/mature recreated twice is byte-identical" diff -r "$d7" "$d8"
  run_in_fixture VS01 mature "$d7" opencode
  vr_op=$RUN_RC
  v_op="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS01 mature "$d7" opencode_agentic
  vr_ag=$RUN_RC
  v_ag="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS01 mature "$d7" pi
  vr_pi=$RUN_RC
  v_pi="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: VS01/mature cross-variant outcomes identical" \
    "$(test "$v_op" == "$v_ag" && test "$v_ag" == "$v_pi" && test "$vr_op" -eq "$vr_ag" && test "$vr_ag" -eq "$vr_pi"; echo $?)"
  # VS02 mature: recreated twice byte-identical; cross-variant outcomes identical
  # (the exercise reads every shipped tree, so the summary is variant-independent).
  local d9 d10 w_op w_ag w_pi wr_op wr_ag wr_pi
  d9="$(mktemp -d)"
  d10="$(mktemp -d)"
  recreate mature "$d9"
  recreate mature "$d10"
  assert_cmd "t1: VS02/mature recreated twice is byte-identical" diff -r "$d9" "$d10"
  run_in_fixture VS02 mature "$d9" opencode
  wr_op=$RUN_RC
  w_op="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS02 mature "$d9" opencode_agentic
  wr_ag=$RUN_RC
  w_ag="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS02 mature "$d9" pi
  wr_pi=$RUN_RC
  w_pi="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: VS02/mature cross-variant outcomes identical" \
    "$(test "$w_op" == "$w_ag" && test "$w_ag" == "$w_pi" && test "$wr_op" -eq "$wr_ag" && test "$wr_ag" -eq "$wr_pi"; echo $?)"
  # No ambient checkout path leaks into toy inputs or captured output.
  record_result "t1: no invoking-checkout path in toy inputs or output" \
    "$(test -z "$(grep -r "$REPO" "$d1/toy" 2>/dev/null)" && test "${o_pi#*$REPO}" == "$o_pi"; echo $?)"
  rm -rf "$d1" "$d2" "$d3" "$d4" "$d5" "$d6" "$d7" "$d8" "$d9" "$d10"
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
  run_in_fixture CQ03 developed "$dest" pi
  inj_rc=$RUN_RC
  inj_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: ambient-only injection changes nothing" \
    "$(test "$inj_out" == "$base_out" && test "$inj_rc" -eq "$base_rc"; echo $?)"
  record_result "t2: clean-env run matches golden" \
    "$(diff -q "$clean.expected" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1; echo $?)"
  # SO04/init: same ambient no-op contract.
  local idest iclean ise_rc ibase_rc ise_out ibase_out
  idest="$(mktemp -d)"
  iclean="$(mktemp -d)"
  recreate init "$idest"
  recreate init "$iclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$iclean" VARIANT=pi HOME="$iclean/home"
    cd "$iclean/toy"
    bash "$EXDIR/so04_maturity_init.sh"
  ) >"$iclean.expected" 2>/dev/null
  ibase_rc=$?
  ibase_out="$(cat "$iclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture SO04 init "$idest" pi
  ise_rc=$RUN_RC
  ise_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: SO04/init ambient-only injection changes nothing" \
    "$(test "$ise_out" == "$ibase_out" && test "$ise_rc" -eq "$ibase_rc"; echo $?)"
  record_result "t2: SO04/init clean-env run matches golden" \
    "$(diff -q "$iclean.expected" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1; echo $?)"
  # NS01/mature: same ambient no-op contract.
  local ndest nclean nse_rc nbase_rc nse_out nbase_out
  ndest="$(mktemp -d)"
  nclean="$(mktemp -d)"
  recreate mature "$ndest"
  recreate mature "$nclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$nclean" VARIANT=pi HOME="$nclean/home"
    cd "$nclean/toy"
    bash "$EXDIR/ns01_session_mature.sh"
  ) >"$nclean.expected" 2>/dev/null
  nbase_rc=$?
  nbase_out="$(cat "$nclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture NS01 mature "$ndest" pi
  nse_rc=$RUN_RC
  nse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: NS01/mature ambient-only injection changes nothing" \
    "$(test "$nse_out" == "$nbase_out" && test "$nse_rc" -eq "$nbase_rc"; echo $?)"
  record_result "t2: NS01/mature clean-env run matches golden" \
    "$(diff -q "$nclean.expected" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1; echo $?)"
  # VS01/mature: same ambient no-op contract.
  local vdest vclean vse_rc vbase_rc vse_out vbase_out
  vdest="$(mktemp -d)"
  vclean="$(mktemp -d)"
  recreate mature "$vdest"
  recreate mature "$vclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$vclean" VARIANT=pi HOME="$vclean/home"
    cd "$vclean/toy"
    bash "$EXDIR/vs01_contract_mature.sh"
  ) >"$vclean.expected" 2>/dev/null
  vbase_rc=$?
  vbase_out="$(cat "$vclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture VS01 mature "$vdest" pi
  vse_rc=$RUN_RC
  vse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: VS01/mature ambient-only injection changes nothing" \
    "$(test "$vse_out" == "$vbase_out" && test "$vse_rc" -eq "$vbase_rc"; echo $?)"
  record_result "t2: VS01/mature clean-env run matches golden" \
    "$(diff -q "$vclean.expected" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1; echo $?)"
  # VS02/mature: same ambient no-op contract.
  local wdest wclean wse_rc wbase_rc wse_out wbase_out
  wdest="$(mktemp -d)"
  wclean="$(mktemp -d)"
  recreate mature "$wdest"
  recreate mature "$wclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$wclean" VARIANT=pi HOME="$wclean/home"
    cd "$wclean/toy"
    bash "$EXDIR/vs02_landing_mature.sh"
  ) >"$wclean.expected" 2>/dev/null
  wbase_rc=$?
  wbase_out="$(cat "$wclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture VS02 mature "$wdest" pi
  wse_rc=$RUN_RC
  wse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: VS02/mature ambient-only injection changes nothing" \
    "$(test "$wse_out" == "$wbase_out" && test "$wse_rc" -eq "$wbase_rc"; echo $?)"
  record_result "t2: VS02/mature clean-env run matches golden" \
    "$(diff -q "$wclean.expected" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1; echo $?)"
  rm -f "$clean.expected" "$iclean.expected" "$nclean.expected" "$vclean.expected" "$wclean.expected"
  rm -rf "$dest" "$clean" "$idest" "$iclean" "$ndest" "$nclean" "$vdest" "$vclean" "$wdest" "$wclean"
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
    "$(test "${report#*\[CQ03/developed\] FAIL}" != "$report" && test "${report#*MISMATCH:}" != "$report"; echo $?)"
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
  run_in_fixture CQ03 developed "$dest" pi
  rc_dev=$RUN_RC
  local ok_dev=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1 || ok_dev=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture CQ03 mature "$dest" pi
  rc_mat=$RUN_RC
  local ok_mat=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_mature.golden" >/dev/null 2>&1 || ok_mat=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: stub covers its stated ages end to end (developed+mature green)" \
    "$(test "$rc_dev" -eq 0 && test "$ok_dev" -eq 1 && test "$rc_mat" -eq 0 && test "$ok_mat" -eq 1; echo $?)"
  # Registry states each owner's ages; SO04 covers init only and NS01 mature.
  record_result "t6: registry states CQ03 developed+mature, SO04 init, NS01 mature, VS01 mature, VS02 mature" \
    "$(test "$(owner_field CQ03 2)" == "developed mature" && test "$(owner_field SO04 2)" == "init" && test "$(owner_field NS01 2)" == "mature" && test "$(owner_field VS01 2)" == "mature" && test "$(owner_field VS02 2)" == "mature"; echo $?)"
  local rc_so04 ok_so04=1
  dest="$(mktemp -d)"
  recreate init "$dest"
  run_in_fixture SO04 init "$dest" pi
  rc_so04=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1 || ok_so04=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: SO04/init exercise end to end green" \
    "$(test "$rc_so04" -eq 0 && test "$ok_so04" -eq 1; echo $?)"
  # NS01 covers the Mature age and is green.
  local rc_ns01 ok_ns01=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture NS01 mature "$dest" pi
  rc_ns01=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1 || ok_ns01=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: NS01/mature exercise end to end green" \
    "$(test "$rc_ns01" -eq 0 && test "$ok_ns01" -eq 1; echo $?)"
  # VS01 covers the Mature age and is green.
  local rc_vs01 ok_vs01=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture VS01 mature "$dest" pi
  rc_vs01=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1 || ok_vs01=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: VS01/mature exercise end to end green" \
    "$(test "$rc_vs01" -eq 0 && test "$ok_vs01" -eq 1; echo $?)"
  # VS02 covers the Mature age and is green.
  local rc_vs02 ok_vs02=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture VS02 mature "$dest" pi
  rc_vs02=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1 || ok_vs02=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: VS02/mature exercise end to end green" \
    "$(test "$rc_vs02" -eq 0 && test "$ok_vs02" -eq 1; echo $?)"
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
    "$(test -x "$EXDIR/cq03_stub_developed.sh" && test -f "$EXDIR/cq03_stub_developed.golden" && test -x "$EXDIR/cq03_stub_mature.sh" && test -f "$EXDIR/cq03_stub_mature.golden" && test -x "$EXDIR/so04_maturity_init.sh" && test -f "$EXDIR/so04_maturity_init.golden" && test -x "$EXDIR/ns01_session_mature.sh" && test -f "$EXDIR/ns01_session_mature.golden" && test -x "$EXDIR/vs01_contract_mature.sh" && test -f "$EXDIR/vs01_contract_mature.golden" && test -x "$EXDIR/vs02_landing_mature.sh" && test -f "$EXDIR/vs02_landing_mature.golden"; echo $?)"
  # Independent mismatch: corrupt developed only, mature + SO04 init still pass.
  cp "$EXDIR/cq03_stub_developed.golden" "$EXDIR/cq03_stub_developed.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/cq03_stub_developed.golden"
  local d1 d2 d3
  d1="$(mktemp -d)"
  d2="$(mktemp -d)"
  d3="$(mktemp -d)"
  recreate developed "$d1"
  recreate mature "$d2"
  recreate init "$d3"
  run_in_fixture CQ03 developed "$d1" pi
  local dev_bad=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1 || dev_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture CQ03 mature "$d2" pi
  local mat_ok=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_mature.golden" >/dev/null 2>&1 || mat_ok=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture SO04 init "$d3" pi
  local so04_ok=1
  diff -q "$RUN_OUT" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1 || so04_ok=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture NS01 mature "$d2" pi
  local ns_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1 || ns_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS01 mature "$d2" pi
  local vs_indep=1
  diff -q "$RUN_OUT" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1 || vs_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS02 mature "$d2" pi
  local vs02_indep=1
  diff -q "$RUN_OUT" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1 || vs02_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  mv "$EXDIR/cq03_stub_developed.golden.selfcheck-bak" "$EXDIR/cq03_stub_developed.golden"
  record_result "t7: ages mismatch independently (developed red, mature+SO04+NS01+VS01+VS02 green)" \
    "$(test "$dev_bad" -eq 0 && test "$mat_ok" -eq 1 && test "$so04_ok" -eq 1 && test "$ns_indep" -eq 1 && test "$vs_indep" -eq 1 && test "$vs02_indep" -eq 1; echo $?)"
  record_result "t7: corrupting only the CQ03 developed golden leaves VS02 green" \
    "$(test "$vs02_indep" -eq 1; echo $?)"
  rm -rf "$d1" "$d2" "$d3"
  # Content separation is real: removing a maturity rule from a fixture's
  # shipped copy flips SO04's exercise red with a single MISMATCH: init line.
  local dn
  dn="$(mktemp -d)"
  recreate init "$dn"
  grep -v 'Maturity' "$dn/shipped/skills/next-specs-candidates/SKILL.md" > "$dn/sk.tmp"
  mv "$dn/sk.tmp" "$dn/shipped/skills/next-specs-candidates/SKILL.md"
  run_in_fixture SO04 init "$dn" pi
  local neg_skill_rc=$RUN_RC neg_skill_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn"
  record_result "t7: removing the Maturity column from a shipped skill flips SO04 red" \
    "$(test "$neg_skill_rc" -ne 0 && test "${neg_skill_mis#MISMATCH: init}" != "$neg_skill_mis"; echo $?)"
  local dp
  dp="$(mktemp -d)"
  recreate init "$dp"
  grep -v '^maturity: <1-10>$' "$dp/shipped/opencode_agentic/spec.md" > "$dp/sp.tmp"
  mv "$dp/sp.tmp" "$dp/shipped/opencode_agentic/spec.md"
  run_in_fixture SO04 init "$dp" pi
  local neg_prompt_rc=$RUN_RC neg_prompt_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dp"
  record_result "t7: removing the maturity template line from a shipped prompt flips SO04 red" \
    "$(test "$neg_prompt_rc" -ne 0 && test "${neg_prompt_mis#MISMATCH: init}" != "$neg_prompt_mis"; echo $?)"
  # NS01 content separation: removing a shared-skill marker, removing the
  # in-scope sessionchild config, or adding an NS01 delta to the scoped-out
  # non-agentic tree flips the exercise red with a single MISMATCH: mature line.
  local dn1
  dn1="$(mktemp -d)"
  recreate mature "$dn1"
  grep -v 'branch list is the mandate' "$dn1/shipped/skills/non-interactive-session/SKILL.md" > "$dn1/sk.tmp"
  mv "$dn1/sk.tmp" "$dn1/shipped/skills/non-interactive-session/SKILL.md"
  run_in_fixture NS01 mature "$dn1" pi
  local neg_ns_skill_rc=$RUN_RC neg_ns_skill_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn1"
  record_result "t7: removing a shared-skill marker flips NS01 red" \
    "$(test "$neg_ns_skill_rc" -ne 0 && test "${neg_ns_skill_mis#MISMATCH: mature}" != "$neg_ns_skill_mis"; echo $?)"
  local dn2
  dn2="$(mktemp -d)"
  recreate mature "$dn2"
  grep -v 'sessionchild' "$dn2/shipped/pi/extensions/persona-permissions.ts" > "$dn2/ext.tmp"
  mv "$dn2/ext.tmp" "$dn2/shipped/pi/extensions/persona-permissions.ts"
  run_in_fixture NS01 mature "$dn2" pi
  local neg_ns_cfg_rc=$RUN_RC neg_ns_cfg_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn2"
  record_result "t7: removing the sessionchild persona from a shipped in-scope config flips NS01 red" \
    "$(test "$neg_ns_cfg_rc" -ne 0 && test "${neg_ns_cfg_mis#MISMATCH: mature}" != "$neg_ns_cfg_mis"; echo $?)"
  local dn3
  dn3="$(mktemp -d)"
  recreate mature "$dn3"
  echo "stray session-child persona" > "$dn3/shipped/opencode/sessionchild.md"
  run_in_fixture NS01 mature "$dn3" pi
  local neg_ns_out_rc=$RUN_RC neg_ns_out_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn3"
  record_result "t7: adding a sessionchild file to the scoped-out opencode/ tree flips NS01 red" \
    "$(test "$neg_ns_out_rc" -ne 0 && test "${neg_ns_out_mis#MISMATCH: mature}" != "$neg_ns_out_mis"; echo $?)"
  local dn4
  dn4="$(mktemp -d)"
  recreate mature "$dn4"
  printf 'session commit\n' >> "$dn4/shipped/opencode/versionner.md"
  run_in_fixture NS01 mature "$dn4" pi
  local neg_ns_ver_rc=$RUN_RC neg_ns_ver_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn4"
  record_result "t7: adding a session-commit line to the scoped-out opencode/versionner.md flips NS01 red" \
    "$(test "$neg_ns_ver_rc" -ne 0 && test "${neg_ns_ver_mis#MISMATCH: mature}" != "$neg_ns_ver_mis"; echo $?)"
  # Tampering the saved answer flips the age red via the golden-stdout comparison.
  cp "$EXDIR/so04_maturity_init.golden" "$EXDIR/so04_maturity_init.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/so04_maturity_init.golden"
  local dg gold_bad=1
  dg="$(mktemp -d)"
  recreate init "$dg"
  run_in_fixture SO04 init "$dg" pi
  diff -q "$RUN_OUT" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1 || gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dg"
  mv "$EXDIR/so04_maturity_init.golden.selfcheck-bak" "$EXDIR/so04_maturity_init.golden"
  record_result "t7: tampering the SO04 golden flips the age red" \
    "$(test "$gold_bad" -eq 0; echo $?)"
  # Tampering the NS01 golden flips the Mature age red.
  cp "$EXDIR/ns01_session_mature.golden" "$EXDIR/ns01_session_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/ns01_session_mature.golden"
  local dng ns_gold_bad=1
  dng="$(mktemp -d)"
  recreate mature "$dng"
  run_in_fixture NS01 mature "$dng" pi
  diff -q "$RUN_OUT" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1 || ns_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dng"
  mv "$EXDIR/ns01_session_mature.golden.selfcheck-bak" "$EXDIR/ns01_session_mature.golden"
  record_result "t7: tampering the NS01 golden flips the age red" \
    "$(test "$ns_gold_bad" -eq 0; echo $?)"
  # VS01 content separation: stripping a version-bump policy marker from a
  # shipped versionner, or leaking a session-commit line into the scoped-out
  # non-agentic versionner, flips VS01 red with a single MISMATCH: mature line.
  local dv1
  dv1="$(mktemp -d)"
  recreate mature "$dv1"
  grep -v 'Breaking change is never automatic' "$dv1/shipped/opencode_agentic/versionner.md" > "$dv1/v.tmp"
  mv "$dv1/v.tmp" "$dv1/shipped/opencode_agentic/versionner.md"
  run_in_fixture VS01 mature "$dv1" pi
  local neg_vs_marker_rc=$RUN_RC neg_vs_marker_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dv1"
  record_result "t7: stripping a version-bump policy marker flips VS01 red" \
    "$(test "$neg_vs_marker_rc" -ne 0 && test "${neg_vs_marker_mis#MISMATCH: mature}" != "$neg_vs_marker_mis"; echo $?)"
  local dv2
  dv2="$(mktemp -d)"
  recreate mature "$dv2"
  printf 'session commit\n' >> "$dv2/shipped/opencode/versionner.md"
  run_in_fixture VS01 mature "$dv2" pi
  local neg_vs_leak_rc=$RUN_RC neg_vs_leak_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dv2"
  record_result "t7: adding a session-commit line to the scoped-out opencode/versionner.md flips VS01 red" \
    "$(test "$neg_vs_leak_rc" -ne 0 && test "${neg_vs_leak_mis#MISMATCH: mature}" != "$neg_vs_leak_mis"; echo $?)"
  # Tampering the VS01 golden flips the Mature age red.
  cp "$EXDIR/vs01_contract_mature.golden" "$EXDIR/vs01_contract_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/vs01_contract_mature.golden"
  local dvg vs_gold_bad=1
  dvg="$(mktemp -d)"
  recreate mature "$dvg"
  run_in_fixture VS01 mature "$dvg" pi
  diff -q "$RUN_OUT" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1 || vs_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvg"
  mv "$EXDIR/vs01_contract_mature.golden.selfcheck-bak" "$EXDIR/vs01_contract_mature.golden"
  record_result "t7: tampering the VS01 golden flips the age red" \
    "$(test "$vs_gold_bad" -eq 0; echo $?)"
  # VS02 content separation: five negative content checks, each flipping VS02
  # red with a single MISMATCH: mature line (strip a landing-duty marker from a
  # shipped in-scope versionner; append a landing/branch-commit line to the
  # scoped-out opencode/versionner.md; strip the squash wording from the shared
  # skill's accept beat; strip the branch-commit mode heading from a shipped
  # in-scope versionner; tamper the VS02 golden).
  local dvs1
  dvs1="$(mktemp -d)"
  recreate mature "$dvs1"
  grep -v 'git merge --squash' "$dvs1/shipped/opencode_agentic/versionner.md" > "$dvs1/v.tmp"
  mv "$dvs1/v.tmp" "$dvs1/shipped/opencode_agentic/versionner.md"
  run_in_fixture VS02 mature "$dvs1" pi
  local neg_vs02_land_rc=$RUN_RC neg_vs02_land_mis="$RUN_MISMATCH"
  local neg_vs02_land_lines
  neg_vs02_land_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs1"
  record_result "t7: stripping a landing-duty marker flips VS02 red" \
    "$(test "$neg_vs02_land_rc" -ne 0 && test "${neg_vs02_land_mis#MISMATCH: mature}" != "$neg_vs02_land_mis" && test "$neg_vs02_land_lines" -eq 1; echo $?)"
  local dvs2
  dvs2="$(mktemp -d)"
  recreate mature "$dvs2"
  printf 'branch commit on spec/<CODE> lands by squash\n' >> "$dvs2/shipped/opencode/versionner.md"
  run_in_fixture VS02 mature "$dvs2" pi
  local neg_vs02_leak_rc=$RUN_RC neg_vs02_leak_mis="$RUN_MISMATCH"
  local neg_vs02_leak_lines
  neg_vs02_leak_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs2"
  record_result "t7: appending a landing/branch-commit line to the scoped-out opencode/versionner.md flips VS02 red" \
    "$(test "$neg_vs02_leak_rc" -ne 0 && test "${neg_vs02_leak_mis#MISMATCH: mature}" != "$neg_vs02_leak_mis" && test "$neg_vs02_leak_lines" -eq 1; echo $?)"
  local dvs3
  dvs3="$(mktemp -d)"
  recreate mature "$dvs3"
  grep -v 'land the accepted work by squash' "$dvs3/shipped/skills/non-interactive-session/SKILL.md" > "$dvs3/sk.tmp"
  mv "$dvs3/sk.tmp" "$dvs3/shipped/skills/non-interactive-session/SKILL.md"
  run_in_fixture VS02 mature "$dvs3" pi
  local neg_vs02_skill_rc=$RUN_RC neg_vs02_skill_mis="$RUN_MISMATCH"
  local neg_vs02_skill_lines
  neg_vs02_skill_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs3"
  record_result "t7: stripping the squash wording from the shared skill flips VS02 red" \
    "$(test "$neg_vs02_skill_rc" -ne 0 && test "${neg_vs02_skill_mis#MISMATCH: mature}" != "$neg_vs02_skill_mis" && test "$neg_vs02_skill_lines" -eq 1; echo $?)"
  local dvs4
  dvs4="$(mktemp -d)"
  recreate mature "$dvs4"
  grep -v '## Branch-commit mode' "$dvs4/shipped/pi/prompts/versionner.md" > "$dvs4/v.tmp"
  mv "$dvs4/v.tmp" "$dvs4/shipped/pi/prompts/versionner.md"
  run_in_fixture VS02 mature "$dvs4" pi
  local neg_vs02_mode_rc=$RUN_RC neg_vs02_mode_mis="$RUN_MISMATCH"
  local neg_vs02_mode_lines
  neg_vs02_mode_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs4"
  record_result "t7: stripping the branch-commit mode from a shipped in-scope versionner flips VS02 red" \
    "$(test "$neg_vs02_mode_rc" -ne 0 && test "${neg_vs02_mode_mis#MISMATCH: mature}" != "$neg_vs02_mode_mis" && test "$neg_vs02_mode_lines" -eq 1; echo $?)"
  # Tampering the VS02 golden flips the Mature age red via the golden-stdout
  # comparison (the harness-side divergence names the age).
  cp "$EXDIR/vs02_landing_mature.golden" "$EXDIR/vs02_landing_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/vs02_landing_mature.golden"
  local dvs5 vs02_gold_bad=1
  dvs5="$(mktemp -d)"
  recreate mature "$dvs5"
  run_in_fixture VS02 mature "$dvs5" pi
  diff -q "$RUN_OUT" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1 || vs02_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs5"
  mv "$EXDIR/vs02_landing_mature.golden.selfcheck-bak" "$EXDIR/vs02_landing_mature.golden"
  record_result "t7: tampering the VS02 golden flips the age red" \
    "$(test "$vs02_gold_bad" -eq 0; echo $?)"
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
