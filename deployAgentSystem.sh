#!/usr/bin/env bash
set -euo pipefail

# ---------------------------------------------------------------------------
# CQ01/CQ06/CQ07/CQ08/CQ08b: robust, transactional deployment of the whole agent system.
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
# CQ08b: one destination-side install manifest is written per deployment root
# inside the existing snapshot/verify/rollback boundary, and a pre-write
# transition report names the prior and deploying version, variant and scope.
# A read-only drift warning, bounded to the prior manifest's inventory, notes
# out-of-band changes without aborting, restoring, repairing or skipping.
# Because deployment is copy-only, the manifest attests only to the files the
# last successful deployment wrote, not to stale or out-of-band files.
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

  Install state:
    Each deployment writes one manifest for its deployment root:
    ${XDG_STATE_HOME:-$HOME/.local/state}/docent-method/install-manifest.json for
    user installs, or <project>/.agents/docent-method-install.json for --project.
    It records the schema version, the version from VERSION, variant, target
    scope, an ISO-8601 timestamp, and SHA-256 checksums of the destination files
    written by the last successful deployment to that root. Because deployment
    copies without purging, the manifest makes no claim about stale files from
    earlier installs or files changed out of band afterwards.
    Before writing, the script prints a transition report: the previously
    installed version, variant and scope alongside the ones being deployed, or
    that no install state was found, or a warning for a corrupt manifest, or a
    same-version replacement with no version change. When versions differ it
    points to Git history under Conventional Commits; no release notes are
    generated. With a valid prior manifest, a read-only drift check prints one
    warning when N installed files differ from the prior version, bounded to the
    files listed in that manifest. The warning never aborts, restores, repairs
    or skips the deployment, and --dry-run and --no-reload show the same report
    and warning.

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

# CQ08b — one install manifest per deployment root, plus the version being
# deployed (root VERSION) and the target descriptors used to build its inventory
# from the files actually copied and verified.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/VERSION" ]]; then
  DEPLOY_VERSION="$(tr -d '\r\n' < "$SCRIPT_DIR/VERSION")"
elif [[ -f "$PWD/VERSION" ]]; then
  DEPLOY_VERSION="$(tr -d '\r\n' < "$PWD/VERSION")"
else
  # Standalone copied script (e.g. recreated fixtures) without a root VERSION.
  DEPLOY_VERSION="unknown"
fi
if [[ -n "$PROJECT_DIR" ]]; then
  DEPLOY_ROOT="$PROJECT_DIR"
  MANIFEST_PATH="$PROJECT_DIR/.agents/docent-method-install.json"
  DEPLOY_SCOPE="project"
else
  DEPLOY_ROOT="$HOME"
  MANIFEST_PATH="${XDG_STATE_HOME:-$HOME/.local/state}/docent-method/install-manifest.json"
  DEPLOY_SCOPE="user"
fi
DEPLOY_VARIANT="${VARIANT:-default}"

TARGET_SPECS=()
for i in "${!SRC[@]}"; do
  dst_final_for "$i"
  TARGET_SPECS+=("${KIND[i]}"$'\t'"${SRC[i]}"$'\t'"$_DST")
done

