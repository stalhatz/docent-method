#!/usr/bin/env bash
# Integration test harness for deployAgentSystem.sh (spec CQ01, re-scoped by CQ06
# and CQ07 and re-scoped again by CQ08 to the two deployable tracks: the default
# orchestrated OpenCode V2 install and `pi`).
# AG06 extends this harness: the pi track keeps its declared gap (no QA role) and
# the narrow verifier command grant ships only with the orchestrated QA role.
# AG09 extends this harness: the deployed qa.md keeps the qa-restore cleanup
# capability, while the meta-side qa-restore helper binary itself never ships
# into a managed project.
# AG11 extends this harness: the deployed V2 qa.md carries native V2 permissions
# with both tool allows and no shell helper grant, the deployed configuration
# registers the QA tools plugin and denies both actions globally, the plugin
# lands at the runtime's plugin destination, and pi gains no plugin.
# AG12 re-scope (positive shipping boundary): the installed-config assertions are
# variant-neutral. The verifier's provisioned shell deny-list floor never ships;
# a `qa_verifier` rule is permitted only as the exact typed-tool global deny, and
# the QA-tools plugin is present iff registered at the installed destination.
# UC01 extends this harness: the default OpenCode install carries exactly one
# read/fetch-only `researcher.md` with its pinned grants, while the pi package
# carries no researcher prompt or persona row, and no `logs/` directory is ever
# deployed.
# Sets up sandboxed HOME / project dirs and asserts the required behaviors.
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
  cp -r "$REPO/opencode_v2" "$fx/opencode_v2"
  cp "$REPO/opencode_v2.jsonc" "$fx/opencode_v2.jsonc"
  cp -r "$REPO/opencode_v2_plugin" "$fx/opencode_v2_plugin"
  cp -r "$REPO/pi" "$fx/pi"

  # CQ08: default-install source-selection proof. The fixture marks its own V2
  # copies. Both sentinels mutate existing files in the fixture copies only (no
  # extra file, no changed file counts), so the shipped repository stays
  # marker-free. A trailing `//` line is valid JSONC and a trailing HTML comment
  # is inert markdown; both are greppable. Injected at fixture-build time, so the
  # proof survives the follow-up V2-native conversion.
  { cat "$REPO/opencode_v2.jsonc"; printf '\n// fixture-sentinel: opencode-v2-config\n'; } > "$fx/opencode_v2.jsonc"
  printf '\n<!-- fixture-sentinel: opencode-v2-tree -->\n' >> "$fx/opencode_v2/tester.md"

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
# Test 1 — Core: the default no-argument install is the V2 tree, configuration
# (installed under the conventional OpenCode name), plugin and skills.
# ---------------------------------------------------------------------------
test_core_bugfix() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"
  run_script "$fx" "$home"
  assert_cmd "core: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "core: opencode.jsonc deployed (non-empty)" test -s "$home/.config/opencode/opencode.jsonc"
  assert_cmd "core: installed config is the V2 source (sentinel)" \
    grep -q 'fixture-sentinel: opencode-v2-config' "$home/.config/opencode/opencode.jsonc"
  assert_cmd "core: source basename never lands" test ! -e "$home/.config/opencode/opencode_v2.jsonc"
  assert_cmd "core: skills populated" test -n "$(find "$home/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "core: agents populated" test -n "$(find "$home/.config/opencode/agents" -type f 2>/dev/null)"
  assert_cmd "core: agents is the V2 tree (sentinel)" \
    bash -c "grep -rq 'fixture-sentinel: opencode-v2-tree' \"$home/.config/opencode/agents\""
  assert_cmd "core: orchestrated tree (orchestrator.md present)" test -f "$home/.config/opencode/agents/orchestrator.md"
  assert_cmd "core: tester.md deployed" test -f "$home/.config/opencode/agents/tester.md"
  assert_cmd "core: qa.md deployed" test -f "$home/.config/opencode/agents/qa.md"
  # AG11: the V2 qa prompt converts all-or-nothing to native V2 permissions —
  # both tool allows, no shell grant for either helper, and no first-track field
  # left behind to be silently ignored.
  assert_cmd "core: deployed qa.md carries native V2 permissions" \
    grep -qx 'permissions:' "$home/.config/opencode/agents/qa.md"
  assert_cmd "core: deployed qa.md carries the qa_verifier tool allow" \
    grep -qx '  - action: qa_verifier' "$home/.config/opencode/agents/qa.md"
  assert_cmd "core: deployed qa.md carries the qa_restore tool allow" \
    grep -qx '  - action: qa_restore' "$home/.config/opencode/agents/qa.md"
  assert_cmd "core: deployed qa.md keeps shell deny-all with no helper grant" \
    bash -c "grep -qx '  - action: shell' \"$home/.config/opencode/agents/qa.md\" && ! grep -qF 'qa-verifier *' \"$home/.config/opencode/agents/qa.md\" && ! grep -qF 'qa-restore *' \"$home/.config/opencode/agents/qa.md\""
  assert_cmd "core: deployed qa.md keeps no first-track field" \
    bash -c "! grep -qE '^[[:space:]]*permission:' \"$home/.config/opencode/agents/qa.md\" && ! grep -qF 'temperature' \"$home/.config/opencode/agents/qa.md\""
  assert_cmd "core: deployed qa.md carries the minimal QA-session line" \
    grep -qF 'this is a QA session' "$home/.config/opencode/agents/qa.md"
  # AG12: the verifier's shell deny-list floor stays in its own provisioning;
  # the exact typed-tool global deny is a shipped runtime permission rule.
  assert_cmd "core: installed config carries no verifier shell deny-list floor" \
    bash -c "! grep -qE '\"(rm|mv|cp|tee|sed -i|git commit|git push|git tag) \\*\": \"deny\"' \"$home/.config/opencode/opencode.jsonc\" && ! grep -qE '\"approvals\"|approvals\\.deny' \"$home/.config/opencode/opencode.jsonc\""
  assert_cmd "core: any qa_verifier rule is the exact typed-tool global deny" \
    bash -c "! grep -F 'qa_verifier' \"$home/.config/opencode/opencode.jsonc\" | grep -vF '\"action\": \"qa_verifier\", \"resource\": \"*\", \"effect\": \"deny\"' | grep -q ."
  # AG12: the plugin is present iff registered at the installed destination.
  assert_cmd "core: QA tools plugin present iff registered at the installed destination" \
    bash -c "if test -f '$home/.config/opencode/plugins/qa-tools/tools.js'; then grep -qF '\"plugins\": [\"./plugins/qa-tools\"]' '$home/.config/opencode/opencode.jsonc'; else ! grep -qF 'qa-tools' '$home/.config/opencode/opencode.jsonc'; fi"
  assert_cmd "core: no qa-restore helper binary deployed" \
    bash -c "! find '$home' -type f -name 'qa-restore' 2>/dev/null | grep -q ."
  # AG11: the QA tools plugin is part of the default install, at the runtime's
  # plugin destination and kept out of the agents directory.
  assert_cmd "core: plugin lands at the runtime's plugin destination" \
    test -f "$home/.config/opencode/plugins/qa-tools/tools.js"
  assert_cmd "core: plugin package declares qa-tools" \
    grep -qF '"name": "qa-tools"' "$home/.config/opencode/plugins/qa-tools/package.json"
  assert_cmd "core: plugin file kept out of the agents directory" \
    test ! -e "$home/.config/opencode/agents/tools.js"
  assert_cmd "core: deployed config registers the QA tools plugin" \
    grep -qF '"plugins": ["./plugins/qa-tools"]' "$home/.config/opencode/opencode.jsonc"
  assert_cmd "core: deployed config denies qa_verifier globally" \
    grep -qF '"action": "qa_verifier", "resource": "*", "effect": "deny"' "$home/.config/opencode/opencode.jsonc"
  assert_cmd "core: deployed config denies qa_restore globally" \
    grep -qF '"action": "qa_restore", "resource": "*", "effect": "deny"' "$home/.config/opencode/opencode.jsonc"
  assert_cmd "core: deployed config carries no verifier profile" \
    bash -c "! grep -qF 'profile' \"$home/.config/opencode/opencode.jsonc\""
  assert_cmd "core: deployed config carries no verifier-side floor globs" \
    bash -c "! grep -qE '\"(rm|mv|cp|tee|sed -i|git commit|git push|git tag) \\*\": \"deny\"' \"$home/.config/opencode/opencode.jsonc\""
  # Mirror proof: the deployed config carries no private harness name or repo path.
  assert_cmd "core: no private harness name or repo path in the deployed config" \
    bash -c "! grep -qiE 'hermes|/home/stalhatz' \"$home/.config/opencode/opencode.jsonc\""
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

  # The retired variant tokens are all rejected before any write.
  run_script "$fx" "$home" agentic
  assert_cmd "arg: former 'agentic' token -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: former 'agentic' token -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script "$fx" "$home" v2
  assert_cmd "arg: former 'v2' token -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: former 'v2' token -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script "$fx" "$home" opencode_v2
  assert_cmd "arg: 'opencode_v2' tree name -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: 'opencode_v2' tree name -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script "$fx" "$home" --dry-run agentic
  assert_cmd "arg: rejected 'agentic' with --dry-run -> non-zero" test "$LAST_RC" -ne 0
  run_script "$fx" "$home" --dry-run v2
  assert_cmd "arg: rejected 'v2' with --dry-run -> non-zero" test "$LAST_RC" -ne 0
  run_script "$fx" "$home" --dry-run opencode_v2
  assert_cmd "arg: rejected 'opencode_v2' with --dry-run -> non-zero" test "$LAST_RC" -ne 0

  # None of the rejected invocations wrote anything.
  assert_cmd "arg: rejected tokens wrote no OpenCode config" test ! -e "$home/.config/opencode"
  assert_cmd "arg: rejected tokens wrote no skills" test ! -e "$home/.agents"

  # A valid --project run succeeds.
  run_script "$fx" "$home" --project "$proj"
  assert_cmd "arg: valid --project -> zero" test "$LAST_RC" -eq 0

  # No argument is the V2 default install.
  run_script "$fx" "$home"
  assert_cmd "arg: no argument -> V2 default install zero" test "$LAST_RC" -eq 0
  assert_cmd "arg: no argument installs the V2 agents tree" test -f "$home/.config/opencode/agents/orchestrator.md"

  # Two variant tokens are still rejected by the single-variant guard.
  run_script "$fx" "$home" pi pi
  assert_cmd "arg: two variants -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: two variants -> 'only one variant' msg" grep -q 'only one variant' <<<"$LAST_ERR"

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

  # 4b: successful default run -> reported counts equal actual file counts for
  # skills, the V2 tree, and the plugin target.
  fx="$(make_fixture)"
  home="$(mktemp -d)"
  run_script "$fx" "$home"
  reported="$(echo "$LAST_OUT" | grep 'from ./skills' | sed 's/Copied \([0-9]*\).*/\1/')"
  actual="$(find "$home/.agents/skills" -type f | wc -l)"
  assert_cmd "counts: skills reported == actual ($reported vs $actual)" test "$reported" -eq "$actual"
  reported="$(echo "$LAST_OUT" | grep 'from ./opencode_v2 ' | sed 's/Copied \([0-9]*\).*/\1/')"
  actual="$(find "$home/.config/opencode/agents" -type f | wc -l)"
  assert_cmd "counts: V2 tree reported == actual ($reported vs $actual)" test "$reported" -eq "$actual"
  assert_cmd "counts: V2 tree reported non-zero" test "$reported" -gt 0
  reported="$(echo "$LAST_OUT" | grep 'from ./opencode_v2_plugin ' | sed 's/Copied \([0-9]*\).*/\1/')"
  actual="$(find "$home/.config/opencode/plugins/qa-tools" -type f | wc -l)"
  assert_cmd "counts: plugin reported == actual ($reported vs $actual)" test "$reported" -eq "$actual"
  assert_cmd "counts: plugin reported non-zero" test "$reported" -gt 0
  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 5 — Atomic / rollback: destination returns to initial state on failure.
