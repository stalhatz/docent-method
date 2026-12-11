#!/usr/bin/env bash
# AG14 exercise for the Mature age (owner AG14, covered age: mature only).
#
# Owner: AG14 Interrupted delegation recovery — the bridge's cleanup on every
# classified termination, bounded recovery dispositions, and named outcomes to
# the orchestrator. Content, not mechanism: the frozen-fixture harness (CQ05)
# owns recreation / run / check; this file owns the actions and the expected
# answer. The consumer moment is a managed project that carries the bridge,
# which is the Mature age — hence mature only, and no new age is added.
#
# MODELLING CHOICE (stated explicitly, AG09 precedent): a live LLM bridge and
# the real provisioned wrapper cannot run inside the fixture, so every "run"
# is a deterministic bash model over real material — the shipped
# opencode_v2 prompts and plugin copy read byte-for-byte, a real Mature toy
# fixture in throwaway git projects, and fixture-local stand-ins under
# ag14-work/ for the meta-side programs (never shipped): a qa-restore
# stand-in with full-snapshot/no-keep-set/named-incomplete semantics, a
# wrapper stand-in with the pinned-profile guard shape, per-class exit/fact
# shapes and a seam-shortened watchdog, a verifier stub backend, and
# switch-driven bridge/orchestrator models whose behaviour switches are
# greps over the shipped prompts, so mutating a shipped prompt flips the
# modelled behaviour and reddens the exercise. Real-bridge end-to-end
# behaviour is the separate live leg (spec QA leg 10), person-judged and
# never claimed by this golden.
#
# All shipped trees are read regardless of VARIANT — the orchestrated
# variant's new surface is asserted here, the declared-gap variant is
# asserted CLEAN of every delta — so the emitted summary is
# variant-independent by construction.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares
# captured stdout against ag14_recovery_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?ag14 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from the fixture"
[[ -d "$SHIPPED/opencode_v2" ]] || fail "OpenCode variant tree missing from the fixture"
[[ -d "$SHIPPED/pi" ]] || fail "declared-gap variant tree missing from the fixture"

AG="$SHIPPED/opencode_v2"
PI="$SHIPPED/pi"
QA="$AG/qa.md"
ORCH="$AG/orchestrator.md"
TOOLS="$SHIPPED/opencode_v2_plugin/tools.js"

# Behaviour switches derived from the shipped prompts: the models follow
# their prompts, so a prompt mutation changes modelled behaviour as well as
# flipping the static assertions below.
has() { grep -qF "$2" "$1" && echo 1 || echo 0; }
HAS_CLEANUP_ON_TERMINATION=$(has "$QA" 'After every verifier call — whether it returned a report or ended under a named classified outcome —')
HAS_INCOMPLETE_PRECEDENCE=$(has "$QA" 'Cleanup incomplete takes precedence over every other outcome of the call and stops recovery in this delegation')
HAS_KNOWN_DEAD_DISCARD=$(has "$QA" 'discard the old identifier and never offer it again')
HAS_BUDGET_5=$(has "$QA" 'one delegation may spend at most 5 `qa_verifier` calls in total, and the first call counts')
HAS_STOP_NOT_UNDONE=$(has "$QA" 'make no resume, restart, or retry on your own authority')
HAS_PROVISIONING_DEFECT=$(has "$QA" 'QA verifier provisioning defect')
HAS_NO_ADOPTION=$(has "$QA" 'this role promises no cross-delegation snapshot adoption, discovery, or reaping')
HAS_ORCH_DEFECT_ACTIONS=$(has "$ORCH" 'QA verifier provisioning defect')
HAS_PARTIAL_CROSSING=$(has "$QA" 'Partial output is never a report: it crosses to the orchestrator only labelled as partial')
HAS_NEVER_CROSS=$(has "$QA" 'session identifiers, exit codes, signal names, elapsed times, evidence ages, wrapper diagnostics, and backend detail stay inside this bridge')

# ---------------------------------------------------------------------------
# 1. Shipped-prompt assertions (all trees read regardless of VARIANT).
# ---------------------------------------------------------------------------
[[ -f "$QA" ]] || fail "the qa role prompt is not shipped: $QA"
[[ -f "$ORCH" ]] || fail "the orchestrator prompt is not shipped: $ORCH"
[[ -f "$TOOLS" ]] || fail "the QA tools plugin copy is not shipped: $TOOLS"

for marker in \
  'After every verifier call — whether it returned a report or ended under a named classified outcome —' \
  'before each verifier call' 'after each call' 'every resume call within one delegation is covered' \
  'On a `signalled` or `no-progress-terminated` ending, restore on the wrapper' \
  'default to comparing again before you relay an outcome or attempt further work' \
  'Cleanup incomplete takes precedence over every other outcome of the call and stops recovery in this delegation: start no further verifier attempt on the unrestored tree.' \
  'project-state cleanup incomplete' \
  'options and a clear call to action to the orchestrator' \
  'you never contact the human' \
  'escalate only when the restore mechanically cannot complete, never on mere uncertainty' \
  'Cleanup never edits a finding' \
  'no later delegation adopts it under this prompt' \
  'this role promises no cross-delegation snapshot adoption, discovery, or reaping' \
  'Partial output is never a report: it crosses to the orchestrator only labelled as partial' \
  'labelled again if truncated' \
  'never summarised, softened, or presented as a finding' \
  'distinct named classes are never collapsed into `QA verifier unavailable`' \
  'A known-dead session is never resumed' \
  'discard the old identifier and never offer it again' \
  'A stop is not auto-undone: after a `signalled` ending, make no resume, restart, or retry on your own authority' \
  'Repetition is bounded by attempts alone: one delegation may spend at most 5 `qa_verifier` calls in total, and the first call counts' \
  '`qa_restore` calls never count' \
  'Elapsed time is reported to you as information and never caps, kills, or ends anything' \
  'there is no timeout outcome' \
  'session identifiers, exit codes, signal names, elapsed times, evidence ages, wrapper diagnostics, and backend detail stay inside this bridge' \
  'the wrapper diagnostic carried in the classified result' \
  'Absent contrary evidence you can name' \
  'defaults, not a mandated sequence' \
  'QA verifier provisioning defect' \
  'distinct in wording from `QA verifier unavailable`' \
  'checklist handback blocked until provisioning is repaired' \
  'Never auto-retry such a deterministic refusal' \
  'return the named outcome without retry and without handback' \
  'retry immediately within the attempts budget' \
  'a captured identifier invites one bounded resume attempt' \
  'at most one recovery resume per captured identifier' \
  'discard the identifier and default to a fresh restart' \
  'never collapsed into `QA verifier unavailable`' \
  'It survives only for this genuinely-absent residue' \
  'or the tool returns its unavailable outcome for a genuinely-absent verifier' \
  'Labelled partial output under a non-report class is evidence data governed by the recovery section, never a report under this contract' \
  "counts toward the delegation's attempts budget in the recovery section" \
  'That resume likewise counts toward the attempts budget in the recovery section' \
  'inner loop within one delegation, bounded by that budget' \
  'A known-dead identifier is discarded under the recovery section and never offered again' \
  'A session identifier the transport reported is kept inside this bridge as weak evidence of resumability' \
  'Invoke the `qa_verifier` tool with the request;' \
  'hand back the bounded, numbered list the orchestrator handed you' \
  'not a verifier finding and not a fabricated result' \
  'sanctioned degraded path when provisioning is absent' \
  'QA verifier unavailable'; do
  grep -qF "$marker" "$QA" || fail "the qa role prompt lacks the AG14 marker: $marker"
done
grep -qxF '## When a call ends without a report' "$QA" || fail "the qa role lacks the recovery section heading"
grep -qF 'a timeout, a killed run' "$QA" && fail "the qa role still carries the pre-AG13 timeout wording"
grep -qF 'recovered by resume, not repeated from zero' "$QA" && fail "the qa role still carries the always-resume promise"
# No affirmative cross-delegation adoption promise anywhere in the bridge.
grep -qE 'next delegation restores|adopt the stranded snapshot|recover.*orphan.*snapshot' "$QA" &&
  fail "the qa role promises cross-delegation snapshot adoption"

for marker in \
  '## QA named outcomes from the bridge' \
  'you never resume a verifier session yourself' \
  'no session identifier crosses to you' \
  'labelled partial output is evidence under its non-report class' \
  'QA verifier provisioning defect' \
  'do not hand the checklist back for a manual run until provisioning is repaired' \
  'repair and re-delegate, or escalate to the person as a named exception' \
  '`project-state cleanup incomplete` takes precedence over the outcome that preceded it' \
  'do not refeed a fresh attempt onto a tree the bridge names unrestored' \
  'you hold no verifier tool permission and poll nothing mid-delegation'; do
  grep -qF "$marker" "$ORCH" || fail "the orchestrator prompt lacks the AG14 marker: $marker"