# Embedded manifest helper: strict tolerant read, pre-write transition report
# and bounded read-only drift check, atomic write and self-verification.
# All checksums use SHA-256 over raw destination bytes in 64 KiB chunks.
manifest_helper() {
  python3 - "$@" <<'PYEOF'
import datetime
import hashlib
import json
import os
import re
import sys

TS_RE = re.compile(r"^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(Z|[+-][0-9]{2}:[0-9]{2})$")
SHA_RE = re.compile(r"^[0-9a-fA-F]{64}$")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def safe_rel(p):
    if not isinstance(p, str) or not p or p.startswith("/") or p.startswith("./"):
        return False
    if "\\" in p:
        return False
    return all(part not in ("", ".", "..") for part in p.split("/"))


def load_manifest(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
        if not isinstance(d, dict):
            return None
        sv = d.get("schema_version")
        if isinstance(sv, bool) or not isinstance(sv, int) or sv < 1:
            return None
        for key in ("version", "variant", "target_scope", "timestamp"):
            val = d.get(key)
            if not isinstance(val, str) or not val:
                return None
        if not TS_RE.match(d["timestamp"]):
            return None
        files = d.get("files")
        if not isinstance(files, list):
            return None
        for entry in files:
            if not isinstance(entry, dict):
                return None
            if not safe_rel(entry.get("path")):
                return None
            csum = entry.get("checksum")
            if not isinstance(csum, str) or not SHA_RE.match(csum):
                return None
        return d
    except Exception:
        return None


def resolve(root, rel):
    return os.path.join(root, *rel.split("/"))


def report_mode(args):
    manifest_path, root, version, variant, scope = args[:5]
    prior = load_manifest(manifest_path)
    if prior is None:
        if os.path.exists(manifest_path):
            print("warning: install manifest at %s is corrupt or unparseable; treating prior install state as unknown" % manifest_path, file=sys.stderr)
            print("install state: unknown prior install; deploying %s (variant=%s, scope=%s)" % (version, variant, scope))
        else:
            print("install state: no install state found; deploying %s (variant=%s, scope=%s)" % (version, variant, scope))
        return 0

    pv, pv0, ps0 = prior["version"], prior["variant"], prior["target_scope"]
    if pv == version:
        print("install state: already at %s; replacing with %s (no version change) (previously variant=%s, scope=%s -> deploying variant=%s, scope=%s)" % (version, version, pv0, ps0, variant, scope))
    else:
        print("install state: previously installed %s (variant=%s, scope=%s) -> deploying %s (variant=%s, scope=%s)" % (pv, pv0, ps0, version, variant, scope))
        print("history: check what changed in Git history under Conventional Commits (%s..%s); no release notes are generated" % (pv, version))

    differing = 0
    for entry in prior["files"]:
        try:
            if sha256_file(resolve(root, entry["path"])).lower() != entry["checksum"].lower():
                differing += 1
        except OSError:
            differing += 1
    if differing:
        print("warning: %d installed files differ from version %s (modified outside this deployer)" % (differing, pv), file=sys.stderr)
    return 0


def write_mode(args):
    manifest_path, root, version, variant, scope = args[:5]
    specs = args[5:]
    entries = {}
    for spec in specs:
        kind, src, dst = spec.split("\t", 2)
        if kind == "file":
            dests = [dst]
        else:
            dests = []
            for dirpath, dirnames, filenames in os.walk(src):
                dirnames.sort()
                for name in sorted(filenames):
                    full = os.path.join(dirpath, name)
                    if os.path.isfile(full):
                        dests.append(os.path.join(dst, os.path.relpath(full, src)))
        for dest in dests:
            rel = os.path.relpath(dest, root).replace(os.sep, "/")
            if not safe_rel(rel):
                print("error: unsafe manifest path for %s" % dest, file=sys.stderr)
                return 1
            try:
                entries[rel] = sha256_file(dest)
            except OSError:
                print("error: could not checksum deployed file %s" % dest, file=sys.stderr)
                return 1
    if not entries:
        print("error: no deployed files to record in manifest", file=sys.stderr)
        return 1
    files = [{"path": p, "checksum": c} for p, c in sorted(entries.items())]
    payload = {
        "schema_version": 1,
        "version": version,
        "variant": variant,
        "target_scope": scope,
        "timestamp": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "files": files,
    }
    tmp = manifest_path + ".tmp"
    try:
        os.makedirs(os.path.dirname(manifest_path), exist_ok=True)
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(payload, f, indent=2)
            f.write("\n")
        os.replace(tmp, manifest_path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)

    written = load_manifest(manifest_path)
    if (written is None or written["schema_version"] != 1 or written["version"] != version
            or written["variant"] != variant or written["target_scope"] != scope
            or written["files"] != files):
        print("error: manifest self-verification failed for %s" % manifest_path, file=sys.stderr)
        return 1
    for entry in written["files"]:
        try:
            if sha256_file(resolve(root, entry["path"])).lower() != entry["checksum"].lower():
                print("error: manifest self-verification failed for %s" % manifest_path, file=sys.stderr)
                return 1
        except OSError:
            print("error: manifest self-verification failed for %s" % manifest_path, file=sys.stderr)
            return 1
    return 0


mode = sys.argv[1]
if mode == "report":
    sys.exit(report_mode(sys.argv[2:]))
if mode == "write":
    sys.exit(write_mode(sys.argv[2:]))
sys.exit(2)
PYEOF
}

report_transition_and_drift() {
  manifest_helper report "$MANIFEST_PATH" "$DEPLOY_ROOT" "$DEPLOY_VERSION" "$DEPLOY_VARIANT" "$DEPLOY_SCOPE" || :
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
  report_transition_and_drift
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

# CQ08b: transition report and bounded read-only drift check run only after
# the activation pre-flight warning gate passes, and before the first write.
report_transition_and_drift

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

# CQ08b: the single install manifest joins the snapshot destinations as one
# more entry (never a copy target, so truthful counts and the copy plan stand).
SNAP_DST=()
for i in "${!SRC[@]}"; do
  dst_final_for "$i"
  SNAP_DST+=("$_DST")
done
SNAP_DST+=("$MANIFEST_PATH")

for i in "${!SNAP_DST[@]}"; do
  _DST="${SNAP_DST[i]}"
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

# Step 7b — CQ08b: write and self-verify the single install manifest after all
# copied files have verified, while the snapshot root is still retained.
if ! manifest_helper write "$MANIFEST_PATH" "$DEPLOY_ROOT" "$DEPLOY_VERSION" "$DEPLOY_VARIANT" "$DEPLOY_SCOPE" "${TARGET_SPECS[@]}"; then
  echo "error: verification failed for $MANIFEST_PATH; restoring snapshot" >&2
  exit 1
fi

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
