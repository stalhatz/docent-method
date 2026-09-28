#!/usr/bin/env bash
# Integration test harness for deployAgentSystem.sh (spec CQ01, re-scoped by CQ06).
# Sets up sandboxed HOME / project dirs and asserts the 8 required behaviors.
set -u

REPO="/home/stalhatz/Dev/agents"
SCRIPT="$REPO/deployAgentSystem.sh"

PASS=0
FAIL=0

# Run a command; record its exit code, stdout and stderr in globals.
LAST_RC=0
LAST_OUT=""
LAST_ERR=""

assert_cmd() {
  local desc="$1"; shift
  if "$@"; then
    PASS=$((PASS + 1))
    echo "PASS: $desc"
  else
    FAIL=$((FAIL + 1))
    echo "FAIL: $desc"
  fi
}

# Build a fresh, isolated fixture (copy of the script + all source trees) so
# corrupting sources for negative tests never touches the real repo.
make_fixture() {
  local fx
  fx="$(mktemp -d)"
  cp "$SCRIPT" "$fx/"
  cp -r "$REPO/skills" "$fx/skills"
  cp "$REPO/opencode.jsonc" "$fx/opencode.jsonc"
  cp -r "$REPO/opencode_agentic" "$fx/opencode_agentic"
  cp -r "$REPO/pi" "$fx/pi"
  echo "$fx"
}

# Run the script from a fixture with a given HOME and args.
run_script() {
  local fx="$1" home="$2"; shift 2
  local outfile errfile
  outfile="$(mktemp)"
  errfile="$(mktemp)"
  ( cd "$fx" && HOME="$home" bash "./deployAgentSystem.sh" "$@" ) >"$outfile" 2>"$errfile"
  LAST_RC=$?
  LAST_OUT="$(cat "$outfile")"
  LAST_ERR="$(cat "$errfile")"
  rm -f "$outfile" "$errfile"
}

# Count leftover snapshot dirs in TMPDIR.
snapshot_left_count() {
  ls -d "${TMPDIR:-/tmp}/deployAgentSystem."* 2>/dev/null | wc -l
}

# ---------------------------------------------------------------------------
# Test 1 — Core bug fix: opencode.jsonc is now actually deployed.
# ---------------------------------------------------------------------------
test_core_bugfix() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"
  run_script "$fx" "$home"
  assert_cmd "core: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "core: opencode.jsonc deployed (non-empty)" test -s "$home/.config/opencode/opencode.jsonc"
  assert_cmd "core: skills populated" test -n "$(find "$home/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "core: agents populated" test -n "$(find "$home/.config/opencode/agents" -type f 2>/dev/null)"
  assert_cmd "core: agents is the orchestrated tree (orchestrator.md present)" test -f "$home/.config/opencode/agents/orchestrator.md"
  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 2 — set -euo pipefail present at the top.
# ---------------------------------------------------------------------------
test_strict_mode() {
  assert_cmd "strict: 'set -euo pipefail' present" grep -q '^set -euo pipefail$' "$SCRIPT"
}

# ---------------------------------------------------------------------------
# Test 3 — Argument validation.
# ---------------------------------------------------------------------------
test_arg_validation() {
  local fx home proj
  fx="$(make_fixture)"
  home="$(mktemp -d)"

  run_script "$fx" "$home" foobar
  assert_cmd "arg: unknown positional -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: unknown positional -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script "$fx" "$home" --project /nonexistent_dir_xyz
  assert_cmd "arg: --project nonexistent -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: --project nonexistent -> stderr msg" grep -q 'existing directory' <<<"$LAST_ERR"

  proj="$(mktemp -d)"
  run_script "$fx" "$home" --project "$proj" --badflag
  assert_cmd "arg: bad extra flag -> non-zero" test "$LAST_RC" -ne 0

  run_script "$fx" "$home" agentic
  assert_cmd "arg: former 'agentic' token -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: former 'agentic' token -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script "$fx" "$home" --project "$proj"
  assert_cmd "arg: valid --project -> zero" test "$LAST_RC" -eq 0

  run_script "$fx" "$home" --dry-run agentic
  assert_cmd "arg: rejected 'agentic' with --dry-run -> non-zero" test "$LAST_RC" -ne 0

  rm -rf "$fx" "$home" "$proj"
}