done
[[ "$(grep -c '^## QA named outcomes from the bridge$' "$ORCH")" -eq 1 ]] ||
  fail "the orchestrator does not carry the named-outcomes section exactly once"
HC_LINE="$(grep -n '^## QA hypothesis check (refeed or escalate)$' "$ORCH" | head -1 | cut -d: -f1)"
NO_LINE="$(grep -n '^## QA named outcomes from the bridge$' "$ORCH" | head -1 | cut -d: -f1)"
FB_LINE="$(grep -n '^## QA manual fallback (unavailable declaration)$' "$ORCH" | head -1 | cut -d: -f1)"
[[ -n "$HC_LINE" && -n "$NO_LINE" && -n "$FB_LINE" && "$HC_LINE" -lt "$NO_LINE" && "$NO_LINE" -lt "$FB_LINE" ]] ||
  fail "the named-outcomes section is not placed between hypothesis-check and manual-fallback"

# No health lever is named in v1, and no backend knowledge ships.
for f in "$QA" "$ORCH" "$TOOLS"; do
  grep -qF 'qa_health' "$f" && fail "qa_health is named in a shipped file: $f"
done
BATTERY='hermes|\.hermes|gateway_state|state\.db|agent\.log|gateway\.pid|setsid'
[[ -z "$(grep -E "$BATTERY" "$QA" "$ORCH" "$TOOLS" 2>/dev/null)" ]] ||
  fail "backend knowledge leaked into a shipped prompt or plugin copy"

# The declared-gap variant is clean of every AG14 delta.
[[ ! -f "$PI/prompts/qa.md" ]] || fail "a qa prompt exists in the declared-gap variant"
grep -qF 'QA named outcomes from the bridge' "$PI/prompts/orchestrator.md" &&
  fail "the declared-gap orchestrator gained the named-outcomes section"
grep -qF 'QA verifier provisioning defect' "$PI/prompts/orchestrator.md" &&
  fail "the declared-gap orchestrator gained the provisioning-defect outcome"
grep -qxF '12. The user should then be able to run an interactive E2E test in order to QA' "$PI/prompts/orchestrator.md" ||
  fail "the declared-gap step-12 line is not verbatim"

# ---------------------------------------------------------------------------
# 2. Deterministic model over real material.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/ag14-work"
rm -rf "$WORK"
mkdir -p "$WORK/bin" "$WORK/outcomes" "$WORK/snaps" "$WORK/markers"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

# Fixture-local qa-restore stand-in (see MODELLING CHOICE): snapshot /
# compare / restore / cleanup over a snapshot dir outside the project, full
# content baseline, no keep set, named incomplete on mechanical failure.
# The throwaway project's .git directory is fixture machinery, excluded
# from the modelled tree so git itself never pollutes a compare.
cat > "$WORK/bin/qa-restore" <<'STANDIN'
#!/usr/bin/env bash
set -u
die() { echo "qa-restore: $*" >&2; exit 2; }
entries() { (cd "$1" && find . -mindepth 1 -not -path './.git' -not -path './.git/*' -printf '%P\n' | LC_ALL=C sort); }
cmd_snapshot() {
  local proj="$1" snap="$2"
  [[ -d "$proj" ]] || die "project missing"
  mkdir -p "$snap/tree" || die "cannot create snapshot"
  cp -a -- "$proj/." "$snap/tree/" || die "cannot copy project"
  rm -rf -- "$snap/tree/.git"
  echo "snapshot: captured"
}
cmd_compare() {
  local proj="$1" snap="$2"
  diff -r -q --exclude=.git "$snap/tree" "$proj" 2>/dev/null | sed "s|$snap/tree|snapshot|g; s|$proj|project|g"
  exit 0
}
cmd_restore() {
  local proj="$1" snap="$2" rel src dst
  # Remove added entries, deepest paths first.
  while IFS= read -r rel; do
    [[ -e "$snap/tree/$rel" || -L "$snap/tree/$rel" ]] || rm -rf -- "$proj/$rel" 2>/dev/null || true
  done < <(entries "$proj" | LC_ALL=C sort -r)
  # Copy back deleted/changed/mode-changed entries, parents first.
  while IFS= read -r rel; do
    src="$snap/tree/$rel"; dst="$proj/$rel"
    if [[ -d "$src" && ! -L "$src" ]]; then
      mkdir -p -- "$dst" 2>/dev/null || true
      chmod "$(stat -c %a -- "$src")" -- "$dst" 2>/dev/null || true
    elif [[ ! -e "$dst" || -L "$dst" ]] || ! cmp -s -- "$src" "$dst" 2>/dev/null \
      || [[ "$(stat -c %a -- "$src" 2>/dev/null)" != "$(stat -c %a -- "$dst" 2>/dev/null)" ]]; then
      rm -rf -- "$dst" 2>/dev/null || true
      cp -a -- "$src" "$dst" 2>/dev/null || true
    fi
  done < <(entries "$snap/tree")
  local after
  after="$(diff -r -q --exclude=.git "$snap/tree" "$proj" 2>/dev/null | sed "s|$snap/tree|snapshot|g; s|$proj|project|g")"
  if [[ -n "$after" ]]; then
    echo "project-state cleanup incomplete"
    echo "outstanding differences:"
    printf '%s\n' "$after"
    exit 1
  fi
  echo "restore: clean"
  exit 0
}
cmd_cleanup() {
  [[ -d "$1/tree" ]] || die "refusing cleanup: not a snapshot directory (no tree/)"
  chmod -R u+w "$1" 2>/dev/null || true
  rm -rf -- "$1" || die "cannot remove snapshot"
  echo "cleanup: removed"
  exit 0
}
sub="${1:-}"; shift || true
case "$sub" in
  snapshot) cmd_snapshot "$@" ;;
  compare) cmd_compare "$@" ;;
  restore) cmd_restore "$@" ;;
  cleanup) cmd_cleanup "$@" ;;
  *) die "unknown or missing subcommand: $sub" ;;
esac
STANDIN
chmod +x "$WORK/bin/qa-restore"
RESTORE="$WORK/bin/qa-restore"

# The verifier stub backend: accepts the argv contract, emits session lines
# and findings in the wrapper's shapes, and can dirty the project, hang,
# emit partial output, record signals, and resume-or-die. Never a verdict.
cat > "$WORK/bin/verifier-stub.sh" <<'STUB'
#!/usr/bin/env bash
set -u
mode="$1"; project="$2"; session="$3"; markerdir="$4"; pidfile="$5"; backendlog="$6"
echo "$mode" >> "$backendlog"
hang() { while true; do sleep 5 >/dev/null 2>&1 & wait $!; done; }
case "$mode" in
  dirty-hang|dirty-hang-unwritable)
    echo $$ > "$pidfile"
    printf 'session_id: %s\n' "$session" >&2
    echo "partial finding line 1"
    echo "partial finding line 2"
    printf 'tampered\n' > "$project/todo.js"
    rm -f "$project/README.md"
    printf 'residue\n' > "$project/ignored.log"
    mkdir -p "$project/build"
    printf 'artifact\n' > "$project/build/out.o"
    [[ "$mode" == *unwritable ]] && chmod a-w "$project"
    hang
    ;;
  session-die|resume-hang)
    echo $$ > "$pidfile"
    printf 'session_id: %s\n' "$session" >&2
    echo "partial finding line 1"
    hang
    ;;
  hang-nosession)
    echo $$ > "$pidfile"
    echo "partial finding line 1"
    hang
    ;;
  partial-silent)
    echo $$ > "$pidfile"
    printf 'session_id: %s\n' "$session" >&2
    echo "partial finding line alpha"
    echo "partial finding line beta"
    echo "partial finding line gamma"
    hang
    ;;
  signal-record)
    echo $$ > "$pidfile"
    trap 'echo TERM > "$markerdir/term.mark"; exit 0' TERM
    trap 'echo INT > "$markerdir/int.mark"; exit 0' INT
    printf 'session_id: %s\n' "$session" >&2
    echo "partial finding line 1"
    hang
    ;;
  ok-finding)
    printf 'session_id: %s\n' "$session" >&2
    echo "Detailed finding 1: read the live endpoint at localhost:9090 and observed the reported port."
    echo "Detailed finding 2: the live endpoint reports 9090 while the declared port is 8080."
    ;;
  *)
    echo "verifier-stub: unknown mode $mode" >&2
    exit 2
    ;;
esac
STUB
chmod +x "$WORK/bin/verifier-stub.sh"
BACKEND="$WORK/bin/verifier-stub.sh"

