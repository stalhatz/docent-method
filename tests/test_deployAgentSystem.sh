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
# CQ08a extends this harness (QA1-QA11): activation legs drive the script through
# a PATH-shadowed stub `opencode` (version/count/reload modes, every call logged
# with order markers), fake XDG service registrations in throwaway homes, a real
# loopback listener stub for the reachability probe, a script(1) PTY driver for
# the confirmation gate, and a shadowed-`timeout` bound leg. Legacy legs migrate
# to --no-reload via run_script; exact-argv legs use run_script_raw. The shipped
# script carries no seam (statically asserted below); no leg contacts the real
# service (stub logs prove seam use, and XDG_STATE_HOME is pinned per leg).
# CQ08a WP0 evidence (2026-12-11, read-only, values redacted): installed CLI is
# `opencode v2.4.5`; `opencode reload --help` shows "Reload configuration",
# `opencode reload [flags]`, global flags incl. --standalone/--server (bare form
# shipped; no --server flag needed); `opencode api --help` shows method+path form.
# Live registration fields are id/password/pid/url/version (password never read
# or recorded), service version 2.5.1 beside CLI 2.4.5 (the skew path). The bare
# read-only count call `opencode api GET /api/session/active` succeeded against
# the already-running service with envelope {"data":{<session-id>:{"type":...}}}:
# total active sessions = number of keys in data (shape only recorded here).
# timeout is GNU coreutils 9.12; curl/script/python3 are on PATH. PTY spike: under
# `script -qec` the child stdin is a tty, `y` reads back, EOF reads empty/fail,
# and the child exit code propagates. Listener spike: live loopback -> HTTP 200,
# closed port -> http_code 000 with curl exit 7, slow listener -> 000 exit 28.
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

# Run the script from a fixture with a given HOME and args. CQ08a migration:
# XDG_STATE_HOME is pinned into the throwaway home for every leg (the real
# registration can never be read), and --no-reload is appended by default so
# legacy legs exercise the copy contract only and never contact a service.
run_script() {
  local fx="$1" home="$2"; shift 2
  local outfile errfile
  outfile="$(mktemp)"
  errfile="$(mktemp)"
  ( cd "$fx" && HOME="$home" XDG_STATE_HOME="$home/.local/state" bash "./deployAgentSystem.sh" "$@" --no-reload ) >"$outfile" 2>"$errfile"
  LAST_RC=$?
  LAST_OUT="$(cat "$outfile")"
  LAST_ERR="$(cat "$errfile")"
  rm -f "$outfile" "$errfile"
}

# Activation-leg controls (set/reset by CQ08a legs only).
RAW_PATH_PREFIX=""
RAW_PATH_OVERRIDE=""

# Run the script with exact args (help/dry-run/validation/activation legs).
# stdin is /dev/null (deterministic non-tty) unless the PTY runner is used.
run_script_raw() {
  local fx="$1" home="$2"; shift 2
  local outfile errfile pathval="$PATH"
  if [[ -n "${RAW_PATH_OVERRIDE:-}" ]]; then
    pathval="$RAW_PATH_OVERRIDE"
  elif [[ -n "${RAW_PATH_PREFIX:-}" ]]; then
    pathval="$RAW_PATH_PREFIX:$PATH"
  fi
  outfile="$(mktemp)"
  errfile="$(mktemp)"
  ( cd "$fx" && HOME="$home" XDG_STATE_HOME="$home/.local/state" PATH="$pathval" bash "./deployAgentSystem.sh" "$@" ) >"$outfile" 2>"$errfile" </dev/null
  LAST_RC=$?
  LAST_OUT="$(cat "$outfile")"
  LAST_ERR="$(cat "$errfile")"
  rm -f "$outfile" "$errfile"
}

# Run the script under a PTY (script(1) allocates the child's stdin tty) feeding
# one reply line; reply "__EOF__" feeds immediate end-of-input instead. PTY
# output merges stdout+stderr into LAST_OUT (LAST_ERR keeps script's own stderr).
run_script_pty() {
  local fx="$1" home="$2" reply="$3"; shift 3
  local outfile errfile pathval="$PATH" cmd_str a
  if [[ -n "${RAW_PATH_PREFIX:-}" ]]; then
    pathval="$RAW_PATH_PREFIX:$PATH"
  fi
  cmd_str="cd $(printf '%q' "$fx") && env HOME=$(printf '%q' "$home") XDG_STATE_HOME=$(printf '%q' "$home/.local/state") PATH=$(printf '%q' "$pathval") bash ./deployAgentSystem.sh"
  for a in "$@"; do
    cmd_str+=" $(printf '%q' "$a")"
  done
  outfile="$(mktemp)"
  errfile="$(mktemp)"
  if [[ "$reply" == "__EOF__" ]]; then
    script -qec "$cmd_str" /dev/null >"$outfile" 2>"$errfile" </dev/null
    LAST_RC=$?
  else
    printf '%s\n' "$reply" | script -qec "$cmd_str" /dev/null >"$outfile" 2>"$errfile"
    LAST_RC=$?
  fi
  LAST_OUT="$(cat "$outfile")"
  LAST_ERR="$(cat "$errfile")"
  rm -f "$outfile" "$errfile"
}

# ---------------------------------------------------------------------------
# CQ08a stub machinery: stub opencode (baked mode/count/version/log/marker),
# shadow timeout, fake registrations, loopback listeners, sentinel seeding.
# ---------------------------------------------------------------------------
STUB_DIR=""
STUB_LOG=""

