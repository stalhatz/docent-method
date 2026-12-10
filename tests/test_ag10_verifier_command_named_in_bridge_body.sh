#!/usr/bin/env bash
# AG10 — the verifier command named in the QA bridge body (re-scoped by AG11;
# the V1 leg retired by CQ08).
#
# Purpose
#   AG10 originally asserted one thing about both shipped bridge prompts: the
#   literal verifier command `qa-verifier` was named in the model-visible body,
#   the two files stayed byte-identical, and both trees kept their first-track
#   permission syntax. AG11 amended that on the V2 track by user decision: the
#   V2 bridge names the `qa_verifier` and `qa_restore` tools instead of two
#   shell commands, converts all-or-nothing to native V2 `permissions`, and
#   drops the shell grants. CQ08 then retired the V1 tree entirely, so the V1
#   leg (the deleted V1 bridge prompt, its HEAD-baseline byte comparisons and the
#   91-line/byte-parallel assertions) is history and is gone from this file.
#
#   What remains is the single V2 bridge check over opencode_v2/qa.md —
#     V2A native `permissions:` with no `permission:` map and no `temperature`,
#     V2B shell is deny-all with neither helper granted, both tool allows last,
#     V2C the body names `qa_verifier` and `qa_restore` and presents no helper
#     as a shell command; the cleanup section names the tool and its four
#     operations.
#
#   Every surviving check is shown to bite through scratch-copy negatives
#   (N1–N4). The live repository is never mutated.
#
# Usage
#   bash tests/test_ag10_verifier_command_named_in_bridge_body.sh
#
# Exit: 0 if every check passes, 1 otherwise.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$SCRIPT_DIR")"

FILE_QA="opencode_v2/qa.md"

PASS_N=0
FAIL_N=0
pass() { PASS_N=$((PASS_N + 1)); printf 'PASS — %s\n' "$1"; }
fail() { FAIL_N=$((FAIL_N + 1)); printf 'FAIL — %s\n' "$1"; }

# ---------------------------------------------------------------------------
# Extraction helpers. All operate on a file path.
# ---------------------------------------------------------------------------

# Body: everything after the closing frontmatter `---` line.
body_of() {
  awk 'BEGIN{fm=0}
    fm==0 && $0=="---" {fm=1; next}
    fm==1 && $0=="---" {fm=2; next}
    fm==1 {next}
    fm==2 {print}' "$1"
}

# The post-call cleanup section to EOF.
cleanup_of() {
  awk '/^## Post-call project-state cleanup$/ {p=1} p {print}' "$1"
}