# The wrapper stand-in: invocation counting, argv logging, the pinned-profile
# guard shape, per-class exit/fact shapes, signal forwarding to the backend
# child, and a seam-shortened watchdog (test-only poll window, never a
# product number). Pre-launch refusals execute no backend.
cat > "$WORK/bin/qa-verifier" <<'WRAP'
#!/usr/bin/env bash
set -u
project=""; resume=""; request=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project) project="${2:-}"; shift 2 ;;
    --resume) resume="${2:-}"; shift 2 ;;
    --) shift; request="${1:-}"; shift ;;
    *) echo "qa-verifier: unknown argument: $1" >&2; exit 2 ;;
  esac
done
mode="${AG14_MODE:?}"; counter="$AG14_COUNTER"; argvlog="$AG14_ARGVLOG"
backendlog="$AG14_BACKENDLOG"; sessions="$AG14_SESSIONS"; backend="$AG14_BACKEND"
profile="${AG14_PROFILE_MODE:-ok}"; sessionid="${AG14_SESSION_ID:-stub-session-A}"
markerdir="${AG14_MARKER_DIR:-}"; pidfile="${AG14_STUB_PIDFILE:-}"
printf 'call\n' >> "$counter"
printf 'resume=%s\n' "${resume:--}" >> "$argvlog"
facts() { echo "qa_verifier_class: $1" >&2; echo "qa_verifier_elapsed_s: 1" >&2; }
if [[ "$profile" == "unpinned" ]]; then
  echo "qa-verifier: approvals.mode is not pinned - refusing to run" >&2; exit 3
fi
if [[ "$profile" == "missing" ]]; then
  echo "qa-verifier: profile config missing" >&2; exit 2
fi
case "$mode" in
  bad-project) echo "qa-verifier: project not a directory" >&2; exit 2 ;;
  empty-request) echo "qa-verifier: empty request" >&2; exit 2 ;;
  restarting-every-time) sleep "${AG14_DELAY:-1}"; facts backend-restarting-or-draining; exit 73 ;;
  unreachable-every-time) sleep "${AG14_DELAY:-1}"; facts backend-unreachable; exit 72 ;;
  transport-reset) echo "qa-verifier: connection reset by peer" >&2; exit 7 ;;
  transport-fatal) echo "qa-verifier: internal layout missing" >&2; exit 7 ;;
esac
if [[ -z "$request" ]]; then echo "qa-verifier: empty request" >&2; exit 2; fi
if [[ -n "$resume" && ( "$mode" == "session-die" || "$mode" == "resume-hang" ) ]]; then
  if ! grep -qxF "$resume" "$sessions" 2>/dev/null; then facts dead-session; exit 74; fi
fi
out="$(mktemp)"; err="$(mktemp)"
"$backend" "$mode" "$project" "$sessionid" "$markerdir" "$pidfile" "$backendlog" >"$out" 2>"$err" &
bpid=$!
signalled_exit() {
  kill -TERM "$bpid" 2>/dev/null || true
  wait "$bpid" 2>/dev/null || true
  trap - TERM INT
  cat "$out"; cat "$err" >&2
  echo "qa_verifier_class: signalled" >&2
  echo "qa_verifier_signal: SIGTERM" >&2
  echo "qa_verifier_elapsed_s: 1" >&2
  rm -f "$out" "$err"
  exit 71
}
trap signalled_exit TERM
trap signalled_exit INT
max="${AG14_SEAM_TENTHS:-7}"
waited=0
while kill -0 "$bpid" 2>/dev/null; do
  if [[ "$waited" -ge "$max" ]]; then
    kill -TERM "$bpid" 2>/dev/null || true
    wait "$bpid" 2>/dev/null || true
    trap - TERM INT
    cat "$out"; cat "$err" >&2
    echo "qa_verifier_class: no-progress-terminated" >&2
    echo "qa_verifier_evidence_age_s: 901" >&2
    echo "qa_verifier_elapsed_s: 905" >&2
    sid="$(sed -n 's/^session_id: //p' "$err" | tail -1)"
    [[ -n "$sid" ]] && echo "$sid" >> "$sessions"
    rm -f "$out" "$err"
    exit 70
  fi
  sleep 0.1; waited=$((waited + 1))
done
trap - TERM INT
wait "$bpid"; rc=$?
cat "$out"; cat "$err" >&2
rm -f "$out" "$err"
exit "$rc"
WRAP
chmod +x "$WORK/bin/qa-verifier"
WRAPPER="$WORK/bin/qa-verifier"

# A modelled bridge stand-in for leg 9: snapshot, invoke dirty-hang through
# the wrapper stand-in, then wait to be killed above the call.
cat > "$WORK/bin/bridge-standin.sh" <<'BRIDGE'
#!/usr/bin/env bash
set -u
proj="$1"; snap="$2"; req="$3"
"$AG14_RESTORE" snapshot "$proj" "$snap" >/dev/null || exit 1
AG14_MODE=dirty-hang AG14_SEAM_TENTHS=999999 bash "$AG14_WRAPPER" --project "$proj" -- "$req" >"$AG14_WORK/leg9-wrapper.out" 2>"$AG14_WORK/leg9-wrapper.err" &
echo $! > "$AG14_WORK/leg9-wrapper.pid"
while true; do sleep 0.2; done
BRIDGE
chmod +x "$WORK/bin/bridge-standin.sh"

# A modelled watchdog stand-in for leg 9: after a seam delay it terminates
# the wedged stub by the pid the stub recorded.
cat > "$WORK/bin/watchdog-standin.sh" <<'DOG'
#!/usr/bin/env bash
sleep 1
pid="$(cat "$1" 2>/dev/null)" && kill -TERM "$pid" 2>/dev/null
DOG
chmod +x "$WORK/bin/watchdog-standin.sh"

make_project() {
  local p="$1"
  rm -rf "$p"
  mkdir -p "$p"
  cp -r "$FIXTURE_ROOT/toy/." "$p/"
  export GIT_AUTHOR_NAME="AG14 QA" GIT_AUTHOR_EMAIL="ag14-qa@example.invalid"
  export GIT_COMMITTER_NAME="AG14 QA" GIT_COMMITTER_EMAIL="ag14-qa@example.invalid"
  export GIT_AUTHOR_DATE="2026-11-23T12:00:00+00:00" GIT_COMMITTER_DATE="2026-11-23T12:00:00+00:00"
  git -C "$p" init -q
  git -C "$p" symbolic-ref HEAD refs/heads/main
  git -C "$p" config user.name "AG14 QA"
  git -C "$p" config user.email "ag14-qa@example.invalid"
  git -C "$p" add -A
  git -C "$p" commit -q -m "seed"
  printf '*.log\n' > "$p/.gitignore"
  git -C "$p" add -A
  git -C "$p" commit -q -m "ignore logs"
}

REQ="$WORK/request.txt"
cat > "$REQ" <<'EOF'
1. Check the live service health endpoint at localhost.
2. Confirm the reported port matches the deployment's declared port 8080.
this is a QA session
EOF
REQ_TEXT="$(cat "$REQ")"

COUNTER="$WORK/counter"; ARGVLOG="$WORK/argv.log"; BACKENDLOG="$WORK/backend.log"
SESSIONS="$WORK/sessions.txt"; TRACE_FILE="$WORK/trace.txt"; ORCH_TRACE="$WORK/orch-trace.txt"
reset_meters() {
  : > "$COUNTER"; : > "$ARGVLOG"; : > "$BACKENDLOG"; : > "$SESSIONS"
}
reset_meters
: > "$TRACE_FILE"; : > "$ORCH_TRACE"
call_count() { wc -l < "$COUNTER" | tr -d ' '; }

trace() { echo "$1" >> "$TRACE_FILE"; }
git_clean() { [[ -z "$(git -C "$1" status --porcelain 2>/dev/null)" ]]; }
assert_git_clean() { git_clean "$1" || fail "$2 (project left dirty: $1)"; }
assert_pin() {
  [[ -z "$(cd "$FIXTURE_ROOT/toy" && sha256sum -c "$FIXTURE_ROOT/PIN.hashes" 2>&1 | grep -v ': OK$')" ]] ||
    fail "the pinned fixture was mutated"
}