# The V2 agents tree is the target after the config, so its failure must roll
# back the config already written and restore the preseeded skills marker.
# ---------------------------------------------------------------------------
test_atomic_rollback() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"

  # Pre-seed skills with a marker file (initial state).
  mkdir -p "$home/.agents/skills"
  echo "marker" > "$home/.agents/skills/MARKER.txt"
  # Corrupt the V2 agents source so the LATER target fails verification.
  rm -rf "$fx/opencode_v2"; mkdir -p "$fx/opencode_v2"

  run_script "$fx" "$home"
  assert_cmd "atomic: failure -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "atomic: marker restored in skills" test -f "$home/.agents/skills/MARKER.txt"
  assert_cmd "atomic: earlier config write rolled back" test ! -e "$home/.config/opencode/opencode.jsonc"
  assert_cmd "atomic: agents dir removed (was absent initially)" test ! -e "$home/.config/opencode/agents"
  assert_cmd "atomic: no snapshot dirs left" test "$(snapshot_left_count)" -eq 0

  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 5b — Atomic / rollback for the plugin target (AG11): the plugin is the
# last target, so its failure must roll back the configuration and the agent
# tree already written and leave no snapshot directory behind.
# ---------------------------------------------------------------------------
test_atomic_rollback_plugin() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"

  # Pre-seed skills with a marker file (initial state).
  mkdir -p "$home/.agents/skills"
  echo "marker" > "$home/.agents/skills/MARKER.txt"
  # Corrupt the plugin source so the LAST target fails verification.
  rm -rf "$fx/opencode_v2_plugin"; mkdir -p "$fx/opencode_v2_plugin"

  run_script "$fx" "$home"
  assert_cmd "atomic plugin: failure -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "atomic plugin: reports 'Copied 0 files'" grep -q 'Copied 0 files' <<<"$LAST_OUT"
  assert_cmd "atomic plugin: marker restored in skills" test -f "$home/.agents/skills/MARKER.txt"
  assert_cmd "atomic plugin: earlier config write rolled back" test ! -e "$home/.config/opencode/opencode.jsonc"
  assert_cmd "atomic plugin: earlier agents write rolled back" test ! -e "$home/.config/opencode/agents"
  assert_cmd "atomic plugin: plugin destination absent (was absent initially)" \
    test ! -e "$home/.config/opencode/plugins/qa-tools"
  assert_cmd "atomic plugin: no snapshot dirs left" test "$(snapshot_left_count)" -eq 0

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

  # Default dry-run specifics: selected variant, the V2 rows, and the installed name.
  run_script "$fx" "$home" --dry-run
  assert_cmd "dry-run default: prints variant=default" grep -q 'variant=default' <<<"$LAST_OUT"
  assert_cmd "dry-run default: V2 configuration source row" grep -q './opencode_v2.jsonc' <<<"$LAST_OUT"
  assert_cmd "dry-run default: V2 tree row" grep -q './opencode_v2 ->' <<<"$LAST_OUT"
  assert_cmd "dry-run default: configuration lands as opencode.jsonc (kind=file)" \
    grep -q 'opencode.jsonc (kind=file)' <<<"$LAST_OUT"
  assert_cmd "dry-run default: plugin source row" grep -q './opencode_v2_plugin ->' <<<"$LAST_OUT"
  assert_cmd "dry-run default: plugin lands at the plugin destination (kind=dir)" \
    grep -q 'opencode/plugins/qa-tools (kind=dir)' <<<"$LAST_OUT"

  # pi plans no configuration and no plugin row.
  run_script "$fx" "$home" --dry-run pi
  assert_cmd "dry-run pi: no plugin row" bash -c '! grep -q "opencode_v2_plugin" <<<"$1"' _ "$LAST_OUT"
  assert_cmd "dry-run pi: no configuration row" bash -c '! grep -q "opencode_v2.jsonc" <<<"$1"' _ "$LAST_OUT"

  # Project dry-run in both shapes.
  local proj
  proj="$(mktemp -d)"
  run_script "$fx" "$home" --dry-run --project "$proj"
  assert_cmd "dry-run project: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "dry-run project: prints mappings" grep -q 'would copy' <<<"$LAST_OUT"
  assert_cmd "dry-run project: project agents destination" grep -q "$proj/.opencode/agents" <<<"$LAST_OUT"
  assert_cmd "dry-run project: project configuration destination" grep -q "$proj/.opencode/opencode.jsonc" <<<"$LAST_OUT"
  assert_cmd "dry-run project: project plugin destination" grep -q "$proj/.opencode/plugins/qa-tools" <<<"$LAST_OUT"
  assert_cmd "dry-run project: wrote nothing into the project" test ! -e "$proj/.opencode"

  run_script "$fx" "$home" --dry-run --project "$proj" pi
  assert_cmd "dry-run pi project: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "dry-run pi project: .pi destination" grep -q "$proj/.pi" <<<"$LAST_OUT"
  assert_cmd "dry-run pi project: no OpenCode config destination" bash -c '! grep -q ".opencode/opencode.jsonc" <<<"$1"' _ "$LAST_OUT"
  assert_cmd "dry-run pi project: wrote nothing into the project" test ! -e "$proj/.opencode"
  assert_cmd "dry-run pi project: wrote no .pi dir" test ! -e "$proj/.pi"
  rm -rf "$proj"

  # No writes happened and no snapshot dir remains.
  assert_cmd "dry-run: no skills dir created" test ! -e "$home/.agents/skills"
  assert_cmd "dry-run: no opencode config created" test ! -e "$home/.config/opencode/opencode.jsonc"
  assert_cmd "dry-run: no agents dir created" test ! -e "$home/.config/opencode/agents"
  assert_cmd "dry-run: no snapshot dirs left" test "$(snapshot_left_count)" -eq 0

  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 7 — Project target: correct destinations per track; skills always.