# ---------------------------------------------------------------------------
# Test 4 — Truthful counts: never overstate; report 0 on failure.
# ---------------------------------------------------------------------------
test_truthful_counts() {
  local fx home reported actual

  # 4a: corrupt a source (empty skills dir) -> verification fails, count 0.
  fx="$(make_fixture)"
  home="$(mktemp -d)"
  rm -rf "$fx/skills"; mkdir -p "$fx/skills"
  run_script "$fx" "$home"
  assert_cmd "counts: empty source -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "counts: reports 'Copied 0 files'" grep -q 'Copied 0 files' <<<"$LAST_OUT"
  assert_cmd "counts: no partial opencode.jsonc left" test ! -e "$home/.config/opencode/opencode.jsonc"
  rm -rf "$fx" "$home"

  # 4b: successful run -> reported count equals actual file count.
  fx="$(make_fixture)"
  home="$(mktemp -d)"
  run_script "$fx" "$home"
  reported="$(echo "$LAST_OUT" | grep 'from ./skills' | sed 's/Copied \([0-9]*\).*/\1/')"
  actual="$(find "$home/.agents/skills" -type f | wc -l)"
  assert_cmd "counts: skills reported == actual ($reported vs $actual)" test "$reported" -eq "$actual"
  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 5 — Atomic / rollback: destination returns to initial state on failure.
# ---------------------------------------------------------------------------
test_atomic_rollback() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"

  # Pre-seed skills with a marker file (initial state).
  mkdir -p "$home/.agents/skills"
  echo "marker" > "$home/.agents/skills/MARKER.txt"
  # Corrupt the agents source so the LATER target fails verification.
  rm -rf "$fx/opencode_agentic"; mkdir -p "$fx/opencode_agentic"

  run_script "$fx" "$home"
  assert_cmd "atomic: failure -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "atomic: marker restored in skills" test -f "$home/.agents/skills/MARKER.txt"
  assert_cmd "atomic: no partial opencode.jsonc" test ! -e "$home/.config/opencode/opencode.jsonc"
  assert_cmd "atomic: agents dir removed (was absent initially)" test ! -e "$home/.config/opencode/agents"
  assert_cmd "atomic: no snapshot dirs left" test "$(snapshot_left_count)" -eq 0

  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 6 — --dry-run: exit 0, prints mappings, writes/snapshots nothing.
# ---------------------------------------------------------------------------
test_dry_run() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"

  for variant in "" pi; do
    run_script "$fx" "$home" --dry-run $variant
    assert_cmd "dry-run '$variant': exit 0" test "$LAST_RC" -eq 0
    assert_cmd "dry-run '$variant': prints mappings" grep -q 'would copy' <<<"$LAST_OUT"
  done

  # Project dry-run too.
  local proj
  proj="$(mktemp -d)"
  run_script "$fx" "$home" --dry-run --project "$proj"
  assert_cmd "dry-run project: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "dry-run project: prints mappings" grep -q 'would copy' <<<"$LAST_OUT"
  rm -rf "$proj"

  # No writes happened and no snapshot dir remains.
  assert_cmd "dry-run: no skills dir created" test ! -e "$home/.agents/skills"
  assert_cmd "dry-run: no snapshot dirs left" test "$(snapshot_left_count)" -eq 0

  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 7 — Project target: correct destinations per variant; skills always.
# ---------------------------------------------------------------------------
test_project_target() {
  local fx proj

  # default (orchestrated tree + jsonc)
  fx="$(make_fixture)"; proj="$(mktemp -d)"
  run_script "$fx" "$proj" --project "$proj"
  assert_cmd "proj default: skills" test -n "$(find "$proj/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "proj default: opencode.jsonc" test -s "$proj/.opencode/opencode.jsonc"
  assert_cmd "proj default: agents" test -n "$(find "$proj/.opencode/agents" -type f 2>/dev/null)"
  assert_cmd "proj default: agents is the orchestrated tree (orchestrator.md present)" test -f "$proj/.opencode/agents/orchestrator.md"
  rm -rf "$fx" "$proj"

  # pi (skills + .pi only; NO opencode.jsonc)
  fx="$(make_fixture)"; proj="$(mktemp -d)"
  run_script "$fx" "$proj" --project "$proj" pi
  assert_cmd "proj pi: skills" test -n "$(find "$proj/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "proj pi: .pi dir" test -n "$(find "$proj/.pi" -type f 2>/dev/null)"
  assert_cmd "proj pi: NO opencode.jsonc" test ! -e "$proj/.opencode/opencode.jsonc"
  rm -rf "$fx" "$proj"
}

# ---------------------------------------------------------------------------
# Test 8 — Concurrency: two simultaneous runs with different projects.
# ---------------------------------------------------------------------------
test_concurrency() {
  local fx p1 p2 h1 h2 pid1 pid2 rc1 rc2
  fx="$(make_fixture)"
  p1="$(mktemp -d)"; p2="$(mktemp -d)"
  h1="$(mktemp -d)"; h2="$(mktemp -d)"

  ( cd "$fx" && HOME="$h1" bash "./deployAgentSystem.sh" --project "$p1" ) &
  pid1=$!
  ( cd "$fx" && HOME="$h2" bash "./deployAgentSystem.sh" --project "$p2" ) &
  pid2=$!

  wait "$pid1"; rc1=$?
  wait "$pid2"; rc2=$?

  assert_cmd "concurrency: run1 success" test "$rc1" -eq 0
  assert_cmd "concurrency: run2 success" test "$rc2" -eq 0
  assert_cmd "concurrency: p1 populated" test -n "$(find "$p1/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "concurrency: p2 populated" test -n "$(find "$p2/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "concurrency: no snapshot dirs left" test "$(snapshot_left_count)" -eq 0

  rm -rf "$fx" "$p1" "$p2" "$h1" "$h2"
}

# ---------------------------------------------------------------------------
# Test 9 — --help / -h prints usage to stdout and exits 0 (short-circuits
# before any validation or deploy, and may appear alongside other flags).
# ---------------------------------------------------------------------------
test_help() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"

  run_script "$fx" "$home" --help
  assert_cmd "help: --help exits 0" test "$LAST_RC" -eq 0
  assert_cmd "help: --help prints Usage:" grep -q '^Usage: deployAgentSystem.sh' <<<"$LAST_OUT"
  assert_cmd "help: --help writes nothing to stderr" test -z "$LAST_ERR"

  run_script "$fx" "$home" -h
  assert_cmd "help: -h exits 0" test "$LAST_RC" -eq 0
  assert_cmd "help: -h prints Usage:" grep -q '^Usage: deployAgentSystem.sh' <<<"$LAST_OUT"
  # The former 'agentic' variant token is retired: help must not name it as a
  # standalone token (the opencode_agentic tree name is not the token).
  assert_cmd "help: no standalone 'agentic' variant token" \
    test "$(grep -cE '(^|[^_a-zA-Z])agentic([^a-zA-Z]|$)' <<<"$LAST_OUT")" -eq 0

  # Short-circuits before validation: a bad --project after --help must NOT error.
  run_script "$fx" "$home" --help --project /nonexistent-dir
  assert_cmd "help: --help short-circuits before --project validation" test "$LAST_RC" -eq 0

  # Regression (FIX 1): --help wins regardless of position, even AFTER an
  # invalid arg — the pre-scan short-circuits before any validation.
  run_script "$fx" "$home" --project /nonexistent-dir --help
  assert_cmd "help: invalid arg before --help still exits 0" test "$LAST_RC" -eq 0
  assert_cmd "help: invalid arg before --help prints Usage:" grep -q '^Usage: deployAgentSystem.sh' <<<"$LAST_OUT"

  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
main() {
  test_core_bugfix
  test_strict_mode
  test_arg_validation
  test_truthful_counts
  test_atomic_rollback
  test_dry_run
  test_project_target
  test_concurrency
  test_help

  echo
  echo "==== SUMMARY: $PASS passed, $FAIL failed ===="
  if [[ "$FAIL" -ne 0 ]]; then
    exit 1
  fi
  exit 0
}

main "$@"