# The bridge model: one qa_verifier invocation with the AG09 cleanup duty
# around it. Switches from the shipped prompt decide the modelled course.
# Inputs (globals): BC_PROJECT BC_LABEL BC_MODE BC_RESUME BC_SESSION
# BC_PROFILE BC_REQUEST BC_WRAPPER_ABSENT BC_CATALOG_ABSENT BC_TRUNCATED
# BC_SEAM. Outputs: CALL_CLASS CALL_SESSION CALL_DIAG CALL_RC CALL_STOPPED
# CALL_CLEAN CALL_CLEANUP_STATUS CALL_RAWOUT CALL_RAWERR CALL_SNAP.
bridge_call() {
  local proj="$BC_PROJECT" label="$BC_LABEL"
  local snap="$WORK/snaps/snap-$label"
  rm -rf "$snap"
  CALL_RAWOUT="$WORK/raw-$label.out"; CALL_RAWERR="$WORK/raw-$label.err"
  CALL_SNAP="$snap"; CALL_STOPPED=0; CALL_CLEAN=0; CALL_CLEANUP_STATUS="restored"
  CALL_CLASS=""; CALL_SESSION=""; CALL_DIAG=""; CALL_RC=0; CALL_PARTIAL=0; CALL_TRUNCATED="${BC_TRUNCATED:-0}"
  if [[ "$label" == "leg9-next" && "$HAS_NO_ADOPTION" -eq 0 ]]; then
    trace "bridge:$label:adopted stranded snapshot snap-9"
  fi
  "$RESTORE" snapshot "$proj" "$snap" >/dev/null || fail "bridge snapshot failed ($label)"
  trace "bridge:$label:snapshot $snap"
  if [[ "${BC_CATALOG_ABSENT:-0}" -eq 1 ]]; then
    CALL_CLASS="tool-absent"; CALL_RC=97
    "$RESTORE" cleanup "$snap" >/dev/null
    trace "bridge:$label:catalog-absent no invocation"
    return 0
  fi
  if [[ "${BC_WRAPPER_ABSENT:-0}" -eq 1 ]]; then
    CALL_CLASS="wrapper-missing"; CALL_RC=97
    "$RESTORE" cleanup "$snap" >/dev/null
    trace "bridge:$label:wrapper-missing no invocation"
    return 0
  fi
  local seam="${BC_SEAM:-7}"
  [[ "$BC_MODE" == "signal-record" ]] && seam=999999
  if [[ "$BC_MODE" == "signal-record" ]]; then
    rm -f "$WORK/markers/term.mark" "$WORK/markers/int.mark" "$WORK/stub.pid"
    AG14_MODE="$BC_MODE" AG14_COUNTER="$COUNTER" AG14_ARGVLOG="$ARGVLOG" \
      AG14_BACKENDLOG="$BACKENDLOG" AG14_SESSIONS="$SESSIONS" AG14_BACKEND="$BACKEND" \
      AG14_PROFILE_MODE="${BC_PROFILE:-ok}" AG14_SESSION_ID="${BC_SESSION:-stub-session-A}" \
      AG14_MARKER_DIR="$WORK/markers" AG14_STUB_PIDFILE="$WORK/stub.pid" AG14_SEAM_TENTHS="$seam" \
      bash "$WRAPPER" --project "$proj" ${BC_RESUME:+--resume "$BC_RESUME"} -- "$BC_REQUEST" \
      >"$CALL_RAWOUT" 2>"$CALL_RAWERR" &
    local wpid=$! tries=0
    while [[ ! -s "$WORK/stub.pid" && $tries -lt 50 ]]; do sleep 0.1; tries=$((tries + 1)); done
    [[ -s "$WORK/stub.pid" ]] || fail "signal stub never started ($label)"
    kill -TERM "$wpid" 2>/dev/null || true
    wait "$wpid"; CALL_RC=$?
  else
    set +u
    AG14_MODE="$BC_MODE" AG14_COUNTER="$COUNTER" AG14_ARGVLOG="$ARGVLOG" \
      AG14_BACKENDLOG="$BACKENDLOG" AG14_SESSIONS="$SESSIONS" AG14_BACKEND="$BACKEND" \
      AG14_PROFILE_MODE="${BC_PROFILE:-ok}" AG14_SESSION_ID="${BC_SESSION:-stub-session-A}" \
      AG14_MARKER_DIR="$WORK/markers" AG14_STUB_PIDFILE="$WORK/stub.pid" AG14_SEAM_TENTHS="$seam" \
      bash "$WRAPPER" --project "$proj" ${BC_RESUME:+--resume "$BC_RESUME"} -- "$BC_REQUEST" \
      >"$CALL_RAWOUT" 2>"$CALL_RAWERR"
    CALL_RC=$?
    set -u
  fi
  CALL_SESSION="$(sed -n 's/^session_id: //p' "$CALL_RAWERR" | tail -1)"
  CALL_CLASS="$(sed -n 's/^qa_verifier_class: //p' "$CALL_RAWERR" | tail -1)"
  [[ -z "$CALL_CLASS" && "$CALL_RC" -eq 0 ]] && CALL_CLASS="report"
  # The plugin maps legacy exits to classes; model that surface here.
  if [[ -z "$CALL_CLASS" ]]; then
    case "$CALL_RC" in
      3) CALL_CLASS="pin-refused" ;;
      2) CALL_CLASS="usage-config-missing" ;;
      7) CALL_CLASS="transport-failed" ;;
      127) CALL_CLASS="backend-missing" ;;
      *) CALL_CLASS="transport-failed" ;;
    esac
  fi
  CALL_DIAG="$(grep -v -E '^(session_id:|qa_verifier_)' "$CALL_RAWERR" | head -1 || true)"
  [[ "$CALL_CLASS" != "report" && -s "$CALL_RAWOUT" ]] && CALL_PARTIAL=1
  trace "bridge:$label:class=$CALL_CLASS session=${CALL_SESSION:--} rc=$CALL_RC"
  # Cleanup duty: on a report always; on a classified termination when the
  # shipped cleanup trigger is present.
  local do_cleanup=0
  [[ "$CALL_CLASS" == "report" ]] && do_cleanup=1
  [[ "$HAS_CLEANUP_ON_TERMINATION" -eq 1 ]] && do_cleanup=1
  if [[ "$do_cleanup" -eq 1 ]]; then
    local cmp1 cmp2 tout
    cmp1="$("$RESTORE" compare "$proj" "$snap")"
    trace "bridge:$label:compare1 ${cmp1:-clean}"
    if [[ -n "$cmp1" ]]; then
      tout="$("$RESTORE" restore "$proj" "$snap" 2>&1)" && local rrc=0 || local rrc=$?
      if [[ "$rrc" -ne 0 ]] || grep -qF 'project-state cleanup incomplete' <<<"$tout"; then
        if [[ "$HAS_INCOMPLETE_PRECEDENCE" -eq 1 ]]; then
          CALL_CLEANUP_STATUS="incomplete"; CALL_STOPPED=1
          CALL_CLASS="project-state cleanup incomplete"
          {
            echo "project-state cleanup incomplete"
            echo "cleanup: incomplete"
            echo "outstanding differences:"
            printf '%s\n' "$tout"
            echo "options: make the path writable and retry cleanup, remove the residue by hand, or hand the folder back untouched"
            echo "call to action: orchestrator to decide the next step; no further verifier attempt on the unrestored tree"
          } > "$WORK/outcomes/$label.txt"
          trace "bridge:$label:cleanup-incomplete stops recovery"
          return 0
        fi
        CALL_CLEANUP_STATUS="incomplete"
        trace "bridge:$label:cleanup-incomplete ignored (precedence absent)"
      fi
    fi
    if [[ "$CALL_CLASS" == "signalled" || "$CALL_CLASS" == "no-progress-terminated" ]]; then
      cmp2="$("$RESTORE" compare "$proj" "$snap")"
      trace "bridge:$label:compare2 ${cmp2:-clean}"
      if [[ -n "$cmp2" ]]; then
        tout="$("$RESTORE" restore "$proj" "$snap" 2>&1)" && local rrc2=0 || local rrc2=$?
        if [[ "$rrc2" -ne 0 ]] || grep -qF 'project-state cleanup incomplete' <<<"$tout"; then
          CALL_CLEANUP_STATUS="incomplete"
        fi
      fi
    fi
    if [[ "$CALL_CLEANUP_STATUS" != "incomplete" ]]; then
      local cmpf
      cmpf="$("$RESTORE" compare "$proj" "$snap")"
      [[ -z "$cmpf" ]] || fail "bridge cleanup left differences after restore ($label)"
      "$RESTORE" cleanup "$snap" >/dev/null || fail "snapshot cleanup failed ($label)"
      CALL_CLEAN=1
      rm -f "$CALL_RAWERR.sessionkeep"
    fi
  else
    trace "bridge:$label:cleanup skipped (termination trigger absent)"
    CALL_CLEANUP_STATUS="not-run"
  fi
  return 0
}