# make_stub_opencode <dir> <mode> <count> <cli-version> <marker-file>
# Modes: ok | fail-once | fail-always | count-fail | count-garble | sleep.
make_stub_opencode() {
  local dir="$1" mode="$2" count="$3" ver="$4" marker="${5:-}"
  mkdir -p "$dir"
  STUB_DIR="$dir"
  STUB_LOG="$dir/opencode.log"
  : > "$STUB_LOG"
  {
    printf '#!/usr/bin/env bash\n'
    printf 'LOG=%q\n' "$STUB_LOG"
    printf 'MODE=%q\n' "$mode"
    printf 'COUNT=%q\n' "$count"
    printf 'VER=%q\n' "$ver"
    printf 'COUNTER=%q\n' "$dir/reload.count"
    printf 'MARKER=%q\n' "$marker"
    cat <<'STUBEOF'
case "${1:-}" in
  --version)
    echo "call: --version" >> "$LOG"
    echo "opencode v$VER"
    ;;
  api)
    echo "call: api $*" >> "$LOG"
    if [[ "$MODE" == "count-fail" ]]; then
      echo "stub count failure" >&2
      exit 1
    fi
    if [[ "$MODE" == "count-garble" ]]; then
      echo "not json at all"
      exit 0
    fi
    python3 -c 'import json,sys; n=int(sys.argv[1]); print(json.dumps({"data": {"s%d" % i: {"type": "session"} for i in range(n)}}))' "$COUNT"
    ;;
  reload)
    echo "call: reload pwd=$PWD" >> "$LOG"
    if [[ -n "$MARKER" && -e "$MARKER" ]]; then
      echo "order: after-copies" >> "$LOG"
    else
      echo "order: marker-absent" >> "$LOG"
    fi
    n=0
    if [[ -f "$COUNTER" ]]; then n="$(cat "$COUNTER")"; fi
    n=$((n + 1))
    echo "$n" > "$COUNTER"
    echo "reload#$n" >> "$LOG"
    case "$MODE" in
      fail-once)
        if [[ "$n" -eq 1 ]]; then exit 1; fi
        ;;
      fail-always)
        exit 1
        ;;
      sleep)
        sleep 10
        ;;
    esac
    ;;
  *)
    echo "call: unknown $*" >> "$LOG"
    exit 99
    ;;
esac
exit 0
STUBEOF
  } > "$dir/opencode"
  chmod +x "$dir/opencode"
}

# make_stub_timeout <dir>: logs argv, then applies a 2s bound to whatever the
# script asked to bound (the script's pinned argv is what the leg asserts).
make_stub_timeout() {
  local dir="$1"
  {
    printf '#!/usr/bin/env bash\n'
    printf 'echo "timeout:$*" >> %q\n' "$dir/timeout.log"
    cat <<'STUBEOF'
if [[ "${1:-}" == "-k" ]]; then shift 2; fi
shift
exec /usr/bin/timeout -k 5 2 "$@"
STUBEOF
  } > "$dir/timeout"
  chmod +x "$dir/timeout"
  : > "$dir/timeout.log"
}

stub_reload_count() {
  local log="$1" n=0
  if [[ -f "$log" ]]; then
    n="$(grep -c '^reload#' "$log" || true)"
  fi
  echo "$n"
}

stub_call_count() {
  local log="$1" n=0
  if [[ -f "$log" ]]; then
    n="$(grep -c '^call:' "$log" || true)"
  fi
  echo "$n"
}

write_registration() {
  local home="$1" url="$2" ver="$3"
  mkdir -p "$home/.local/state/opencode"
  printf '{"id":"fake-id","version":"%s","url":"%s","pid":12345,"password":"fake-password-never-read"}\n' \
    "$ver" "$url" > "$home/.local/state/opencode/service.json"
}

closed_port() {
  python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()'
}

LISTENER_PID=""
LISTENER_DIR=""
LISTENER_URL=""

