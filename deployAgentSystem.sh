#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------
# CQ01/CQ06/CQ07/CQ08: robust, transactional deployment of the whole agent system.
#
# Two deployable tracks (CQ08): the default deploys the orchestrated OpenCode
# agents (opencode_v2) + its configuration opencode_v2.jsonc, installed under
# the conventional OpenCode configuration name (opencode.jsonc), and the QA
# tools plugin (opencode_v2_plugin) beside it; pi deploys the pi package and no
# OpenCode configuration. Skills always deploy to .agents/skills.
#
# UC01: the default OpenCode install carries `researcher.md` through the
# existing opencode_v2 directory target (no separate file target, no count
# change). The pi package gains no researcher: pi has no web-fetch capability,
# recorded as a declared gap.
#
# CQ08a: deployment activates a running OpenCode service after verified copies.
# Phase 2 pre-flight detects a running service read-only (the runtime's own
# service registration plus an unauthenticated listener probe) and never
# invokes the CLI before a listener is proven, so this script can never start
# a service. A warned multi-session reload is confirmed or declined pre-write.
# Phase 4 then issues exactly one bounded `opencode reload` after every copy
# verifies (rollback plus one further trigger on failure; the snapshot is
# retained until activation resolves). --no-reload and the pi variant are
# copy-only; pi never contacts an OpenCode service.
#
# Copy-only, no purge (CQ01 contract): the script copies the selected variant
# into the shared paths and never deletes files left by an earlier install. A
# machine that previously installed the retired V1 tree may therefore still
# show stale V1 files at its destinations after this install; the script does
# not remove them.
#
# - Runs under set -euo pipefail.
# - Validates CLI args before any work.
# - Snapshots every affected destination BEFORE writing, and restores on any
#   verification failure (destination returns to its initial state).
# - Reports only *verified* copy counts.
# - Supports --dry-run (preview, writes/snapshots nothing) and
#   --project <dir> (deploy into a project following runtime conventions).
# ---------------------------------------------------------------------------

# Step 1 — constants & snapshot root
SNAPSHOT_ROOT="${TMPDIR:-/tmp}/deployAgentSystem.$$"
SUCCESS=0
RESTORE_DONE=0

# Snapshot bookkeeping (parallel arrays, indexed by target)
SNAP_KEY=()
EXISTED=()
DST_FINAL_ARR=()

# Defaults
DRY_RUN=0
NO_RELOAD=0
PROJECT_DIR=""
VARIANT=""
ACTIVATION_STATE="skip"

print_help() {
  cat <<'EOF'
Usage: deployAgentSystem.sh [--dry-run] [--no-reload] [--project <dir>] [pi]
  Deploys this repo's agent system to XDG user dirs (or, with --project, into <dir>).

  Tracks (positional, optional):
    (default)   deploy the orchestrated OpenCode agents (opencode_v2), the
                OpenCode configuration (opencode_v2.jsonc) installed under the
                conventional name (opencode.jsonc), and the QA tools plugin
                (opencode_v2_plugin)
    pi          deploy the pi package and shared skills (no OpenCode configuration)

  The default OpenCode install receives its configuration as opencode.jsonc;
  pi receives no OpenCode configuration.

  Options:
    --project <dir>   deploy into project <dir> instead of user config
    --dry-run         preview the copy plan; write and snapshot nothing
    --no-reload         copy only; do not reload a running OpenCode service
    --help, -h        show this help and exit

  Activation:
    An OpenCode deployment reloads a running OpenCode service once, after all
    copies verify, so the service rebuilds from the complete new files. With
    --no-reload the deployment is copy-only: no service is contacted and no
    reload is attempted. When no service is running the deployment is
    copy-only and the script notes that the new files take effect on next
    start. If a reload is required and the service reports more than one
    active session, the script warns that reloading rebuilds every location
    the service has loaded and cancels pending permission prompts and forms,
    then asks for confirmation; a non-interactive stdin cannot confirm, so
    the run aborts before writing anything. The pi variant is always
    copy-only and never contacts an OpenCode service.

  Skills (./skills) are always deployed to .agents/skills — the cross-harness
  Agent Skills location shared by opencode, pi, Codex, Cursor, and Copilot.
  Deployment is atomic: on any verification failure the previous state is restored.
  The script copies the selected variant and does not purge files left by an
  earlier install, so a machine that previously used an older install may keep
  stale files at its destinations.
EOF
}