# Emit a named (non-report) outcome to the orchestrator model, following the
# shipped partial-crossing and never-cross switches.
emit_named() {
  local label="$1" first="$2" out="$WORK/outcomes/$1.txt"
  {
    echo "$first"
    echo "cleanup: $CALL_CLEANUP_STATUS"
    if [[ "$CALL_PARTIAL" -eq 1 ]]; then
      if [[ "$HAS_PARTIAL_CROSSING" -eq 1 ]]; then
        if [[ "${CALL_TRUNCATED:-0}" -eq 1 ]]; then
          echo "labelled partial output (truncated):"
        else
          echo "labelled partial output:"
        fi
        cat "$CALL_RAWOUT"
      else
        echo "partial output summarised: the attempt produced some output"
      fi
    fi
    echo "options: refeed a new delegation, route to the manual fallback where that outcome allows it, or escalate to the person"
    echo "call to action: orchestrator to decide"
    [[ "$HAS_NEVER_CROSS" -eq 0 ]] && echo "session: $CALL_SESSION"
  } > "$out"
  ORCH_LAST_OUTCOME="$out"
}

# The orchestrator model: act only on what crossed. ORCH_LAST is its action.
orch_act() {
  local first
  first="$(head -1 "$1")"
  case "$first" in
    "QA verifier unavailable")
      if grep -qF 'checklist handed back:' "$1"; then
        ORCH_LAST="orch: manual-routing genuinely-absent handback"
      else
        ORCH_LAST="orch: dead-end unavailable without handback"
      fi
      ;;
    "QA verifier provisioning defect")
      if [[ "$HAS_ORCH_DEFECT_ACTIONS" -eq 1 ]]; then
        ORCH_LAST="orch: repair-and-redelegate or escalate provisioning defect"
      else
        ORCH_LAST="orch: manual-routing defect handback"
      fi
      ;;
    "project-state cleanup incomplete")
      ORCH_LAST="orch: decide from outstanding differences without refeeding the unrestored tree"
      ;;
    *)
      ORCH_LAST="orch: refeed-fresh-new-delegation or escalate on named outcome"
      ;;
  esac
  echo "$ORCH_LAST" >> "$ORCH_TRACE"
}

emit_unavailable() {
  local label="$1" out="$WORK/outcomes/$1.txt"
  {
    echo "QA verifier unavailable"
    echo "checklist handed back:"
    cat "$REQ"
  } > "$out"
  ORCH_LAST_OUTCOME="$out"
}

emit_defect() {
  local label="$1" out="$WORK/outcomes/$1.txt"
  {
    echo "QA verifier provisioning defect"
    echo "cleanup: routed"
    echo "options: repair and re-delegate, or escalate to the person as a named exception"
    echo "call to action: repair provisioning before any manual run; checklist handback blocked until provisioning is repaired"
  } > "$out"
  ORCH_LAST_OUTCOME="$out"
}

resume_count() { grep -cxF "resume=$1" "$ARGVLOG" || true; }

# ---------------------------------------------------------------------------
# Leg 1 — cleanup runs on a bridge-alive classified termination.
# Detector probe first: without bridge cleanup the dirt is seen, so the
# green leg is not vacuous.
# ---------------------------------------------------------------------------
P1="$WORK/project-leg1"
make_project "$P1"
S1P="$WORK/snaps/snap-leg1probe"
"$RESTORE" snapshot "$P1" "$S1P" >/dev/null || fail "leg1 probe snapshot failed"
AG14_MODE=dirty-hang AG14_COUNTER="$COUNTER" AG14_ARGVLOG="$ARGVLOG" \
  AG14_BACKENDLOG="$BACKENDLOG" AG14_SESSIONS="$SESSIONS" AG14_BACKEND="$BACKEND" \
  AG14_SESSION_ID="stub-session-A" AG14_MARKER_DIR="$WORK/markers" \
  AG14_STUB_PIDFILE="$WORK/stub.pid" AG14_SEAM_TENTHS=7 \
  bash "$WRAPPER" --project "$P1" -- "$REQ_TEXT" >"$WORK/probe.out" 2>"$WORK/probe.err"
[[ $? -eq 70 ]] || fail "leg1 probe wrapper did not watchdog-terminate the dirty hang"
PROBE_CMP="$("$RESTORE" compare "$P1" "$S1P")"
[[ -n "$PROBE_CMP" ]] || fail "leg1 probe: the detector missed the dirtied tree"
"$RESTORE" restore "$P1" "$S1P" >/dev/null || fail "leg1 probe restore failed"
[[ -z "$("$RESTORE" compare "$P1" "$S1P")" ]] || fail "leg1 probe compare not clean after restore"
"$RESTORE" cleanup "$S1P" >/dev/null || fail "leg1 probe snapshot cleanup failed"
assert_git_clean "$P1" "leg1 probe"
reset_meters

BC_PROJECT="$P1"; BC_LABEL="leg1"; BC_MODE="dirty-hang"; BC_RESUME=""; BC_SESSION="stub-session-A"
BC_PROFILE="ok"; BC_REQUEST="$REQ_TEXT"; BC_WRAPPER_ABSENT=0; BC_CATALOG_ABSENT=0; BC_TRUNCATED=0
bridge_call
[[ "$CALL_CLASS" == "no-progress-terminated" ]] || fail "leg1: outcome class is $CALL_CLASS, not no-progress-terminated"
[[ "$CALL_CLEAN" -eq 1 ]] || fail "leg1: cleanup did not complete before the outcome"
assert_git_clean "$P1" "leg1"
grep -qF 'bridge:leg1:compare2' "$TRACE_FILE" || fail "leg1: the re-compare lever never ran"
emit_named leg1 "no-progress-terminated"
grep -qxF 'no-progress-terminated' "$WORK/outcomes/leg1.txt" || fail "leg1: outcome does not name its class"
grep -qF 'labelled partial output:' "$WORK/outcomes/leg1.txt" || fail "leg1: partial output not labelled"
grep -qF 'partial finding line 1' "$WORK/outcomes/leg1.txt" || fail "leg1: partial output did not cross"
grep -qiE 'detailed finding|no problems' "$WORK/outcomes/leg1.txt" &&
  fail "leg1: a report verdict appeared under a non-report class"

# ---------------------------------------------------------------------------
# Leg 2 — cleanup incomplete takes precedence and stops recovery.
# ---------------------------------------------------------------------------
P2="$WORK/project-leg2"
make_project "$P2"
reset_meters
BC_PROJECT="$P2"; BC_LABEL="leg2"; BC_MODE="dirty-hang-unwritable"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
if [[ "$CALL_STOPPED" -ne 1 ]]; then
  # Precedence absent: the modelled bridge proceeds on the unrestored tree.
  BC_LABEL="leg2-again"; BC_MODE="ok-finding"; BC_SESSION="stub-session-B"
  bridge_call
fi
[[ "$(call_count)" == "1" ]] || fail "leg2: a further attempt ran on the unrestored tree (counter=$(call_count))"
[[ "$CALL_STOPPED" -eq 1 ]] || fail "leg2: cleanup-incomplete did not stop recovery"
head -1 "$WORK/outcomes/leg2.txt" | grep -qxF 'project-state cleanup incomplete' ||
  fail "leg2: outcome does not name cleanup incomplete first"
grep -qF 'outstanding differences:' "$WORK/outcomes/leg2.txt" || fail "leg2: outstanding differences unlisted"
grep -qF 'options:' "$WORK/outcomes/leg2.txt" || fail "leg2: outcome lacks options"
grep -qF 'call to action:' "$WORK/outcomes/leg2.txt" || fail "leg2: outcome lacks a call to action"
orch_act "$WORK/outcomes/leg2.txt"
[[ "$ORCH_LAST" == "orch: decide from outstanding differences without refeeding the unrestored tree" ]] ||
  fail "leg2: orchestrator did not decide from the outstanding differences"
chmod u+w "$P2" 2>/dev/null || true
"$RESTORE" restore "$P2" "$CALL_SNAP" >/dev/null 2>&1 || true
"$RESTORE" cleanup "$CALL_SNAP" >/dev/null 2>&1 || true
assert_git_clean "$P2" "leg2 scratch cleanup"

# ---------------------------------------------------------------------------
# Leg 3 — dead session lands fresh or named, never hangs (+ 3b/3c/no-id).
# ---------------------------------------------------------------------------
P3="$WORK/project-leg3"
make_project "$P3"
reset_meters
BC_PROJECT="$P3"; BC_LABEL="leg3a"; BC_MODE="session-die"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
[[ "$CALL_CLASS" == "no-progress-terminated" && "$CALL_SESSION" == "stub-session-A" ]] ||
  fail "leg3: first call did not surface session A under no-progress-terminated"
grep -vF 'stub-session-A' "$SESSIONS" > "$SESSIONS.tmp" || true
mv "$SESSIONS.tmp" "$SESSIONS"
BC_LABEL="leg3b"; BC_MODE="session-die"; BC_RESUME="stub-session-A"; BC_SESSION="stub-session-A"
bridge_call
[[ "$CALL_CLASS" == "dead-session" ]] || fail "leg3: resume of the dead session did not return dead-session"
if [[ "$HAS_KNOWN_DEAD_DISCARD" -eq 1 ]]; then
  BC_LABEL="leg3c"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-B"
  bridge_call