start_listener() {
  local mode="${1:-fast}" i port
  LISTENER_DIR="$(mktemp -d)"
  cat > "$LISTENER_DIR/listener.py" <<'PYEOF'
import http.server, sys, time
port_file, mode = sys.argv[1], sys.argv[2]
class Fast(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200); self.end_headers(); self.wfile.write(b"ok")
    def log_message(self, *a):
        pass
class Slow(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        time.sleep(8)
        try:
            self.send_response(200); self.end_headers(); self.wfile.write(b"ok")
        except BrokenPipeError:
            pass
    def log_message(self, *a):
        pass
handler = Slow if mode == "slow" else Fast
srv = http.server.HTTPServer(("127.0.0.1", 0), handler)
with open(port_file, "w") as f:
    f.write(str(srv.server_address[1]))
srv.serve_forever()
PYEOF
  python3 "$LISTENER_DIR/listener.py" "$LISTENER_DIR/port" "$mode" >"$LISTENER_DIR/log" 2>&1 &
  LISTENER_PID=$!
  for i in $(seq 1 50); do
    if [[ -s "$LISTENER_DIR/port" ]]; then break; fi
    sleep 0.1
  done
  port="$(cat "$LISTENER_DIR/port")"
  LISTENER_URL="http://127.0.0.1:$port"
}

stop_listener() {
  if [[ -n "${LISTENER_PID:-}" ]]; then
    kill "$LISTENER_PID" 2>/dev/null
    wait "$LISTENER_PID" 2>/dev/null
    LISTENER_PID=""
  fi
  if [[ -n "${LISTENER_DIR:-}" && -d "${LISTENER_DIR:-}" ]]; then
    rm -rf "$LISTENER_DIR"
    LISTENER_DIR=""
  fi
}

# Seed previous-state sentinels the copy contract must restore/preserve.
seed_previous() {
  local home="$1"
  mkdir -p "$home/.config/opencode/agents" "$home/.agents/skills"
  printf 'previous-config\n' > "$home/.config/opencode/opencode.jsonc"
  printf 'previous-agent-sentinel\n' > "$home/.config/opencode/agents/SENTINEL.txt"
  printf 'previous-skill-sentinel\n' > "$home/.agents/skills/SENTINEL.txt"
}

assert_previous_intact() {
  local desc="$1" home="$2"
  assert_cmd "$desc: previous config intact" \
    grep -qxF 'previous-config' "$home/.config/opencode/opencode.jsonc"
  assert_cmd "$desc: previous agent sentinel intact" \
    grep -qxF 'previous-agent-sentinel' "$home/.config/opencode/agents/SENTINEL.txt"
  assert_cmd "$desc: previous skill sentinel intact" \
    grep -qxF 'previous-skill-sentinel' "$home/.agents/skills/SENTINEL.txt"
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

  run_script_raw "$fx" "$home" foobar
  assert_cmd "arg: unknown positional -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: unknown positional -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script_raw "$fx" "$home" --project /nonexistent_dir_xyz
  assert_cmd "arg: --project nonexistent -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: --project nonexistent -> stderr msg" grep -q 'existing directory' <<<"$LAST_ERR"

  proj="$(mktemp -d)"
  run_script_raw "$fx" "$home" --project "$proj" --badflag
  assert_cmd "arg: bad extra flag -> non-zero" test "$LAST_RC" -ne 0

  # The retired variant tokens are all rejected before any write.
  run_script_raw "$fx" "$home" agentic
  assert_cmd "arg: former 'agentic' token -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: former 'agentic' token -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script_raw "$fx" "$home" v2
  assert_cmd "arg: former 'v2' token -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: former 'v2' token -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script_raw "$fx" "$home" opencode_v2
  assert_cmd "arg: 'opencode_v2' tree name -> non-zero" test "$LAST_RC" -ne 0
  assert_cmd "arg: 'opencode_v2' tree name -> stderr msg" grep -q 'unknown argument' <<<"$LAST_ERR"

  run_script_raw "$fx" "$home" --dry-run agentic
  assert_cmd "arg: rejected 'agentic' with --dry-run -> non-zero" test "$LAST_RC" -ne 0
  run_script_raw "$fx" "$home" --dry-run v2
  assert_cmd "arg: rejected 'v2' with --dry-run -> non-zero" test "$LAST_RC" -ne 0
  run_script_raw "$fx" "$home" --dry-run opencode_v2
  assert_cmd "arg: rejected 'opencode_v2' with --dry-run -> non-zero" test "$LAST_RC" -ne 0

  # None of the rejected invocations wrote anything.
  assert_cmd "arg: rejected tokens wrote no OpenCode config" test ! -e "$home/.config/opencode"
  assert_cmd "arg: rejected tokens wrote no skills" test ! -e "$home/.agents"

  # A valid --project run succeeds.
  run_script_raw "$fx" "$home" --project "$proj"
  assert_cmd "arg: valid --project -> zero" test "$LAST_RC" -eq 0

  # No argument is the V2 default install.
  run_script_raw "$fx" "$home"
  assert_cmd "arg: no argument -> V2 default install zero" test "$LAST_RC" -eq 0
  assert_cmd "arg: no argument installs the V2 agents tree" test -f "$home/.config/opencode/agents/orchestrator.md"

  # Two variant tokens are still rejected by the single-variant guard.
  run_script_raw "$fx" "$home" pi pi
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
    run_script_raw "$fx" "$home" --dry-run $variant
    assert_cmd "dry-run '$variant': exit 0" test "$LAST_RC" -eq 0
    assert_cmd "dry-run '$variant': prints mappings" grep -q 'would copy' <<<"$LAST_OUT"
  done

  # Default dry-run specifics: selected variant, the V2 rows, and the installed name.
  run_script_raw "$fx" "$home" --dry-run
  assert_cmd "dry-run default: prints variant=default" grep -q 'variant=default' <<<"$LAST_OUT"
  assert_cmd "dry-run default: V2 configuration source row" grep -q './opencode_v2.jsonc' <<<"$LAST_OUT"
  assert_cmd "dry-run default: V2 tree row" grep -q './opencode_v2 ->' <<<"$LAST_OUT"
  assert_cmd "dry-run default: configuration lands as opencode.jsonc (kind=file)" \
    grep -q 'opencode.jsonc (kind=file)' <<<"$LAST_OUT"
  assert_cmd "dry-run default: plugin source row" grep -q './opencode_v2_plugin ->' <<<"$LAST_OUT"
  assert_cmd "dry-run default: plugin lands at the plugin destination (kind=dir)" \
    grep -q 'opencode/plugins/qa-tools (kind=dir)' <<<"$LAST_OUT"

  # pi plans no configuration and no plugin row.
  run_script_raw "$fx" "$home" --dry-run pi
  assert_cmd "dry-run pi: no plugin row" bash -c '! grep -q "opencode_v2_plugin" <<<"$1"' _ "$LAST_OUT"
  assert_cmd "dry-run pi: no configuration row" bash -c '! grep -q "opencode_v2.jsonc" <<<"$1"' _ "$LAST_OUT"

  # Project dry-run in both shapes.
  local proj
  proj="$(mktemp -d)"
  run_script_raw "$fx" "$home" --dry-run --project "$proj"
  assert_cmd "dry-run project: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "dry-run project: prints mappings" grep -q 'would copy' <<<"$LAST_OUT"
  assert_cmd "dry-run project: project agents destination" grep -q "$proj/.opencode/agents" <<<"$LAST_OUT"
  assert_cmd "dry-run project: project configuration destination" grep -q "$proj/.opencode/opencode.jsonc" <<<"$LAST_OUT"
  assert_cmd "dry-run project: project plugin destination" grep -q "$proj/.opencode/plugins/qa-tools" <<<"$LAST_OUT"
  assert_cmd "dry-run project: wrote nothing into the project" test ! -e "$proj/.opencode"

  run_script_raw "$fx" "$home" --dry-run --project "$proj" pi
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

  ( cd "$fx" && HOME="$h1" XDG_STATE_HOME="$h1/.local/state" bash "./deployAgentSystem.sh" --project "$p1" --no-reload ) &
  pid1=$!
  ( cd "$fx" && HOME="$h2" XDG_STATE_HOME="$h2/.local/state" bash "./deployAgentSystem.sh" --project "$p2" --no-reload ) &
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

  run_script_raw "$fx" "$home" --help
  assert_cmd "help: --help exits 0" test "$LAST_RC" -eq 0
  assert_cmd "help: --help prints Usage:" grep -q '^Usage: deployAgentSystem.sh' <<<"$LAST_OUT"
  assert_cmd "help: --help writes nothing to stderr" test -z "$LAST_ERR"

  run_script_raw "$fx" "$home" -h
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
  run_script_raw "$fx" "$home" --help --project /nonexistent-dir
  assert_cmd "help: --help short-circuits before --project validation" test "$LAST_RC" -eq 0

  # Regression (FIX 1): --help wins regardless of position, even AFTER an
  # invalid arg — the pre-scan short-circuits before any validation.
  run_script_raw "$fx" "$home" --project /nonexistent-dir --help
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
# ---------------------------------------------------------------------------
# CQ08a QA1/QA10 — default activation (user + project) and project opt-out.
# Detection stubbed running at total one; trigger stubbed to succeed. Exactly
# one trigger, recorded after copies complete, is the positive proof.
# ---------------------------------------------------------------------------
test_cq08a_default_activation() {
  local fx home proj stubdir log
  fx="$(make_fixture)"
  start_listener fast

  # QA1: default user deployment activates exactly once, after copies.
  home="$(mktemp -d)"
  stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA1: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA1: copies landed" test -f "$home/.config/opencode/agents/orchestrator.md"
  assert_cmd "cq08a QA1: reloaded success line" \
    grep -qF 'reloaded: the running OpenCode service was reloaded from the deployed files' <<<"$LAST_OUT"
  assert_cmd "cq08a QA1: exactly one trigger" test "$(stub_reload_count "$log")" -eq 1
  assert_cmd "cq08a QA1: trigger after copies (order marker)" \
    grep -qF 'order: after-copies' "$log"
  assert_cmd "cq08a QA1: seam in use (version+count+reload logged)" \
    bash -c "grep -qF 'call: --version' '$log' && grep -qF 'call: api api GET /api/session/active' '$log' && grep -qF 'call: reload' '$log'"
  assert_cmd "cq08a QA1: no snapshot left" test "$(snapshot_left_count)" -eq 0
  rm -rf "$home" "$stubdir"

  # QA10: --project OpenCode activates by default, from the project directory.
  home="$(mktemp -d)"; proj="$(mktemp -d)"
  stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$proj/.opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home" --project "$proj"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA10 project: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA10 project: project copies landed" test -f "$proj/.opencode/agents/orchestrator.md"
  assert_cmd "cq08a QA10 project: exactly one trigger" test "$(stub_reload_count "$log")" -eq 1
  assert_cmd "cq08a QA10 project: trigger after copies" grep -qF 'order: after-copies' "$log"
  assert_cmd "cq08a QA10 project: trigger ran in project dir" grep -qF "call: reload pwd=$proj" "$log"
  rm -rf "$home" "$proj" "$stubdir"

  # QA10/QA2: --project with --no-reload never contacts the stub CLI.
  home="$(mktemp -d)"; proj="$(mktemp -d)"
  stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$proj/.opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home" --project "$proj" --no-reload
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA10 project opt-out: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA10 project opt-out: skipped note" \
    grep -qF 'note: reloading skipped (--no-reload); no running service was contacted' <<<"$LAST_OUT"
  assert_cmd "cq08a QA10 project opt-out: zero CLI calls" test "$(stub_call_count "$log")" -eq 0
  assert_cmd "cq08a QA10 project opt-out: zero triggers" test "$(stub_reload_count "$log")" -eq 0
  rm -rf "$home" "$proj" "$stubdir"

  stop_listener
  rm -rf "$fx"
}

# ---------------------------------------------------------------------------
# CQ08a QA2/QA3/QA10(pi) — opt-out, no-service, and pi copy-only paths. Every
# leg must leave the stub CLI log empty: any invocation reds the leg.
# ---------------------------------------------------------------------------
test_cq08a_no_contact_paths() {
  local fx home stubdir log cport
  fx="$(make_fixture)"
  start_listener fast

  # QA2: --no-reload beside a running service (count 2 would gate if queried).
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 2 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home" --no-reload
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA2: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA2: skipped note" \
    grep -qF 'note: reloading skipped (--no-reload); no running service was contacted' <<<"$LAST_OUT"
  assert_cmd "cq08a QA2: detection never queried (zero CLI calls)" test "$(stub_call_count "$log")" -eq 0
  assert_cmd "cq08a QA2: trigger never invoked" test "$(stub_reload_count "$log")" -eq 0
  assert_cmd "cq08a QA2: copies verified identically" test -f "$home/.config/opencode/agents/orchestrator.md"
  rm -rf "$home" "$stubdir"

  # QA3: registration at a closed port classifies not-running; the stub CLI
  # that would answer running is never invoked (negative proof).
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  cport="$(closed_port)"
  write_registration "$home" "http://127.0.0.1:$cport" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA3 closed-port: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA3 closed-port: no-service note" \
    grep -qF 'note: no running OpenCode service detected; the new files take effect on next start' <<<"$LAST_OUT"
  assert_cmd "cq08a QA3 closed-port: copies stand" test -f "$home/.config/opencode/agents/orchestrator.md"
  assert_cmd "cq08a QA3 closed-port: trigger never invoked (empty stub log)" \
    test "$(stub_call_count "$log")" -eq 0
  rm -rf "$home" "$stubdir"

  # QA3 absent registration: also not-running, also zero CLI contact.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA3 absent-reg: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA3 absent-reg: no-service note" \
    grep -qF 'note: no running OpenCode service detected; the new files take effect on next start' <<<"$LAST_OUT"
  assert_cmd "cq08a QA3 absent-reg: zero CLI calls" test "$(stub_call_count "$log")" -eq 0
  rm -rf "$home" "$stubdir"

  # QA10 pi: copy-only always, with and without the flag; zero detection.
  for variant_args in "pi" "pi --no-reload"; do
    home="$(mktemp -d)"; stubdir="$(mktemp -d)"
    make_stub_opencode "$stubdir" ok 2 2.5.1 ""
    log="$STUB_LOG"
    write_registration "$home" "$LISTENER_URL" 2.5.1
    RAW_PATH_PREFIX="$stubdir"
    # shellcheck disable=SC2086
    run_script_raw "$fx" "$home" $variant_args
    RAW_PATH_PREFIX=""
    assert_cmd "cq08a QA10 pi '$variant_args': exit 0" test "$LAST_RC" -eq 0
    assert_cmd "cq08a QA10 pi '$variant_args': copy-only note" \
      grep -qF 'note: pi variant is copy-only; no OpenCode service was contacted and no reload was performed' <<<"$LAST_OUT"
    assert_cmd "cq08a QA10 pi '$variant_args': zero CLI calls" test "$(stub_call_count "$log")" -eq 0
    assert_cmd "cq08a QA10 pi '$variant_args': pi tree deployed" test -d "$home/.pi"
    rm -rf "$home" "$stubdir"
  done

  stop_listener
  rm -rf "$fx"
}

# ---------------------------------------------------------------------------
# CQ08a QA4/QA5 — reload failure rolls back, second trigger onto restored
# state; second failure adds the manual /reload instruction. Exactly two
# triggers on both legs; previous state byte-identical afterwards.
# ---------------------------------------------------------------------------
test_cq08a_reload_failure() {
  local fx home stubdir log
  fx="$(make_fixture)"
  start_listener fast

  # QA4: fail once, then succeed onto the restored previous state.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  seed_previous "$home"
  make_stub_opencode "$stubdir" fail-once 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA4: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a QA4: loud rolled-back error" \
    grep -qF 'error: reloading the running service failed; the deployment was rolled back to the pre-deployment state' <<<"$LAST_ERR"
  assert_cmd "cq08a QA4: restored-state note" \
    grep -qF 'note: the service was reloaded onto the restored previous state' <<<"$LAST_OUT"
  assert_cmd "cq08a QA4: exactly two triggers" test "$(stub_reload_count "$log")" -eq 2
  assert_cmd "cq08a QA4: new files gone (rolled back)" test ! -e "$home/.config/opencode/agents/orchestrator.md"
  assert_previous_intact "cq08a QA4" "$home"
  assert_cmd "cq08a QA4: no snapshot left" test "$(snapshot_left_count)" -eq 0
  rm -rf "$home" "$stubdir"

  # QA5: fail both times; previous state stands, manual /reload instruction.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  seed_previous "$home"
  make_stub_opencode "$stubdir" fail-always 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA5: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a QA5: manual /reload instruction" \
    grep -qF 'error: the service could not be reloaded onto the restored state either; run /reload in the running OpenCode session to bring the service in line with the restored files' <<<"$LAST_ERR"
  assert_cmd "cq08a QA5: exactly two triggers (no third)" test "$(stub_reload_count "$log")" -eq 2
  assert_cmd "cq08a QA5: new files gone (rolled back)" test ! -e "$home/.config/opencode/agents/orchestrator.md"
  assert_previous_intact "cq08a QA5" "$home"
  assert_cmd "cq08a QA5: no snapshot left" test "$(snapshot_left_count)" -eq 0
  rm -rf "$home" "$stubdir"

  stop_listener
  rm -rf "$fx"
}

# ---------------------------------------------------------------------------
# CQ08a QA6 — warning gate at total two (PTY n/y/Y/empty/EOF, trailing space,
# non-terminal fail-closed) and the no-prompt totals zero/one.
# ---------------------------------------------------------------------------
test_cq08a_warning_gate() {
  local fx home stubdir log
  fx="$(make_fixture)"
  start_listener fast

  # (a) PTY 'n' declines: abort before any write.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  seed_previous "$home"
  make_stub_opencode "$stubdir" ok 2 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_pty "$fx" "$home" n
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA6a n: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a QA6a n: warning names count" \
    grep -qF 'warning: an OpenCode service is running with 2 active sessions.' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6a n: warning names cancelled prompts" \
    grep -qF 'pending permission prompts and forms are cancelled' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6a n: all-locations warning present" \
    grep -qF 'Reloading rebuilds all locations loaded by the service' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6a n: prompt line present" grep -qF 'Proceed with reloading after this deployment? [y/N]' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6a n: routes-forward line" \
    grep -qF 'aborted before any write; no files were changed. Close the other sessions and re-run, or re-run with --no-reload' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6a n: decline error line" \
    grep -qF 'error: aborted by operator; no files were changed' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6a n: no trigger" test "$(stub_reload_count "$log")" -eq 0
  assert_cmd "cq08a QA6a n: nothing written" test ! -e "$home/.config/opencode/agents/orchestrator.md"
  assert_previous_intact "cq08a QA6a" "$home"
  assert_cmd "cq08a QA6a n: no snapshot left" test "$(snapshot_left_count)" -eq 0
  rm -rf "$home" "$stubdir"

  # (b) PTY 'y' and 'Y' confirm; 'y ' with trailing space confirms too.
  local reply
  for reply in y Y "y "; do
    home="$(mktemp -d)"; stubdir="$(mktemp -d)"
    seed_previous "$home"
    make_stub_opencode "$stubdir" ok 2 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
    log="$STUB_LOG"
    write_registration "$home" "$LISTENER_URL" 2.5.1
    RAW_PATH_PREFIX="$stubdir"
    run_script_pty "$fx" "$home" "$reply"
    RAW_PATH_PREFIX=""
    assert_cmd "cq08a QA6b '$reply': exit 0" test "$LAST_RC" -eq 0
    assert_cmd "cq08a QA6b '$reply': warning shown before proceeding" \
      grep -qF 'warning: an OpenCode service is running with 2 active sessions.' <<<"$LAST_OUT"
    assert_cmd "cq08a QA6b '$reply': exactly one trigger" test "$(stub_reload_count "$log")" -eq 1
    assert_cmd "cq08a QA6b '$reply': reloaded line" \
      grep -qF 'reloaded: the running OpenCode service was reloaded from the deployed files' <<<"$LAST_OUT"
    assert_cmd "cq08a QA6b '$reply': copies landed" test -f "$home/.config/opencode/agents/orchestrator.md"
    assert_cmd "cq08a QA6b '$reply': seeded sentinel survives copy (no purge)" \
      test -f "$home/.config/opencode/agents/SENTINEL.txt"
    rm -rf "$home" "$stubdir"
  done

  # (c) PTY empty line declines; (c2) PTY end-of-input declines identically.
  for reply in "" "__EOF__"; do
    home="$(mktemp -d)"; stubdir="$(mktemp -d)"
    seed_previous "$home"
    make_stub_opencode "$stubdir" ok 2 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
    log="$STUB_LOG"
    write_registration "$home" "$LISTENER_URL" 2.5.1
    RAW_PATH_PREFIX="$stubdir"
    run_script_pty "$fx" "$home" "$reply"
    RAW_PATH_PREFIX=""
    assert_cmd "cq08a QA6c '$reply': exit 1" test "$LAST_RC" -eq 1
    assert_cmd "cq08a QA6c '$reply': no trigger" test "$(stub_reload_count "$log")" -eq 0
    assert_cmd "cq08a QA6c '$reply': nothing written" test ! -e "$home/.config/opencode/agents/orchestrator.md"
    assert_previous_intact "cq08a QA6c '$reply'" "$home"
    assert_cmd "cq08a QA6c '$reply': no snapshot left" test "$(snapshot_left_count)" -eq 0
    rm -rf "$home" "$stubdir"
  done

  # (d) Non-interactive stdin fails closed (run_script_raw feeds /dev/null).
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  seed_previous "$home"
  make_stub_opencode "$stubdir" ok 2 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA6d non-tty: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a QA6d non-tty: warning names count" \
    grep -qF 'warning: an OpenCode service is running with 2 active sessions.' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6d non-tty: fail-closed line" \
    grep -qF 'Confirmation cannot be collected from a non-interactive stdin; aborting before any write.' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6d non-tty: routes-forward line" \
    grep -qF 'Close the other sessions and re-run, or re-run with --no-reload to deploy without reloading.' <<<"$LAST_OUT"
  assert_cmd "cq08a QA6d non-tty: no trigger" test "$(stub_reload_count "$log")" -eq 0
  assert_cmd "cq08a QA6d non-tty: nothing written" test ! -e "$home/.config/opencode/agents/orchestrator.md"
  assert_previous_intact "cq08a QA6d" "$home"
  rm -rf "$home" "$stubdir"

  # (e) Totals one and zero: no prompt, activation proceeds on a non-tty.
  local total
  for total in 1 0; do
    home="$(mktemp -d)"; stubdir="$(mktemp -d)"
    make_stub_opencode "$stubdir" ok "$total" 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
    log="$STUB_LOG"
    write_registration "$home" "$LISTENER_URL" 2.5.1
    RAW_PATH_PREFIX="$stubdir"
    run_script_raw "$fx" "$home"
    RAW_PATH_PREFIX=""
    assert_cmd "cq08a QA6e total $total: exit 0" test "$LAST_RC" -eq 0
    assert_cmd "cq08a QA6e total $total: no prompt occurred" \
      bash -c '! grep -qF "Proceed with reloading" <<<"$1"' _ "$LAST_OUT"
    assert_cmd "cq08a QA6e total $total: exactly one trigger" test "$(stub_reload_count "$log")" -eq 1
    rm -rf "$home" "$stubdir"
  done

  stop_listener
  rm -rf "$fx"
}

# ---------------------------------------------------------------------------
# CQ08a QA7 — indeterminate detection aborts pre-write: count failure
# (authentication-refusal class), garbled count, slow listener (probe
# timeout), and an unparseable registration.
# ---------------------------------------------------------------------------
test_cq08a_indeterminate() {
  local fx home stubdir log
  fx="$(make_fixture)"
  start_listener fast

  local leg mode detail
  for leg in "count-fail count-unavailable" "count-garble count-unparseable"; do
    mode="${leg%% *}"; detail="${leg##* }"
    home="$(mktemp -d)"; stubdir="$(mktemp -d)"
    seed_previous "$home"
    make_stub_opencode "$stubdir" "$mode" 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
    log="$STUB_LOG"
    write_registration "$home" "$LISTENER_URL" 2.5.1
    RAW_PATH_PREFIX="$stubdir"
    run_script_raw "$fx" "$home"
    RAW_PATH_PREFIX=""
    assert_cmd "cq08a QA7 $mode: exit 1" test "$LAST_RC" -eq 1
    assert_cmd "cq08a QA7 $mode: indeterminate message ($detail)" \
      grep -qF "error: could not determine whether an OpenCode service is running ($detail); aborting before any write. Re-run with --no-reload to deploy copy-only." <<<"$LAST_ERR"
    assert_cmd "cq08a QA7 $mode: no trigger" test "$(stub_reload_count "$log")" -eq 0
    assert_cmd "cq08a QA7 $mode: nothing written" test ! -e "$home/.config/opencode/agents/orchestrator.md"
    assert_previous_intact "cq08a QA7 $mode" "$home"
    assert_cmd "cq08a QA7 $mode: no snapshot left" test "$(snapshot_left_count)" -eq 0
    rm -rf "$home" "$stubdir"
  done

  # Unparseable registration: indeterminate before any CLI invocation.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  seed_previous "$home"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  mkdir -p "$home/.local/state/opencode"
  printf 'this is not json\n' > "$home/.local/state/opencode/service.json"
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA7 bad-reg: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a QA7 bad-reg: registration-unparseable detail" \
    grep -qF '(registration-unparseable)' <<<"$LAST_ERR"
  assert_cmd "cq08a QA7 bad-reg: zero CLI calls" test "$(stub_call_count "$log")" -eq 0
  assert_previous_intact "cq08a QA7 bad-reg" "$home"
  rm -rf "$home" "$stubdir"

  stop_listener

  # Slow listener: accepts, delays past the 5s curl bound -> probe-timeout.
  start_listener slow
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  seed_previous "$home"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA7 slow-listener: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a QA7 slow-listener: probe-timeout detail" \
    grep -qF '(probe-timeout)' <<<"$LAST_ERR"
  assert_cmd "cq08a QA7 slow-listener: zero CLI calls" test "$(stub_call_count "$log")" -eq 0
  assert_previous_intact "cq08a QA7 slow-listener" "$home"
  rm -rf "$home" "$stubdir"
  stop_listener

  rm -rf "$fx"
}

# ---------------------------------------------------------------------------
# CQ08a QA8/QA9 — dry-run activation lines (three states, pi governs), help
# elements with a planted-removal negative, --no-reload validation (equals
# form exit 2, repeats accepted), and the static no-seam-in-script assert.
# ---------------------------------------------------------------------------
test_cq08a_dryrun_help_validation() {
  local fx home stubdir log scratch sdir out
  fx="$(make_fixture)"
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 2 2.5.1 ""
  log="$STUB_LOG"
  start_listener fast
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"

  run_script_raw "$fx" "$home" --dry-run
  assert_cmd "cq08a QA8 dry default: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA8 dry default: reload-planned line" \
    grep -qF 'dry-run: activation=reload planned (a running OpenCode service will be reloaded after verified copies)' <<<"$LAST_OUT"

  run_script_raw "$fx" "$home" --dry-run --no-reload
  assert_cmd "cq08a QA8 dry --no-reload: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a QA8 dry --no-reload: skipped line" \
    grep -qF 'dry-run: activation=skipped (--no-reload)' <<<"$LAST_OUT"

  run_script_raw "$fx" "$home" --dry-run pi
  assert_cmd "cq08a QA8 dry pi: copy-only line" \
    grep -qF 'dry-run: activation=copy-only (pi variant)' <<<"$LAST_OUT"

  run_script_raw "$fx" "$home" --dry-run pi --no-reload
  assert_cmd "cq08a QA8 dry pi+flag: pi governs (copy-only line)" \
    grep -qF 'dry-run: activation=copy-only (pi variant)' <<<"$LAST_OUT"
  assert_cmd "cq08a QA8 dry pi+flag: no skipped line" \
    bash -c '! grep -qF "activation=skipped" <<<"$1"' _ "$LAST_OUT"

  assert_cmd "cq08a QA8 dry: zero CLI calls across all dry legs" test "$(stub_call_count "$log")" -eq 0
  assert_cmd "cq08a QA8 dry: destinations untouched" test ! -e "$home/.config/opencode"
  assert_cmd "cq08a QA8 dry: no snapshot left" test "$(snapshot_left_count)" -eq 0
  RAW_PATH_PREFIX=""
  stop_listener
  rm -rf "$stubdir"

  # QA8 help elements (on top of the pre-existing help assertions).
  run_script_raw "$fx" "$home" --help
  assert_cmd "cq08a QA8 help: --no-reload documented" grep -qF -- '--no-reload' <<<"$LAST_OUT"
  assert_cmd "cq08a QA8 help: non-interactive documented" grep -qF 'non-interactive' <<<"$LAST_OUT"
  assert_cmd "cq08a QA8 help: copy-only documented" grep -qF 'copy-only' <<<"$LAST_OUT"
  assert_cmd "cq08a QA8 help: more-than-one gate documented" grep -qF 'more than one' <<<"$LAST_OUT"
  assert_cmd "cq08a QA8 help: next-start note documented" \
    bash -c 'grep -qF "take effect on next" <<<"$1" && grep -qE "^[[:space:]]+start\." <<<"$1"' _ "$LAST_OUT"
  assert_cmd "cq08a QA8 help: usage line carries --no-reload" \
    grep -qF 'Usage: deployAgentSystem.sh [--dry-run] [--no-reload] [--project <dir>] [pi]' <<<"$LAST_OUT"

  # QA8 planted-removal negative: a scratch copy with the non-interactive
  # help element removed must lose that element (the grep must be able to red).
  scratch="$(mktemp -d)"
  cp "$SCRIPT" "$scratch/deployAgentSystem.sh"
  sed -i '/non-interactive/d' "$scratch/deployAgentSystem.sh"
  out="$(bash "$scratch/deployAgentSystem.sh" --help)"
  assert_cmd "cq08a QA8 planted-removal: element gone from mutated help" \
    bash -c '! grep -qF "non-interactive" <<<"$1"' _ "$out"
  assert_cmd "cq08a QA8 planted-removal: other elements survive on mutated copy" \
    grep -qF -- '--no-reload' <<<"$out"
  rm -rf "$scratch"

  # Static seam assert: the shipped script reads no stub/fake/test env tokens.
  assert_cmd "cq08a static: no seam tokens in shipped script" \
    bash -c '! grep -qE "STUB|FAKE|TEST_" "$1"' _ "$SCRIPT"
  assert_cmd "cq08a static: shipped script calls bare opencode reload" \
    grep -qF 'opencode reload' "$SCRIPT"

  # QA9: --no-reload equals form is a validation failure before any work,
  # with a stub CLI on PATH proving zero contact; repeats are accepted.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 1 2.5.1 ""
  log="$STUB_LOG"
  seed_previous "$home"
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home" --no-reload=yes
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA9 equals-form: exit 2" test "$LAST_RC" -eq 2
  assert_cmd "cq08a QA9 equals-form: unknown argument" grep -q 'unknown argument' <<<"$LAST_ERR"
  assert_cmd "cq08a QA9 equals-form: zero CLI calls" test "$(stub_call_count "$log")" -eq 0
  assert_cmd "cq08a QA9 equals-form: nothing written" test ! -e "$home/.config/opencode/agents/orchestrator.md"
  assert_previous_intact "cq08a QA9 equals-form" "$home"
  assert_cmd "cq08a QA9 equals-form: no snapshot left" test "$(snapshot_left_count)" -eq 0

  run_script_raw "$fx" "$home" --no-reload --dry-run --badflag
  assert_cmd "cq08a QA9 badflag+dry: exit 2 before dry-run output" test "$LAST_RC" -eq 2
  assert_cmd "cq08a QA9 badflag+dry: no dry-run line printed" \
    bash -c '! grep -qF "dry-run:" <<<"$1"' _ "$LAST_OUT"

  run_script_raw "$fx" "$home" --no-reload --no-reload
  assert_cmd "cq08a QA9 repeated flag: exit 0" test "$LAST_RC" -eq 0
  rm -rf "$home" "$stubdir"

  rm -rf "$fx"
}

# ---------------------------------------------------------------------------
# CQ08a bound/availability/skew legs and the QA11 verification-failure
# no-trigger leg (ordinary rollback unchanged, zero trigger invocations).
# ---------------------------------------------------------------------------
test_cq08a_bound_availability_skew() {
  local fx home stubdir log tlog
  fx="$(make_fixture)"
  start_listener fast

  # Availability: live fake listener but PATH without opencode -> pre-write
  # abort naming the missing command and the --no-reload route.
  home="$(mktemp -d)"
  seed_previous "$home"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_OVERRIDE="/usr/bin:/bin"
  run_script_raw "$fx" "$home"
  RAW_PATH_OVERRIDE=""
  assert_cmd "cq08a availability: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a availability: unavailable message names opencode" \
    grep -qF 'error: an OpenCode service is running but the opencode command is not on PATH; aborting before any write. Re-run with --no-reload to deploy copy-only.' <<<"$LAST_ERR"
  assert_cmd "cq08a availability: nothing written" test ! -e "$home/.config/opencode/agents/orchestrator.md"
  assert_previous_intact "cq08a availability" "$home"
  assert_cmd "cq08a availability: no snapshot left" test "$(snapshot_left_count)" -eq 0
  rm -rf "$home"

  # Skew: stub CLI version differs from the registration version; warning on
  # stderr, run otherwise succeeds with exactly one trigger.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  make_stub_opencode "$stubdir" ok 1 9.9.9 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  write_registration "$home" "$LISTENER_URL" 1.2.3
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a skew: exit 0" test "$LAST_RC" -eq 0
  assert_cmd "cq08a skew: skew warning on stderr" \
    grep -qF 'warning: opencode CLI version 9.9.9 differs from running service version 1.2.3; proceeding' <<<"$LAST_ERR"
  assert_cmd "cq08a skew: exactly one trigger" test "$(stub_reload_count "$log")" -eq 1
  rm -rf "$home" "$stubdir"

  # Bound: shadowed timeout logs argv (pinned 120s trigger bound) and applies
  # 2s to the sleeping reload; a killed trigger enters rollback semantics.
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  seed_previous "$home"
  make_stub_opencode "$stubdir" sleep 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  make_stub_timeout "$stubdir"
  log="$STUB_LOG"; tlog="$stubdir/timeout.log"
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a bound: exit 1 (killed trigger fails loudly)" test "$LAST_RC" -eq 1
  assert_cmd "cq08a bound: pinned trigger argv passed to timeout" \
    grep -qF 'timeout:-k 5 120 opencode reload' "$tlog"
  assert_cmd "cq08a bound: pinned count argv passed to timeout" \
    grep -qF 'timeout:-k 5 30 opencode api GET /api/session/active' "$tlog"
  assert_cmd "cq08a bound: two trigger attempts (both killed)" test "$(stub_reload_count "$log")" -eq 2
  assert_cmd "cq08a bound: rolled-back error" \
    grep -qF 'error: reloading the running service failed; the deployment was rolled back' <<<"$LAST_ERR"
  assert_cmd "cq08a bound: new files gone (rolled back)" test ! -e "$home/.config/opencode/agents/orchestrator.md"
  assert_previous_intact "cq08a bound" "$home"
  assert_cmd "cq08a bound: no snapshot left" test "$(snapshot_left_count)" -eq 0
  rm -rf "$home" "$stubdir"

  stop_listener

  # QA11 verification-failure leg: corrupt the last (plugin) source under a
  # running-service stub; the ordinary rollback makes no trigger call.
  fx="$(make_fixture)"
  home="$(mktemp -d)"; stubdir="$(mktemp -d)"
  mkdir -p "$home/.agents/skills"
  echo "marker" > "$home/.agents/skills/MARKER.txt"
  rm -rf "$fx/opencode_v2_plugin"; mkdir -p "$fx/opencode_v2_plugin"
  make_stub_opencode "$stubdir" ok 1 2.5.1 "$home/.config/opencode/agents/orchestrator.md"
  log="$STUB_LOG"
  start_listener fast
  write_registration "$home" "$LISTENER_URL" 2.5.1
  RAW_PATH_PREFIX="$stubdir"
  run_script_raw "$fx" "$home"
  RAW_PATH_PREFIX=""
  assert_cmd "cq08a QA11 verify-fail: exit 1" test "$LAST_RC" -eq 1
  assert_cmd "cq08a QA11 verify-fail: marker restored (ordinary rollback)" \
    test -f "$home/.agents/skills/MARKER.txt"
  assert_cmd "cq08a QA11 verify-fail: no trigger call" test "$(stub_reload_count "$log")" -eq 0
  assert_cmd "cq08a QA11 verify-fail: seam in use (pre-flight count logged)" \
    grep -qF 'call: api api GET /api/session/active' "$log"
  assert_cmd "cq08a QA11 verify-fail: no snapshot left" test "$(snapshot_left_count)" -eq 0
  stop_listener
  rm -rf "$home" "$stubdir" "$fx"
}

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
  test_cq08a_default_activation
  test_cq08a_no_contact_paths
  test_cq08a_reload_failure
  test_cq08a_warning_gate
  test_cq08a_indeterminate
  test_cq08a_dryrun_help_validation
  test_cq08a_bound_availability_skew

  echo
  echo "==== SUMMARY: $PASS passed, $FAIL failed ===="
  if [[ "$FAIL" -ne 0 ]]; then
    exit 1
  fi
  exit 0
}

main "$@"