# --help/-h short-circuit: scan ALL args before parsing, so help wins
# regardless of position — even after invalid args (e.g.
# `--project /nonexistent --help` must print usage and exit 0).
for _arg in "$@"; do
  if [[ "$_arg" == "--help" || "$_arg" == "-h" ]]; then
    print_help
    exit 0
  fi
done

# Step 2 — argument parsing & validation (runs BEFORE the dry-run short-circuit)
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --no-reload)
      NO_RELOAD=1
      shift
      ;;
    --project)
      if [[ $# -lt 2 ]]; then
        echo "error: --project requires an existing directory" >&2
        exit 2
      fi
      PROJECT_DIR="$2"
      if [[ ! -d "$PROJECT_DIR" ]]; then
        echo "error: --project requires an existing directory: $PROJECT_DIR" >&2
        exit 2
      fi
      shift 2
      ;;
    pi)
      if [[ -n "$VARIANT" ]]; then
        echo "error: only one variant may be specified: $1" >&2
        exit 2
      fi
      VARIANT="$1"
      shift
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

# Step 3 — build the target list (src, dst_dir, kind, optional destination name)
SRC=()
DST_DIR=()
KIND=()
DST_NAME=()

add_target() {
  SRC+=("$1")
  DST_DIR+=("$2")
  KIND+=("$3")
  DST_NAME+=("${4:-}")
}

# Skills are always deployed (user + project, all variants)
if [[ -n "$PROJECT_DIR" ]]; then
  add_target ./skills "$PROJECT_DIR/.agents/skills" dir
else
  add_target ./skills "$HOME/.agents/skills" dir
fi

# Configuration file: the OpenCode track receives its configuration; pi gets none.
# The OpenCode configuration installs under the conventional name opencode.jsonc.
if [[ -n "$PROJECT_DIR" ]]; then
  OPENCODE_CFG_DIR="$PROJECT_DIR/.opencode"
else
  OPENCODE_CFG_DIR="$HOME/.config/opencode"
fi
case "$VARIANT" in
  pi)
    ;;
  *)
    add_target ./opencode_v2.jsonc "$OPENCODE_CFG_DIR" file opencode.jsonc
    ;;
esac

# Agents / variant source
if [[ -n "$PROJECT_DIR" ]]; then
  OPENCODE_AGENTS_DIR="$PROJECT_DIR/.opencode/agents"
else
  OPENCODE_AGENTS_DIR="$HOME/.config/opencode/agents"
fi
case "$VARIANT" in
  pi)
    if [[ -n "$PROJECT_DIR" ]]; then
      add_target ./pi "$PROJECT_DIR/.pi" dir
    else
      add_target ./pi "$HOME/.pi" dir
    fi
    ;;
  *)
    add_target ./opencode_v2 "$OPENCODE_AGENTS_DIR" dir
    add_target ./opencode_v2_plugin "$OPENCODE_CFG_DIR/plugins/qa-tools" dir
    ;;
esac

# Resolve the final destination path for target index $1 into _DST
dst_final_for() {
  local i="$1"
  if [[ "${KIND[i]}" == "file" ]]; then
    _DST="${DST_DIR[i]}/${DST_NAME[i]:-$(basename "${SRC[i]}")}"
  else
    _DST="${DST_DIR[i]}"
  fi
}