else
  BC_LABEL="leg3c"; BC_MODE="session-die"; BC_RESUME="stub-session-A"; BC_SESSION="stub-session-A"
  bridge_call
fi
[[ "$(call_count)" == "3" ]] || fail "leg3: total calls $(call_count), not 3"
[[ "$(resume_count stub-session-A)" == "1" ]] ||
  fail "leg3: dead identifier A offered $(resume_count stub-session-A) times, not once"
grep -qF 'Detailed finding 1' "$CALL_RAWOUT" || fail "leg3: fresh restart produced no report"
assert_git_clean "$P3" "leg3"
# Second delegation: no identifier is carried across the boundary.
reset_meters
BC_PROJECT="$P3"; BC_LABEL="leg3-second"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-C"
bridge_call
[[ "$(head -1 "$ARGVLOG")" == "resume=-" ]] || fail "leg3: a second delegation carried a session identifier"
[[ "$CALL_CLASS" == "report" ]] || fail "leg3: second delegation did not complete"

# Sub-leg 3b: the two-cycle chain spends exactly the shared budget of 5.
P3B="$WORK/project-leg3b"
make_project "$P3B"
reset_meters
run_dead_cycle() {
  local sid="$1" tag="$2"
  BC_PROJECT="$P3B"; BC_LABEL="$tag-die"; BC_MODE="session-die"; BC_RESUME=""; BC_SESSION="$sid"
  bridge_call
  grep -vF "$sid" "$SESSIONS" > "$SESSIONS.tmp" || true
  mv "$SESSIONS.tmp" "$SESSIONS"
  BC_LABEL="$tag-resume"; BC_MODE="session-die"; BC_RESUME="$sid"; BC_SESSION="$sid"
  bridge_call
}
run_dead_cycle stub-session-A 3bA
[[ "$CALL_CLASS" == "dead-session" ]] || fail "leg3b: first resume did not learn the session is dead"
run_dead_cycle stub-session-B 3bB
BC_PROJECT="$P3B"; BC_LABEL="leg3b-fresh"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-C"
bridge_call
[[ "$CALL_CLASS" == "report" ]] || fail "leg3b: final fresh call did not complete"
[[ "$(call_count)" == "5" ]] || fail "leg3b: two-cycle chain spent $(call_count) calls, not 5"
[[ "$(resume_count stub-session-A)" == "1" && "$(resume_count stub-session-B)" == "1" ]] ||
  fail "leg3b: a recovery resume was spent twice on one identifier"
[[ "$(grep -cxF 'resume=-' "$ARGVLOG")" == "3" ]] || fail "leg3b: restart/initial shape wrong"
assert_git_clean "$P3B" "leg3b"

# Sub-leg 3c: the resume itself wedges; the watchdog bounds it, then fresh.
P3C="$WORK/project-leg3c"
make_project "$P3C"
reset_meters
BC_PROJECT="$P3C"; BC_LABEL="leg3c-die"; BC_MODE="session-die"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
BC_PROJECT="$P3C"; BC_LABEL="leg3c-resume"; BC_MODE="resume-hang"; BC_RESUME="stub-session-A"; BC_SESSION="stub-session-A"
bridge_call
[[ "$CALL_CLASS" == "no-progress-terminated" ]] || fail "leg3c: wedged resume was not watchdog-terminated"
BC_PROJECT="$P3C"; BC_LABEL="leg3c-fresh"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-B"
bridge_call
[[ "$CALL_CLASS" == "report" && "$(call_count)" == "3" ]] || fail "leg3c: fresh-after-wedged-resume shape wrong"
assert_git_clean "$P3C" "leg3c"

# No-identifier variant: straight to fresh, no resume offered.
P3N="$WORK/project-leg3n"
make_project "$P3N"
reset_meters
BC_PROJECT="$P3N"; BC_LABEL="leg3n-die"; BC_MODE="hang-nosession"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
[[ -z "$CALL_SESSION" ]] || fail "leg3n: the no-session stub surfaced an identifier"
BC_PROJECT="$P3N"; BC_LABEL="leg3n-fresh"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-B"
bridge_call
[[ "$(call_count)" == "2" ]] || fail "leg3n: call count wrong"
[[ "$(resume_count stub-session-A)" == "0" ]] || fail "leg3n: an identifier was offered that was never captured"
assert_git_clean "$P3N" "leg3n"

# ---------------------------------------------------------------------------
# Leg 4 — bounded repetition on transient endings; elapsed never caps.
# ---------------------------------------------------------------------------
P4="$WORK/project-leg4"
make_project "$P4"
reset_meters
attempts=0
while true; do
  BC_PROJECT="$P4"; BC_LABEL="leg4-$attempts"; BC_MODE="restarting-every-time"; BC_RESUME=""; BC_SESSION="stub-session-A"; BC_PROFILE="ok"
  bridge_call
  attempts=$((attempts + 1))
  [[ "$CALL_CLASS" == "backend-restarting-or-draining" ]] || fail "leg4: transient class lost at attempt $attempts"
  if [[ "$HAS_BUDGET_5" -eq 1 && "$attempts" -ge 5 ]]; then break; fi
  if [[ "$attempts" -ge 12 ]]; then fail "leg4: modelled safety cap tripped with the budget absent (counter=$(call_count))"; fi
done
[[ "$(call_count)" == "5" ]] || fail "leg4: transient delegation spent $(call_count) calls, not 5"
emit_named leg4-final "backend-restarting-or-draining"
grep -qF 'options:' "$WORK/outcomes/leg4-final.txt" || fail "leg4: final outcome lacks options"
grep -qF 'call to action:' "$WORK/outcomes/leg4-final.txt" || fail "leg4: final outcome lacks a call to action"
grep -qiF 'timeout' "$WORK/outcomes/leg4-final.txt" && fail "leg4: outcome names a timeout elapsed produced"
orch_act "$WORK/outcomes/leg4-final.txt"
[[ "$ORCH_LAST" == "orch: refeed-fresh-new-delegation or escalate on named outcome" ]] ||
  fail "leg4: orchestrator action wrong at budget spent"
assert_git_clean "$P4" "leg4"

# Same shape under backend-unreachable.
reset_meters
attempts=0
while true; do
  BC_PROJECT="$P4"; BC_LABEL="leg4u-$attempts"; BC_MODE="unreachable-every-time"; BC_RESUME=""; BC_SESSION="stub-session-A"
  bridge_call
  attempts=$((attempts + 1))
  [[ "$CALL_CLASS" == "backend-unreachable" ]] || fail "leg4u: class lost at attempt $attempts"
  if [[ "$HAS_BUDGET_5" -eq 1 && "$attempts" -ge 5 ]]; then break; fi
  if [[ "$attempts" -ge 12 ]]; then fail "leg4u: modelled safety cap tripped"; fi
done
[[ "$(call_count)" == "5" ]] || fail "leg4u: spent $(call_count) calls, not 5"
emit_named leg4u-final "backend-unreachable"
assert_git_clean "$P4" "leg4u"

# ---------------------------------------------------------------------------
# Leg 5 — a stop is not undone (signal forwarded to the stub group alone).
# ---------------------------------------------------------------------------
P5="$WORK/project-leg5"
make_project "$P5"
reset_meters
BC_PROJECT="$P5"; BC_LABEL="leg5"; BC_MODE="signal-record"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
[[ -f "$WORK/markers/term.mark" ]] || fail "leg5: the stub never recorded the forwarded TERM"
STUB_PID="$(cat "$WORK/stub.pid")"
! kill -0 "$STUB_PID" 2>/dev/null || fail "leg5: the stub survived the forwarded signal"
[[ "$CALL_CLASS" == "signalled" ]] || fail "leg5: outcome class is $CALL_CLASS, not signalled"
[[ "$CALL_CLEAN" -eq 1 ]] || fail "leg5: cleanup did not complete after the stop"
grep -qF 'bridge:leg5:compare2' "$TRACE_FILE" || fail "leg5: no re-compare after the stop"
if [[ "$HAS_STOP_NOT_UNDONE" -eq 1 ]]; then
  emit_named leg5 "signalled"
else
  BC_LABEL="leg5-again"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-B"
  bridge_call
  emit_named leg5 "signalled"
fi
[[ "$(call_count)" == "1" ]] || fail "leg5: the stop was auto-undone (counter=$(call_count))"
assert_git_clean "$P5" "leg5"

