#!/usr/bin/env bash
# CQ03 stub exercise for the developed age (one executable per covered age).
#
# Covers: developed, mature (owner's choice: tag behaviour needs the
# elaborated age; init is not covered). Temporarily lives with the harness;
# owned when elaborated by CQ03 (permission expectations) replayed through
# the CQ02 portable-resolution contract. Removal leaves the harness intact.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: line naming the age and the divergence on mismatch; the harness
# compares captured stdout against cq03_stub_developed.golden.
set -u

AGE="developed"
FIXTURE_ROOT="${FIXTURE_ROOT:?cq03 stub must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

# --- CQ02 replay: ordered loader resolution, fixture-relative only ---
resolve_loader() {
  if [[ -n "${CQ05_LOADER_DIR:-}" ]]; then
    case "$CQ05_LOADER_DIR" in
      "$FIXTURE_ROOT"/*)
        if [[ -d "$CQ05_LOADER_DIR" ]]; then
          echo "$CQ05_LOADER_DIR"
          return 0
        fi
        ;;
    esac
    echo "cq03 stub: loader override is not a directory inside the fixture: ${CQ05_LOADER_DIR:-}" >&2
    return 2
  fi
  for cand in "$FIXTURE_ROOT/shipped/pi" "$FIXTURE_ROOT/shipped/opencode" "$FIXTURE_ROOT/shipped/opencode_agentic"; do
    if [[ -d "$cand" ]]; then
      echo "$cand"
      return 0
    fi
  done
  echo "cq03 stub: no loader found inside the fixture; run inside a fresh fixture copy" >&2
  return 2
}

LOADER="$(resolve_loader)" || exit 2
if [[ ! -d "$FIXTURE_ROOT/shipped/$VARIANT" ]]; then
  fail "variant $VARIANT missing from fixture"
fi
: "$LOADER"

# --- CQ03 replay: permission expectations as toy actions ---
# Unknown persona fails open with a notify (stderr, never stdout).
PERSONA="${PERSONA:-default}"
if [[ "$PERSONA" != "default" && "$PERSONA" != "reviewer" ]]; then
  echo "NOTICE: unknown persona '$PERSONA' - allowing with notify (fail-open)" >&2
fi

TOY="$FIXTURE_ROOT/toy/todo.js"
if [[ ! -f "$TOY" ]]; then
  fail "toy CLI missing at $AGE"
fi

WORK="$FIXTURE_ROOT/toy"
rm -f "$WORK/todo.json"

out_add1="$(cd "$WORK" && node todo.js add buy-milk)" || fail "add buy-milk exited $?"
[[ "$out_add1" == "added 1" ]] || fail "add buy-milk printed '$out_add1'"
out_add2="$(cd "$WORK" && node todo.js add pay-rent --tag home)" || fail "add pay-rent exited $?"
[[ "$out_add2" == "added 2" ]] || fail "add pay-rent printed '$out_add2'"

# Allowlist permits list-family toy operations (read, like ls/git-family).
out_list="$(cd "$WORK" && node todo.js list --tag home)" || fail "list --tag home exited $?"
[[ "$out_list" == "2: pay-rent [home]" ]] || fail "list --tag home showed '$out_list'"

# Allowlist denies the write/edit-equivalent toy operation.
if (cd "$WORK" && node todo.js edit 1 title >/dev/null 2>&1); then
  fail "edit toy operation was allowed"
fi

echo "$out_add1"
echo "$out_add2"
echo "$out_list"
echo "deny edit: write operation refused"
exit 0