# Step 4 — --dry-run short-circuit (no snapshot, no writes, exit 0)
if [[ "$DRY_RUN" -eq 1 ]]; then
  if [[ -n "$PROJECT_DIR" ]]; then
    echo "dry-run: variant=${VARIANT:-default} target=project ($PROJECT_DIR)"
  else
    echo "dry-run: variant=${VARIANT:-default} target=user"
  fi
  if [[ "$VARIANT" == "pi" ]]; then
    echo "dry-run: activation=copy-only (pi variant)"
  elif [[ "$NO_RELOAD" -eq 1 ]]; then
    echo "dry-run: activation=skipped (--no-reload)"
  else
    echo "dry-run: activation=reload planned (a running OpenCode service will be reloaded after verified copies)"
  fi
  for i in "${!SRC[@]}"; do
    dst_final_for "$i"
    echo "dry-run: would copy ${SRC[i]} -> $_DST (kind=${KIND[i]})"
  done
  exit 0
fi

# Step 4b — Phase 2: activation pre-flight (before any snapshot or write).
# Order pin: skip (pi/--no-reload) -> registration -> listener probe ->
# availability -> version compare -> bounded count -> gate iff total > 1.
# No opencode CLI invocation happens before the listener probe proves a
# service is running, so this script can never start a service.
preflight_indeterminate() {
  echo "error: could not determine whether an OpenCode service is running ($1); aborting before any write. Re-run with --no-reload to deploy copy-only." >&2
  exit 1
}

preflight_unavailable() {
  echo "error: an OpenCode service is running but the $1 command is not on PATH; aborting before any write. Re-run with --no-reload to deploy copy-only." >&2
  exit 1
}

activation_preflight() {
  if [[ "$VARIANT" == "pi" || "$NO_RELOAD" -eq 1 ]]; then
    ACTIVATION_STATE="skip"
    return 0
  fi

  local reg_file="${XDG_STATE_HOME:-$HOME/.local/state}/opencode/service.json"
  if [[ ! -e "$reg_file" ]]; then
    ACTIVATION_STATE="not-running"
    return 0
  fi

  local reg_fields=""
  if ! reg_fields="$(python3 -c 'import json,sys
try:
    with open(sys.argv[1]) as f: d = json.load(f)
    url = d["url"]; ver = d["version"]
    if not isinstance(url, str) or not url or not isinstance(ver, str) or not ver: sys.exit(3)
    print(url + "\t" + ver)
except Exception:
    sys.exit(3)' "$reg_file" 2>/dev/null)"; then
    preflight_indeterminate "registration-unparseable"
  fi
  local reg_url="${reg_fields%%$'\t'*}"
  local reg_version="${reg_fields#*$'\t'}"
  if [[ -z "$reg_url" || -z "$reg_version" || "$reg_version" == "$reg_fields" ]]; then
    preflight_indeterminate "registration-unparseable"
  fi

  # Unauthenticated listener probe of the registered URL root: a plain TCP/HTTP
  # exchange with an existing listener (or a refusal/timeout to nothing); it
  # cannot start a service. Any HTTP status classifies running.
  local probe_code="" probe_rc=0
  probe_code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$reg_url" 2>/dev/null)" || probe_rc=$?
  if [[ "$probe_rc" -eq 0 && "$probe_code" != "000" && -n "$probe_code" ]]; then
    : # running; continue below
  elif [[ "$probe_rc" -eq 7 && "$probe_code" == "000" ]]; then
    ACTIVATION_STATE="not-running"
    return 0
  elif [[ "$probe_rc" -eq 28 ]]; then
    preflight_indeterminate "probe-timeout"
  else
    preflight_indeterminate "probe-unreachable"
  fi

  if ! command -v opencode >/dev/null 2>&1; then
    preflight_unavailable "opencode"
  fi
  if ! command -v timeout >/dev/null 2>&1; then
    preflight_unavailable "timeout"
  fi

  local cli_raw="" cli_rc=0 cli_ver=""
  cli_raw="$(opencode --version 2>/dev/null)" || cli_rc=$?
  if [[ "$cli_rc" -ne 0 ]]; then
    preflight_indeterminate "version-unparseable"
  fi
  if [[ "$cli_raw" =~ ([0-9]+\.[0-9]+\.[0-9]+[0-9A-Za-z.+-]*) ]]; then
    cli_ver="${BASH_REMATCH[1]}"
  else
    preflight_indeterminate "version-unparseable"
  fi
  if [[ "$cli_ver" != "$reg_version" ]]; then
    echo "warning: opencode CLI version $cli_ver differs from running service version $reg_version; proceeding" >&2
  fi

  # Bounded read-only count through the runtime's own API CLI: total active
  # sessions = number of keys in the envelope's data object.
  local count_out="" count_rc=0
  count_out="$(timeout -k 5 30 opencode api GET /api/session/active 2>/dev/null)" || count_rc=$?
  if [[ "$count_rc" -ne 0 ]]; then
    preflight_indeterminate "count-unavailable"
  fi
  local count_total=""
  if ! count_total="$(printf '%s' "$count_out" | python3 -c 'import json,sys
d = json.load(sys.stdin)
data = d["data"]
assert isinstance(data, dict)
print(len(data))' 2>/dev/null)"; then
    preflight_indeterminate "count-unparseable"
  fi

  if [[ "$count_total" -gt 1 ]]; then
    echo "warning: an OpenCode service is running with $count_total active sessions."
    echo "Reloading rebuilds all locations loaded by the service (agents, configuration, plugin, skills), not only the deployed target."
    echo "Sessions continue at their next step boundary, but pending permission prompts and forms are cancelled."
    if [[ ! -t 0 ]]; then
      echo "Confirmation cannot be collected from a non-interactive stdin; aborting before any write."
      echo "Close the other sessions and re-run, or re-run with --no-reload to deploy without reloading."
      exit 1
    fi
    echo "Proceed with reloading after this deployment? [y/N]"
    local reply=""
    IFS= read -r reply || reply=""
    reply="${reply%$'\r'}"
    while [[ "$reply" == *[[:space:]] ]]; do
      reply="${reply%?}"
    done
    if [[ "$reply" != "y" && "$reply" != "Y" ]]; then
      echo "aborted before any write; no files were changed. Close the other sessions and re-run, or re-run with --no-reload to deploy without reloading."
      echo "error: aborted by operator; no files were changed" >&2
      exit 1
    fi
  fi

  ACTIVATION_STATE="running"
  return 0
}