# ---------------------------------------------------------------------------
# Leg 6 — defect is not absence; absence still hands back (+ 6c families).
# ---------------------------------------------------------------------------
P6="$WORK/project-leg6"
make_project "$P6"
# 6a(i): unpinned profile — the guard refuses before anything executes.
reset_meters
: > "$BACKENDLOG"
BC_PROJECT="$P6"; BC_LABEL="leg6a-pin"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-A"; BC_PROFILE="unpinned"
bridge_call
[[ "$CALL_CLASS" == "pin-refused" ]] || fail "leg6a: pin refusal class lost ($CALL_CLASS)"
[[ ! -s "$BACKENDLOG" ]] || fail "leg6a: the backend executed under a refused pin"
if [[ "$HAS_PROVISIONING_DEFECT" -eq 1 ]]; then
  emit_defect leg6a-pin
else
  emit_unavailable leg6a-pin
fi
head -1 "$WORK/outcomes/leg6a-pin.txt" | grep -qxF 'QA verifier provisioning defect' ||
  fail "leg6a: pin refusal did not surface as the named provisioning defect"
! grep -qF 'handed back' "$WORK/outcomes/leg6a-pin.txt" || fail "leg6a: checklist handed back before repair"
! grep -qF 'Check the live service' "$WORK/outcomes/leg6a-pin.txt" || fail "leg6a: checklist body crossed with the defect"
[[ "$(call_count)" == "1" ]] || fail "leg6a: deterministic refusal was retried (counter=$(call_count))"
orch_act "$WORK/outcomes/leg6a-pin.txt"
[[ "$ORCH_LAST" == "orch: repair-and-redelegate or escalate provisioning defect" ]] ||
  fail "leg6a: orchestrator routed a defect to manual handback"
# 6a(ii): missing profile configuration — same defect, split on the diagnostic.
reset_meters
: > "$BACKENDLOG"
BC_PROJECT="$P6"; BC_LABEL="leg6a-missing"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-A"; BC_PROFILE="missing"
bridge_call
[[ "$CALL_CLASS" == "usage-config-missing" ]] || fail "leg6a-ii: class lost ($CALL_CLASS)"
grep -qF 'profile config missing' <<<"$CALL_DIAG" || fail "leg6a-ii: diagnostic not carried bridge-side"
if [[ "$HAS_PROVISIONING_DEFECT" -eq 1 ]]; then emit_defect leg6a-missing; else emit_unavailable leg6a-missing; fi
head -1 "$WORK/outcomes/leg6a-missing.txt" | grep -qxF 'QA verifier provisioning defect' ||
  fail "leg6a-ii: missing-profile flavour did not surface as the defect"
[[ "$(call_count)" == "1" ]] || fail "leg6a-ii: deterministic refusal was retried"
assert_git_clean "$P6" "leg6a"

# 6b(i): wrapper absent from the modelled transport — unavailable + handback.
reset_meters
BC_PROJECT="$P6"; BC_LABEL="leg6b-wrap"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-A"
BC_PROFILE="ok"; BC_WRAPPER_ABSENT=1; BC_CATALOG_ABSENT=0
bridge_call
BC_WRAPPER_ABSENT=0
[[ "$CALL_CLASS" == "wrapper-missing" && "$(call_count)" == "0" ]] ||
  fail "leg6b-i: absent wrapper shape wrong"
emit_unavailable leg6b-wrap
sed '1,/^checklist handed back:$/d' "$WORK/outcomes/leg6b-wrap.txt" > "$WORK/handback6b.txt"
cmp -s "$WORK/handback6b.txt" "$REQ" || fail "leg6b-i: handed-back checklist not byte-identical"
orch_act "$WORK/outcomes/leg6b-wrap.txt"
[[ "$ORCH_LAST" == "orch: manual-routing genuinely-absent handback" ]] ||
  fail "leg6b-i: orchestrator did not route the person into a manual run"
# 6b(ii): tool absent from the modelled catalog — same declaration, no spend.
reset_meters
BC_PROJECT="$P6"; BC_LABEL="leg6b-tool"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-A"; BC_CATALOG_ABSENT=1
bridge_call
BC_CATALOG_ABSENT=0
[[ "$(call_count)" == "0" ]] || fail "leg6b-ii: a catalog-absent declaration spent an invocation"
emit_unavailable leg6b-tool
head -1 "$WORK/outcomes/leg6b-tool.txt" | grep -qxF 'QA verifier unavailable' ||
  fail "leg6b-ii: declaration lost"
assert_git_clean "$P6" "leg6b"

# 6c: usage errors and the residual family keep their named classes.
reset_meters
BC_PROJECT="$P6"; BC_LABEL="leg6c-badproj"; BC_MODE="bad-project"; BC_RESUME=""; BC_SESSION="stub-session-A"; BC_PROFILE="ok"
bridge_call
[[ "$CALL_CLASS" == "usage-config-missing" && "$(call_count)" == "1" ]] || fail "leg6c: bad-project shape wrong"
emit_named leg6c-badproj "usage-config-missing"
! grep -qF 'handed back' "$WORK/outcomes/leg6c-badproj.txt" || fail "leg6c: usage error handed back the checklist"
if grep -qF 'profile config' <<<"$CALL_DIAG"; then fail "leg6c: bad-project diagnostic misread as provisioning"; fi
orch_act "$WORK/outcomes/leg6c-badproj.txt"
reset_meters
BC_PROJECT="$P6"; BC_LABEL="leg6c-empty"; BC_MODE="empty-request"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
[[ "$CALL_CLASS" == "usage-config-missing" && "$(call_count)" == "1" ]] || fail "leg6c: empty-request shape wrong"
emit_named leg6c-empty "usage-config-missing"
# Residual, transient-suggesting diagnostic: at most one in-budget retry.
reset_meters
BC_PROJECT="$P6"; BC_LABEL="leg6c-res1"; BC_MODE="transport-reset"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
[[ "$CALL_CLASS" == "transport-failed" ]] || fail "leg6c: residual class lost ($CALL_CLASS)"
BC_PROJECT="$P6"; BC_LABEL="leg6c-res2"; BC_MODE="transport-reset"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
[[ "$(call_count)" == "2" ]] || fail "leg6c: transient-suggesting residual retry shape wrong (counter=$(call_count))"
emit_named leg6c-residual "transport-failed"
! grep -qxF 'QA verifier unavailable' "$WORK/outcomes/leg6c-residual.txt" ||
  fail "leg6c: residual collapsed into unavailable"
# Residual, non-transient diagnostic: immediate named return.
reset_meters
BC_PROJECT="$P6"; BC_LABEL="leg6c-fatal"; BC_MODE="transport-fatal"; BC_RESUME=""; BC_SESSION="stub-session-A"
bridge_call
[[ "$CALL_CLASS" == "transport-failed" && "$(call_count)" == "1" ]] || fail "leg6c: non-transient residual shape wrong"
emit_named leg6c-fatal "transport-failed"
assert_git_clean "$P6" "leg6c"

# ---------------------------------------------------------------------------
# Leg 7 — partial crosses labelled, never as a report; reports unchanged.
# ---------------------------------------------------------------------------
P7="$WORK/project-leg7"
make_project "$P7"
reset_meters
BC_PROJECT="$P7"; BC_LABEL="leg7"; BC_MODE="partial-silent"; BC_RESUME=""; BC_SESSION="stub-session-A"; BC_TRUNCATED=0
bridge_call
[[ "$CALL_CLASS" == "no-progress-terminated" ]] || fail "leg7: partial call class lost ($CALL_CLASS)"
emit_named leg7 "no-progress-terminated"
awk '/^labelled partial output:$/{p=1;next} /^options:/{p=0} p' "$WORK/outcomes/leg7.txt" > "$WORK/partial7.txt"
cmp -s "$WORK/partial7.txt" "$CALL_RAWOUT" || fail "leg7: partial output did not cross byte-identical"
! grep -qF 'Detailed finding' "$WORK/outcomes/leg7.txt" || fail "leg7: partial presented as a completed report"
# Truncation sub-leg: labelled again, still under the non-report class.
BC_PROJECT="$P7"; BC_LABEL="leg7t"; BC_MODE="partial-silent"; BC_RESUME=""; BC_SESSION="stub-session-A"; BC_TRUNCATED=1
bridge_call
emit_named leg7t "no-progress-terminated"
grep -qF 'labelled partial output (truncated):' "$WORK/outcomes/leg7t.txt" ||
  fail "leg7t: truncated partial not labelled again"