# ---------------------------------------------------------------------------
test_project_target() {
  local fx proj

  # default (V2 tree + config + plugin)
  fx="$(make_fixture)"; proj="$(mktemp -d)"
  run_script "$fx" "$proj" --project "$proj"
  assert_cmd "proj default: skills" test -n "$(find "$proj/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "proj default: opencode.jsonc" test -s "$proj/.opencode/opencode.jsonc"
  assert_cmd "proj default: installed config is the V2 source (sentinel)" \
    grep -q 'fixture-sentinel: opencode-v2-config' "$proj/.opencode/opencode.jsonc"
  assert_cmd "proj default: agents populated" test -n "$(find "$proj/.opencode/agents" -type f 2>/dev/null)"
  assert_cmd "proj default: agents is the V2 tree (sentinel)" \
    bash -c "grep -rq 'fixture-sentinel: opencode-v2-tree' \"$proj/.opencode/agents\""
  assert_cmd "proj default: tester.md present" test -f "$proj/.opencode/agents/tester.md"
  assert_cmd "proj default: plugin present at the project plugin destination" \
    test -f "$proj/.opencode/plugins/qa-tools/tools.js"
  assert_cmd "proj default: source basename never lands" test ! -e "$proj/.opencode/opencode_v2.jsonc"
  rm -rf "$fx" "$proj"

  # pi (skills + .pi only; NO opencode.jsonc)
  fx="$(make_fixture)"; proj="$(mktemp -d)"
  run_script "$fx" "$proj" --project "$proj" pi
  assert_cmd "proj pi: skills" test -n "$(find "$proj/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "proj pi: .pi dir" test -n "$(find "$proj/.pi" -type f 2>/dev/null)"
  assert_cmd "proj pi: NO opencode.jsonc" test ! -e "$proj/.opencode/opencode.jsonc"
  assert_cmd "proj pi: NO qa.md (declared gap)" test ! -e "$proj/.pi/prompts/qa.md"
  rm -rf "$fx" "$proj"
}