activation_preflight

# Phase 4 trigger: exactly one bounded reload, in the project directory for
# --project targets and the caller's unchanged cwd otherwise.
TRIGGER_OUT=""
TRIGGER_RC=0
run_reload_trigger() {
  TRIGGER_OUT=""
  TRIGGER_RC=0
  if [[ -n "$PROJECT_DIR" ]]; then
    TRIGGER_OUT="$((cd "$PROJECT_DIR" && timeout -k 5 120 opencode reload) 2>&1)" || TRIGGER_RC=$?
  else
    TRIGGER_OUT="$(timeout -k 5 120 opencode reload 2>&1)" || TRIGGER_RC=$?
  fi
}

trigger_succeeded() {
  if [[ "$TRIGGER_RC" -ne 0 ]]; then
    return 1
  fi
  if printf '%s' "$TRIGGER_OUT" | grep -qiE 'service[- ]unavailable'; then
    return 1
  fi
  return 0
}

# Step 5 — snapshot phase (BEFORE any write)
mkdir -p "$SNAPSHOT_ROOT"

# Register the trap now (after snapshot root exists), so the root is never
# left behind even if snapshotting itself fails.
# One coherent restore, shared by the EXIT trap and Phase 4 failure handling.
restore_snapshot() {
  local i dst snap
  for i in "${!SNAP_KEY[@]}"; do
    dst="${DST_FINAL_ARR[i]}"
    snap="$SNAPSHOT_ROOT/${SNAP_KEY[i]}"
    if [[ "${EXISTED[i]}" -eq 1 ]]; then
      # Existed initially -> restore from snapshot.
      rm -rf "$dst"
      if [[ -d "$snap" ]]; then
        mkdir -p "$dst"
        cp -r "$snap/." "$dst/"
      else
        cp -r "$snap" "$dst"
      fi
    else
      # Did not exist initially -> return to non-existent state.
      rm -rf "$dst"
    fi
  done
  RESTORE_DONE=1
}