# The ordered native-permission list as "action effect" lines.
perm_pairs() {
  awk '
    /^permissions:[[:space:]]*$/ {p=1; next}
    p && /^  - action:/ {a=$3; gsub(/"/, "", a)}
    p && /^    effect:/ {e=$2; gsub(/"/, "", e); print a" "e}
    p && /^---/ {exit}
  ' "$1"
}

# ---------------------------------------------------------------------------
# The single bridge check (AG11's converted content).
# ---------------------------------------------------------------------------

run_content() {
  local root="$1"
  local rc=0
  local f="$root/$FILE_QA"
  local pairs count last1 last2 op
  if [[ ! -f "$f" ]]; then
    printf '  failed assertion: the V2 qa prompt is missing: %s\n' "$f"
    return 1
  fi

  # V2A — a native permission list, with no first-track field left behind.
  if ! grep -qx 'permissions:' "$f"; then
    printf '  failed assertion: native "permissions:" list absent from %s\n' "$f"
    rc=1
  fi
  if grep -qE '^[[:space:]]*permission:' "$f"; then
    printf '  failed assertion: first-track "permission:" map present in %s\n' "$f"
    rc=1
  fi
  if grep -qF 'temperature' "$f"; then
    printf '  failed assertion: inert first-track sampling field present in %s\n' "$f"
    rc=1
  fi
  if grep -qE '^[[:space:]]*bash:' "$f"; then
    printf '  failed assertion: first-track bash block present in %s\n' "$f"
    rc=1
  fi

  # V2B — the effective permission set, and the two tool allows last.
  pairs="$(perm_pairs "$f")"
  count="$(printf '%s\n' "$pairs" | wc -l)"
  if [[ "$count" -ne 12 ]]; then
    printf '  failed assertion: the permission list does not carry 12 rules (got %s) in %s\n' "$count" "$f"
    rc=1
  fi
  for want in '* deny' 'read allow' 'glob allow' 'grep allow' 'write deny' 'edit deny' \
    'subagent deny' 'webfetch deny' 'websearch deny' 'shell deny' 'qa_verifier allow' 'qa_restore allow'; do
    if ! grep -qxF -- "$want" <<<"$pairs"; then
      printf '  failed assertion: permission rule "%s" missing from %s\n' "$want" "$f"
      rc=1
    fi
  done
  last1="$(printf '%s\n' "$pairs" | sed -n '11p')"
  last2="$(printf '%s\n' "$pairs" | sed -n '12p')"
  if [[ "$last1" != 'qa_verifier allow' ]] || [[ "$last2" != 'qa_restore allow' ]]; then
    printf '  failed assertion: the two tool allows are not last (nothing may shadow them) in %s\n' "$f"
    rc=1
  fi

  # V2C — no helper is presented as a shell command; the body names both tools.
  if grep -qF 'qa-verifier' "$f"; then
    printf '  failed assertion: the verifier shell command is still named in %s\n' "$f"
    rc=1
  fi
  if grep -qF 'qa-restore' "$f"; then
    printf '  failed assertion: the cleanup shell command is still named in %s\n' "$f"
    rc=1
  fi
  if ! grep -qxF '## Verifier tool' "$f"; then
    printf '  failed assertion: the verifier section is not the tool section in %s\n' "$f"
    rc=1
  fi
  if ! body_of "$f" | grep -qF '`qa_verifier`'; then
    printf '  failed assertion: the body does not name the qa_verifier tool in %s\n' "$f"
    rc=1
  fi
  if ! body_of "$f" | grep -qF 'Invoke the `qa_verifier` tool with the request;'; then
    printf '  failed assertion: the pinned tool-invocation sentence is absent from %s\n' "$f"
    rc=1
  fi
  if ! body_of "$f" | grep -qF '`qa_restore`'; then
    printf '  failed assertion: the body does not name the qa_restore tool in %s\n' "$f"
    rc=1
  fi
  if ! cleanup_of "$f" | grep -qF '`qa_restore`'; then
    printf '  failed assertion: the cleanup section does not name the qa_restore tool in %s\n' "$f"
    rc=1
  fi
  for op in snapshot compare restore cleanup; do
    if ! cleanup_of "$f" | grep -qF "\`$op\`"; then
      printf '  failed assertion: the cleanup section does not name the %s operation in %s\n' "$op" "$f"
      rc=1
    fi
  done

  # The role's named outcomes and the minimal request line survive conversion.
  for want in 'this is a QA session' 'QA verifier unavailable' 'project-state cleanup incomplete'; do
    if ! grep -qF -- "$want" "$f"; then
      printf '  failed assertion: the converted body lost "%s" in %s\n' "$want" "$f"
      rc=1
    fi
  done
  return $rc
}

# ---------------------------------------------------------------------------
# Negative proofs (scratch copies only).
# ---------------------------------------------------------------------------

new_scratch() {
  local s
  s="$(mktemp -d)"
  mkdir -p "$s/opencode_v2"
  cp "$REPO/$FILE_QA" "$s/$FILE_QA"
  printf '%s' "$s"
}

run_n1() {
  # QA case 1 — the tool name removed from the V2 body. The content check must
  # go red.
  local rc=0 S
  S="$(new_scratch)"
  sed -i 's/Invoke the `qa_verifier` tool with the request;/Invoke the verifier tool with the request;/' "$S/$FILE_QA"

  if run_content "$S" > "$S/out" 2>&1; then
    printf '  failed assertion: N1 stayed green with the tool name removed\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/out" | sed 's/^/  observed: /'
  fi

  rm -rf "$S"
  return $rc
}

run_n2() {
  # QA case 2 — a shell grant re-added to the V2 tree, in both shapes it could
  # take: the first-track string smuggled into the list, and a shell allow rule
  # appended after the tool allows (which the last-match rule makes effective).
  local rc=0 S

  S="$(new_scratch)"
  sed -i '/^  - action: shell$/a\    "qa-verifier *": "allow"' "$S/$FILE_QA"
  if run_content "$S" > "$S/a.out" 2>&1; then
    printf '  failed assertion: N2 stayed green with a qa-verifier shell grant re-added\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/a.out" | sed 's/^/  observed: /'
  fi
  rm -rf "$S"

  S="$(new_scratch)"
  sed -i '/^  - action: qa_restore$/,$ s/^    effect: allow$/    effect: allow\n  - action: shell\n    resource: "*"\n    effect: allow/' "$S/$FILE_QA"
  if ! grep -qF '  - action: shell' "$S/$FILE_QA"; then
    printf '  failed assertion: N2 the scratch shell-allow rule was not inserted\n'; rc=1
  fi
  if run_content "$S" > "$S/b.out" 2>&1; then
    printf '  failed assertion: N2 stayed green with an appended shell allow rule\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/b.out" | sed 's/^/  observed: /'
  fi
  rm -rf "$S"

  return $rc
}

run_n3() {
  # QA case 3 — the first-track permission idiom returned to the V2 file. The
  # content check must go red.
  local rc=0 S
  S="$(new_scratch)"
  sed -i 's/^permissions:$/permission:/' "$S/$FILE_QA"

  if run_content "$S" > "$S/out" 2>&1; then
    printf '  failed assertion: N3 stayed green with the first-track idiom restored\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/out" | sed 's/^/  observed: /'
  fi

  rm -rf "$S"
  return $rc
}

run_n4() {
  # QA case 4 — the regression gates stay distinguishable from a green run.
  # CQ05 leg: a mutated shipped V2 prompt yields exactly one MISMATCH.
  # AG03 leg: a mutated V2 orchestrator is refused by the narrowing row, the
  # default V2 root passes, and the built-in negative proofs pass.
  local rc=0 S
  S="$(mktemp -d)"

  # --- CQ05 leg -----------------------------------------------------------
  local fix="$S/fixture"
  if ! bash "$REPO/tests/test_cq05_frozen_fixture_qa.sh" --recreate mature "$fix" > "$S/cq05-recreate.out" 2>&1; then
    printf '  failed assertion: CQ05 --recreate failed\n'; rc=1
  else
    local qa="$fix/shipped/opencode_v2/qa.md"
    cp "$qa" "$S/qa.bak"
    sed -i '/QA verifier unavailable/d' "$qa"

    FIXTURE_ROOT="$fix" VARIANT=pi bash "$REPO/tests/fixtures/cq05/exercises/ag05_qa_bridge_mature.sh" > "$S/cq05-neg.out" 2>&1
    local nrc=$?
    local nlines
    nlines="$(grep -c '^MISMATCH:' "$S/cq05-neg.out" || true)"
    if [[ $nrc -ne 0 && "$nlines" -eq 1 ]] && grep -q '^MISMATCH: mature' "$S/cq05-neg.out"; then
      :
    else
      printf '  failed assertion: CQ05 negative did not yield exactly one MISMATCH: mature (rc=%s lines=%s)\n' "$nrc" "$nlines"
      rc=1
    fi

    cp "$S/qa.bak" "$qa"
    if ! FIXTURE_ROOT="$fix" VARIANT=pi bash "$REPO/tests/fixtures/cq05/exercises/ag05_qa_bridge_mature.sh" > "$S/cq05-pos.out" 2>&1; then
      printf '  failed assertion: CQ05 restored fixture did not return green\n'; rc=1
    fi
  fi

  # --- AG03 leg -----------------------------------------------------------
  local prompts="$S/prompts"
  cp -r "$REPO/opencode_v2" "$prompts"
  node -e 'const fs=require("fs"),p=process.argv[1],lines=fs.readFileSync(p,"utf8").split("\n");let last=-1,inB=false;for(let i=0;i<lines.length;i++){if(/^ {2}bash:\s*$/.test(lines[i])){inB=true;continue;}if(inB&&/^ {4}/.test(lines[i]))last=i;else if(inB)break;}if(last===-1)throw new Error("no bash block");lines.splice(last+1,0,"    \"pytest *\": \"allow\"");fs.writeFileSync(p,lines.join("\n"));' "$prompts/orchestrator.md"

  if AG03_PROMPT_ROOT="$prompts" node "$REPO/tests/test_ag03_opencode_permissions.cjs" > "$S/ag03-neg.out" 2>&1; then
    printf '  failed assertion: AG03 mutated prompt root unexpectedly passed\n'; rc=1
  elif ! grep -qF 'FAIL: orchestrator: the "pytest *" grant is gone' "$S/ag03-neg.out"; then
    printf '  failed assertion: AG03 mutated run did not fail on the expected narrowing assertion\n'; rc=1
  fi

  if ! node "$REPO/tests/test_ag03_opencode_permissions.cjs" --negative-proofs > "$S/ag03-negproofs.out" 2>&1; then
    printf '  failed assertion: AG03 built-in --negative-proofs did not pass\n'; rc=1
  fi

  # The default V2 root passes the suite.
  if ! node "$REPO/tests/test_ag03_opencode_permissions.cjs" > "$S/ag03-v2.out" 2>&1; then
    printf '  failed assertion: the AG03 suite does not pass at the default V2 prompt root\n'
    grep -m3 '^FAIL' "$S/ag03-v2.out" | sed 's/^/  observed: /'
    rc=1
  fi

  rm -rf "$S"
  return $rc
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

main() {
  echo "AG10 — verifier command named in the QA bridge body (single V2 bridge check)"
  echo "repo: $REPO"
  echo "HEAD: $(git -C "$REPO" rev-parse --short HEAD)"
  echo

  if run_content "$REPO"; then pass "V2 — converted native permissions naming both tools"; else fail "V2 — converted native permissions naming both tools"; fi

  echo
  echo "--- git diff --unified=0 (human record) ---"
  git -C "$REPO" --no-pager diff --unified=0 -- "$FILE_QA" || true
  echo

  if run_n1; then pass "N1 / QA case 1 — V2 tool name removed"; else fail "N1 / QA case 1 — V2 tool name removed"; fi
  if run_n2; then pass "N2 / QA case 2 — shell grant re-added to V2"; else fail "N2 / QA case 2 — shell grant re-added to V2"; fi
  if run_n3; then pass "N3 / QA case 3 — first-track idiom restored to V2"; else fail "N3 / QA case 3 — first-track idiom restored to V2"; fi
  if run_n4; then pass "N4 / QA case 4 — CQ05 and AG03 legs distinguishable"; else fail "N4 / QA case 4 — CQ05 and AG03 legs distinguishable"; fi

  echo
  echo "summary: $PASS_N passed, $FAIL_N failed"
  [[ "$FAIL_N" -eq 0 ]]
}

main "$@"