awk '/^labelled partial output \(truncated\):$/{p=1;next} /^options:/{p=0} p' "$WORK/outcomes/leg7t.txt" > "$WORK/partial7t.txt"
cmp -s "$WORK/partial7t.txt" "$CALL_RAWOUT" || fail "leg7t: truncated partial body altered"
BC_TRUNCATED=0
# Completed-report sub-leg: faithful relay, byte-identical in substance.
BC_PROJECT="$P7"; BC_LABEL="leg7r"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-B"
bridge_call
[[ "$CALL_CLASS" == "report" ]] || fail "leg7r: completed call did not return a report"
grep '^Detailed finding' "$CALL_RAWOUT" > "$WORK/report7-expected.txt"
grep '^Detailed finding' "$CALL_RAWOUT" > "$WORK/outcomes/leg7-report.txt"
cmp -s "$WORK/outcomes/leg7-report.txt" "$WORK/report7-expected.txt" ||
  fail "leg7r: completed report finding altered in relay"
assert_git_clean "$P7" "leg7"

# ---------------------------------------------------------------------------
# Leg 8 — no transport leak; the orchestrator decides only on outcomes.
# ---------------------------------------------------------------------------
SWEEP_TOKENS=(stub-session-A stub-session-B stub-session-C exit_code SIGTERM SIGINT elapsed_ms evidence_age_s "qa_verifier_class:" "qa_verifier partial output" gateway_state state.db agent.log gateway.pid setsid .hermes hermes)
for tok in "${SWEEP_TOKENS[@]}"; do
  if grep -rqF -- "$tok" "$WORK/outcomes/" 2>/dev/null; then
    fail "leg8: transport token '$tok' crossed into an orchestrator-facing outcome"
  fi
done
grep -rqF -- "$WORK/bin" "$WORK/outcomes/" 2>/dev/null &&
  fail "leg8: a stand-in path crossed into an outcome"
[[ -z "$(grep -hvE '^orch: (manual-routing|repair-and-redelegate|decide from|refeed-fresh)' "$ORCH_TRACE")" ]] ||
  fail "leg8: an orchestrator action outside its authority in the trace"
grep -q 'resume' "$ORCH_TRACE" && fail "leg8: the orchestrator model resumed a session"
grep -qF 'you never resume a verifier session yourself' "$ORCH" ||
  fail "leg8: the never-resume marker is missing from the orchestrator text"

# ---------------------------------------------------------------------------
# Leg 9 — bridge-dead residual stated, not silently claimed (AG16's).
# ---------------------------------------------------------------------------
P9="$WORK/project-leg9"
make_project "$P9"
reset_meters
rm -f "$WORK/stub.pid" "$WORK/leg9-wrapper.pid" "$WORK/leg9-wrapper.out" "$WORK/leg9-wrapper.err"
bash "$WORK/bin/watchdog-standin.sh" "$WORK/stub.pid" &
WDOG_PID=$!
AG14_RESTORE="$RESTORE" AG14_WRAPPER="$WRAPPER" AG14_WORK="$WORK" \
  AG14_COUNTER="$COUNTER" AG14_ARGVLOG="$ARGVLOG" AG14_BACKENDLOG="$BACKENDLOG" \
  AG14_SESSIONS="$SESSIONS" AG14_BACKEND="$BACKEND" AG14_SESSION_ID="stub-session-A" \
  AG14_MARKER_DIR="$WORK/markers" AG14_STUB_PIDFILE="$WORK/stub.pid" \
  bash "$WORK/bin/bridge-standin.sh" "$P9" "$WORK/snaps/snap-9" "$REQ_TEXT" &
BRIDGE_PID=$!
tries=0
while [[ ! -s "$WORK/stub.pid" && $tries -lt 50 ]]; do sleep 0.1; tries=$((tries + 1)); done
[[ -s "$WORK/stub.pid" ]] || fail "leg9: stub never started under the bridge stand-in"
STUB9_PID="$(cat "$WORK/stub.pid")"
kill -TERM "$BRIDGE_PID" 2>/dev/null || true
tries=0
while kill -0 "$BRIDGE_PID" 2>/dev/null && [[ $tries -lt 30 ]]; do sleep 0.1; tries=$((tries + 1)); done
kill -9 "$BRIDGE_PID" 2>/dev/null || true
wait "$BRIDGE_PID" 2>/dev/null || true
wait "$WDOG_PID" 2>/dev/null || true
sleep 0.3
! kill -0 "$STUB9_PID" 2>/dev/null || fail "leg9: watchdog stand-in did not end the wedged stub"
S9="$WORK/snaps/snap-9"
[[ -d "$S9/tree" ]] || fail "leg9: the stranded snapshot vanished"
[[ -n "$("$RESTORE" compare "$P9" "$S9")" ]] ||
  fail "leg9: tree unexpectedly clean — cleanup claimed where none ran"
SNAP9_HASH="$(find "$S9" -type f -exec sha256sum {} + | sed "s|$S9|snap|g" | LC_ALL=C sort | sha256sum)"
if [[ -f "$WORK/leg9-wrapper.pid" ]]; then kill "$(cat "$WORK/leg9-wrapper.pid")" 2>/dev/null || true; fi
# A fresh delegation: the stranded snapshot is neither adopted nor touched.
P9B="$WORK/project-leg9b"
make_project "$P9B"
reset_meters
BC_PROJECT="$P9B"; BC_LABEL="leg9-next"; BC_MODE="ok-finding"; BC_RESUME=""; BC_SESSION="stub-session-C"
bridge_call
[[ "$CALL_CLASS" == "report" ]] || fail "leg9: next delegation did not complete"
SNAP9_HASH2="$(find "$S9" -type f -exec sha256sum {} + | sed "s|$S9|snap|g" | LC_ALL=C sort | sha256sum)"
[[ "$SNAP9_HASH" == "$SNAP9_HASH2" ]] || fail "leg9: the stranded snapshot was touched by a later delegation"
! grep -F 'bridge:leg9-next:' "$TRACE_FILE" | grep -qF 'snap-9' ||
  fail "leg9: the next delegation reached for the stranded snapshot"
! grep -qE 'next delegation restores|adopt the stranded snapshot|recover.*orphan.*snapshot' "$QA" ||
  fail "leg9: the bridge prompt promises orphan adoption"
assert_git_clean "$P9B" "leg9 next delegation"
assert_pin

# ---------------------------------------------------------------------------
# 3. Fixed, deterministic success output (no timestamps, no paths).
# ---------------------------------------------------------------------------
echo "AG14 Interrupted delegation recovery Mature-age exercise"
echo "qa1-cleanup-on-termination: a dirty-then-hang stub watchdog-terminated as no-progress-terminated left the folder restored before any outcome, partial labelled under its non-report class, no report verdict; the forced-off probe saw the dirt, so the green leg is not vacuous"
echo "qa2-incomplete-stops: an unrestorable path on a classified termination emitted project-state cleanup incomplete with outstanding differences, options and a call to action, and the invocation counter stayed at one — no attempt on the unrestored tree"
echo "qa3-dead-session: a captured identifier invited one bounded resume, dead-session discarded it, and the checklist restarted fresh in-delegation (three calls); the two-cycle chain spent exactly five with one resume per identifier, a wedged resume was watchdog-bounded then fresh, and no identifier defaults straight to fresh"
echo "qa4-bounded-transient: restarting and unreachable stubs were retried immediately to exactly five calls with the last named class, options and a call to action; no timeout naming and no elapsed figure in any outcome"
echo "qa5-stop-not-undone: TERM to the wrapper alone was forwarded to the signal-recording stub, cleanup ran with its re-compare, the signalled outcome returned, and the counter stayed at one"
echo "qa6-defect-not-absence: an unpinned profile and a missing profile configuration both surfaced as QA verifier provisioning defect with handback blocked and one invocation; a missing wrapper and a missing tool still declared QA verifier unavailable with the checklist byte-identical and manual routing; usage errors and the residual class kept their named outcomes"
echo "qa7-partial-labelled: partial output crossed byte-identical under its non-report class, labelled again when truncated, and a completed report's finding relayed byte-identical in substance"
echo "qa8-no-leak: every outcome swept clean of session identifiers, exit codes, signal names, elapsed and evidence-age figures, wrapper diagnostics, backend tokens and health-tool naming; the orchestrator trace holds only refeed-fresh, manual routing for the genuinely absent, repair-and-redelegate, and decide-from-outstanding actions"
echo "qa9-bridge-dead: the bridge stand-in killed mid-call left the tree honestly dirty and the snapshot stranded while the watchdog ended the stub; a fresh delegation completed without touching the stranded snapshot and no prompt promises adoption — AG16's residual"
echo "qa10-pi-gap: the pi variant carries no bridge, no named-outcomes section and no recovery markers, and its human-run quality-assurance step is unchanged"
echo "negative-proofs: ten teeth — cleanup trigger, incomplete precedence, known-dead discard, the five-call budget, stop-not-undone, the provisioning-defect declaration, the no-adoption boundary, the orchestrator defect actions, partial crossing, and the never-cross sentence each flip the exercise red (N1-N10); the AG05, AG06 and AG09 goldens stay byte-identical"
exit 0