cleanup() {
  if [[ "$SUCCESS" -ne 1 && "$RESTORE_DONE" -ne 1 ]]; then
    restore_snapshot
  fi
  # Never leave the snapshot dir behind (success or failure).
  rm -rf "$SNAPSHOT_ROOT"
}
trap cleanup EXIT

for i in "${!SRC[@]}"; do
  dst_final_for "$i"
  key="t$i"
  if [[ -e "$_DST" ]]; then
    existed=1
    snap="$SNAPSHOT_ROOT/$key"
    if [[ -d "$_DST" ]]; then
      mkdir -p "$snap"
      cp -r "$_DST/." "$snap/"
    else
      mkdir -p "$(dirname "$snap")"
      cp -r "$_DST" "$snap"
    fi
  else
    existed=0
  fi
  # Snapshot for this target is fully complete -> record it in the
  # bookkeeping arrays. If a cp above had failed, the script exits here
  # and cleanup sees only fully-snapshotted (unmodified) destinations,
  # so a restore is a harmless no-op-equivalent — never a partial one.
  DST_FINAL_ARR+=("$_DST")
  SNAP_KEY+=("$key")
  EXISTED+=("$existed")
done

# Step 6 — copy_to (file vs directory)
copy_to() {
  local src="$1" dst="$2" kind="$3" name="${4:-}"
  mkdir -p "$dst"
  if [[ "$kind" == "file" ]]; then
    # File source: cp -r "$src" "$dst/${name}" preserves the basename (or the
    # explicit destination name) and avoids the ENOTDIR failure that "$src/."
    # would cause for a file.
    cp -r "$src" "$dst/${name:-$(basename "$src")}"
  else
    cp -r "$src/." "$dst/"
  fi
}

# Step 7 — copy loop + per-target verification + truthful counts
for i in "${!SRC[@]}"; do
  dst_final_for "$i"
  copy_to "${SRC[i]}" "${DST_DIR[i]}" "${KIND[i]}" "${DST_NAME[i]:-}"

  if [[ "${KIND[i]}" == "file" ]]; then
    if test -f "$_DST"; then
      count=1
    else
      count=0
    fi
  else
    if test -d "$_DST"; then
      count=$(find "$_DST" -type f | wc -l)
    else
      count=0
    fi
  fi

  # The printed count is derived from post-copy verification only.
  echo "Copied $count files from ${SRC[i]} to $_DST"

  if [[ "$count" -eq 0 ]]; then
    echo "error: verification failed for $_DST; restoring snapshot" >&2
    exit 1
  fi
done

# Step 8 — Phase 4: activation. Runs before SUCCESS=1 while the snapshot root
# is still retained, so a trigger failure can roll back through the same
# restore routine the EXIT trap uses (no double-restore: RESTORE_DONE is set).
if [[ "$VARIANT" == "pi" ]]; then
  echo "note: pi variant is copy-only; no OpenCode service was contacted and no reload was performed"
elif [[ "$NO_RELOAD" -eq 1 ]]; then
  echo "note: reloading skipped (--no-reload); no running service was contacted"
elif [[ "$ACTIVATION_STATE" == "not-running" ]]; then
  echo "note: no running OpenCode service detected; the new files take effect on next start"
elif [[ "$ACTIVATION_STATE" == "running" ]]; then
  run_reload_trigger
  if trigger_succeeded; then
    echo "reloaded: the running OpenCode service was reloaded from the deployed files"
  else
    echo "error: reloading the running service failed; the deployment was rolled back to the pre-deployment state" >&2
    restore_snapshot
    run_reload_trigger
    if trigger_succeeded; then
      echo "note: the service was reloaded onto the restored previous state"
    else
      echo "error: the service could not be reloaded onto the restored state either; run /reload in the running OpenCode session to bring the service in line with the restored files" >&2
    fi
    exit 1
  fi
fi

SUCCESS=1