# ---------------------------------------------------------------------------
# Test 7b — Copy, not purge: a repeated default install leaves a file unique to
# a previous install in place, the selected variant occupies the shared paths,
# and pi writes no OpenCode configuration.
# ---------------------------------------------------------------------------
test_replacement_not_coexistence() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"

  run_script "$fx" "$home"
  assert_cmd "copy: first default run exit 0" test "$LAST_RC" -eq 0
  assert_cmd "copy: V2 config occupies the shared path" \
    grep -q 'fixture-sentinel: opencode-v2-config' "$home/.config/opencode/opencode.jsonc"

  # A file neither the variant nor the script ships.
  echo "unique to a previous install" > "$home/.config/opencode/agents/MARKER.txt"

  run_script "$fx" "$home"
  assert_cmd "copy: repeated default run exit 0" test "$LAST_RC" -eq 0
  assert_cmd "copy: V2 config still occupies the shared path" \
    grep -q 'fixture-sentinel: opencode-v2-config' "$home/.config/opencode/opencode.jsonc"
  assert_cmd "copy: agents still the V2 tree (sentinel)" \
    bash -c "grep -rq 'fixture-sentinel: opencode-v2-tree' \"$home/.config/opencode/agents\""
  assert_cmd "copy: non-shipped marker survives (copy does not delete)" \
    test -f "$home/.config/opencode/agents/MARKER.txt"
  assert_cmd "copy: skills still populated" test -n "$(find "$home/.agents/skills" -type f 2>/dev/null)"
  assert_cmd "copy: source basename never lands" test ! -e "$home/.config/opencode/opencode_v2.jsonc"
  rm -rf "$fx" "$home"

  # pi writes no OpenCode configuration at all.
  local fxp homep
  fxp="$(make_fixture)"
  homep="$(mktemp -d)"
  run_script "$fxp" "$homep" pi
  assert_cmd "copy pi: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "copy pi: .pi populated" test -n "$(find "$homep/.pi" -type f 2>/dev/null)"
  assert_cmd "copy pi: no OpenCode configuration written" test ! -e "$homep/.config/opencode"
  rm -rf "$fxp" "$homep"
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
  # standalone token (a tree name that contains the substring is not the token).
  assert_cmd "help: no standalone 'agentic' variant token" \
    test "$(grep -cE '(^|[^_a-zA-Z])agentic([^a-zA-Z]|$)' <<<"$LAST_OUT")" -eq 0

  # CQ08: help names only the V2 default and pi.
  assert_cmd "help: usage line names pi only" grep -qF '[pi]' <<<"$LAST_OUT"
  assert_cmd "help: usage line carries no v2 token" bash -c '! grep -qF "v2|pi" <<<"$1"' _ "$LAST_OUT"
  assert_cmd "help: names the default install" grep -q 'default)' <<<"$LAST_OUT"
  assert_cmd "help: names the pi track" grep -q '^    pi ' <<<"$LAST_OUT"
  assert_cmd "help: no v2 track row" bash -c '! grep -qE "^    v2 " <<<"$1"' _ "$LAST_OUT"
  assert_cmd "help: names the OpenCode configuration source" grep -q 'opencode_v2.jsonc' <<<"$LAST_OUT"
  assert_cmd "help: states the config installs as opencode.jsonc" grep -q 'opencode.jsonc' <<<"$LAST_OUT"
  assert_cmd "help: pi receives no OpenCode configuration" grep -q 'no OpenCode configuration' <<<"$LAST_OUT"
  assert_cmd "help: names the QA tools plugin for the default track" grep -q 'QA tools' <<<"$LAST_OUT"
  assert_cmd "help: names the plugin source (opencode_v2_plugin)" grep -q 'opencode_v2_plugin' <<<"$LAST_OUT"
  assert_cmd "help: no permanence claim" test "$(grep -ci 'permanent' <<<"$LAST_OUT")" -eq 0
  assert_cmd "help: no parity claim" test "$(grep -ci 'parity' <<<"$LAST_OUT")" -eq 0
  assert_cmd "help: no transitory wording" test "$(grep -ci 'transitory' <<<"$LAST_OUT")" -eq 0
  assert_cmd "help: no trial wording" test "$(grep -ci 'trial' <<<"$LAST_OUT")" -eq 0
  assert_cmd "help: no V1-default claim" test "$(grep -c 'V1 remains the default' <<<"$LAST_OUT")" -eq 0
  assert_cmd "help: no follow-up wording" test "$(grep -ci 'follow-up' <<<"$LAST_OUT")" -eq 0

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
# Test 10 — AG06 shipping: the pi track keeps the declared gap; the narrow
# verifier command grant ships only with the orchestrated QA role and no
# verifier-side floor ships anywhere.
# ---------------------------------------------------------------------------
test_ag06_shipping() {
  local fx home
  fx="$(make_fixture)"
  home="$(mktemp -d)"
  run_script "$fx" "$home" pi
  assert_cmd "ag06 pi: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "ag06 pi: no qa.md in the pi tree" test ! -e "$home/.pi/prompts/qa.md"
  assert_cmd "ag06 pi: no qa_verifier profile anywhere in the pi home" \
    bash -c "! grep -rq 'qa_verifier' \"$home/.pi\" 2>/dev/null"
  assert_cmd "ag06 pi: no qa_verifier profile in a pi config (none deployed)" \
    bash -c "! grep -rq 'qa_verifier' \"$home/.config/opencode\" 2>/dev/null"
  assert_cmd "ag06 pi: human-run step-12 line still present verbatim" \
    grep -qxF '12. The user should then be able to run an interactive E2E test in order to QA' "$home/.pi/prompts/orchestrator.md"
  assert_cmd "ag11 pi: no QA tools plugin in the pi install" \
    test ! -e "$home/.config/opencode/plugins"
  assert_cmd "ag11 pi: no plugin source anywhere in the pi home" \
    bash -c "! grep -rlq 'qa_verifier' \"$home/.pi\" 2>/dev/null"
  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
# Test 11 — UC01 shipping: the default OpenCode install carries exactly one
# read/fetch-only researcher prompt; the pi package carries none; no logs/
# directory is deployed anywhere.
# ---------------------------------------------------------------------------
test_uc01_researcher_shipping() {
  local fx home r
  fx="$(make_fixture)"
  home="$(mktemp -d)"
  run_script "$fx" "$home"
  assert_cmd "uc01: exit 0" test "$LAST_RC" -eq 0
  r="$home/.config/opencode/agents/researcher.md"
  assert_cmd "uc01: researcher.md deployed in the default install" test -f "$r"
  assert_cmd "uc01: exactly one researcher.md in the default destination" \
    test "$(find "$home/.config/opencode/agents" -name researcher.md | wc -l)" -eq 1
  assert_cmd "uc01: researcher is a subagent" grep -qxF 'mode: subagent' "$r"
  assert_cmd "uc01: researcher read grant" grep -qxF '  read: allow' "$r"
  assert_cmd "uc01: researcher glob grant" grep -qxF '  glob: allow' "$r"
  assert_cmd "uc01: researcher grep grant" grep -qxF '  grep: allow' "$r"
  assert_cmd "uc01: researcher webfetch grant" grep -qxF '  webfetch: allow' "$r"
  assert_cmd "uc01: researcher websearch deny" grep -qxF '  websearch: deny' "$r"
  assert_cmd "uc01: researcher denies write, edit and bash wholesale" \
    test "$(grep -cxF '    "*": deny' "$r")" -eq 3
  assert_cmd "uc01: researcher carries no task grant" \
    bash -c "! grep -qE '^  task:' \"$r\""
  assert_cmd "uc01: researcher carries no logs path allowance" \
    bash -c "! sed -n '2,/^---\$/p' \"$r\" | grep -qF 'logs/'"
  assert_cmd "uc01: no logs directory deployed" \
    bash -c "! find \"$home\" -type d -name logs 2>/dev/null | grep -q ."
  # Deployment proof: the researcher arrives through the whole-tree V2 target,
  # with no separate file target and no count change.
  assert_cmd "uc01: script targets the V2 tree" grep -q './opencode_v2 "' "$SCRIPT"
  assert_cmd "uc01: script adds no separate researcher target" \
    bash -c "! grep -qE 'add_target[^\"]*researcher' \"$SCRIPT\""
  rm -rf "$fx" "$home"

  fx="$(make_fixture)"
  home="$(mktemp -d)"
  run_script "$fx" "$home" pi
  assert_cmd "uc01 pi: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "uc01 pi: no researcher.md in the pi install" \
    bash -c "! find \"$home\" -name researcher.md 2>/dev/null | grep -q ."
  assert_cmd "uc01 pi: no researcher persona row in the pi extension" \
    bash -c "! grep -qE '^  researcher:' \"$fx/pi/extensions/persona-permissions.ts\""
  rm -rf "$fx" "$home"
}

# ---------------------------------------------------------------------------
main() {
  test_core_bugfix
  test_strict_mode
  test_arg_validation
  test_truthful_counts
  test_atomic_rollback
  test_atomic_rollback_plugin
  test_dry_run
  test_project_target
  test_replacement_not_coexistence
  test_concurrency
  test_help
  test_ag06_shipping
  test_uc01_researcher_shipping

  echo
  echo "==== SUMMARY: $PASS passed, $FAIL failed ===="
  if [[ "$FAIL" -ne 0 ]]; then
    exit 1
  fi
  exit 0
}

main "$@"
