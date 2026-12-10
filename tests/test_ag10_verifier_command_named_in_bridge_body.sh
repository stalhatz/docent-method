#!/usr/bin/env bash
# AG10 — the verifier command named in the QA bridge body (re-scoped by AG11).
#
# Purpose
#   AG10 asserted one thing about both shipped bridge prompts: the literal
#   verifier command `qa-verifier` is named in the model-visible body of the
#   `## Verifier command` section, the two files stay byte-identical, the
#   frontmatter grant is unchanged, and both trees keep their first-track-shaped
#   permission syntax. AG11 amends that on the V2 track only, by user decision:
#   the V2 bridge names the `qa_verifier` and `qa_restore` tools instead of two
#   shell commands, converts all-or-nothing to native V2 `permissions`, and
#   drops the shell grants. This file is therefore split, not deleted:
#
#   V1 (opencode_agentic/qa.md) keeps every AG10 proof —
#     P1  the literal `qa-verifier` is named in the verifier-command section,
#     P2  the file matches its repository baseline at HEAD after the AG12
#         qualification is reversed in a scratch reconstruction (and its
#         frontmatter block, cleanup section and heading list are directly the
#         same as that baseline), still 91 lines,
#     P3  the frontmatter grant block is unchanged (L12/14/21/22/23 scalars),
#     P4  the first-track tokens are kept and no V2-native token appears.
#
#   V2 (opencode_v2/qa.md) asserts the converted content —
#     V2A native `permissions:` with no `permission:` map and no `temperature`,
#     V2B shell is deny-all with neither helper granted, both tool allows last,
#     V2C  the body names `qa_verifier` and `qa_restore` and presents no helper
#         as a shell command; the cleanup section names the tool and its four
#         operations.
#
#   The V1↔V2 byte comparison and the 91-line assertion for V2 are dropped:
#   AG11 releases the lockstep for the V2 tree only. Every surviving check is
#   shown to bite through scratch-copy negatives (N1–N5); N5 proves the AG12
#   reconstruction is not vacuous. The live repository is never mutated.
#
# Usage
#   bash tests/test_ag10_verifier_command_named_in_bridge_body.sh
#
# Exit: 0 if every check passes, 1 otherwise.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$SCRIPT_DIR")"

FILE_AG="opencode_agentic/qa.md"
FILE_V2="opencode_v2/qa.md"

NEW_SENTENCE='Invoke the verifier command `qa-verifier` (the verifier CLI).'
TOKEN='`qa-verifier`'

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

# A `## <heading>` section: from that heading up to (not including) the next
# `^## ` heading.
section_of() {
  local file="$1" heading="$2"
  awk -v h="## $heading" 'BEGIN{inS=0}
    $0==h {inS=1; next}
    inS && /^## / {inS=0}
    inS {print}' "$file"
}

# The body with the `## Verifier command` section removed.
body_outside_section() {
  awk 'BEGIN{fm=0; skip=0}
    fm==0 && $0=="---" {fm=1; next}
    fm==1 && $0=="---" {fm=2; next}
    fm==1 {next}
    fm==2 {
      if ($0=="## Verifier command") {skip=1; next}
      if (skip && $0 ~ /^## /) {skip=0}
      if (!skip) print
    }' "$1"
}

# The frontmatter block: the opening `---` through the closing `---`, inclusive.
frontmatter_of() {
  awk 'NR==1 && $0=="---" {print; fm=1; next}
       fm==1 {print; if ($0=="---") {exit}}' "$1"
}

# The post-call cleanup section to EOF.
cleanup_of() {
  awk '/^## Post-call project-state cleanup$/ {p=1} p {print}' "$1"
}

# Every `## ` heading line, in order.
headings_of() {
  grep '^## ' "$1" || true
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

# HEAD blob of a repo-relative path.
head_blob() {
  git -C "$REPO" show "HEAD:$1"
}

# ---------------------------------------------------------------------------
# V1 checks (AG10's own assertions, unchanged in substance).
# ---------------------------------------------------------------------------

run_p1() {
  local root="$1"
  local rc=0
  local f="$root/$FILE_AG"
  local section
  section="$(section_of "$f" "Verifier command")"
  if ! grep -qF -- "$TOKEN" <<<"$section"; then
    printf '  failed assertion: literal %s absent from the verifier-command section of %s\n' "$TOKEN" "$f"
    rc=1
  fi
  if ! grep -qF -- "$NEW_SENTENCE" <<<"$section"; then
    printf '  failed assertion: pinned sentence absent from the verifier-command section of %s\n' "$f"
    rc=1
  fi
  if body_outside_section "$f" | grep -qF -- 'qa-verifier'; then
    printf '  failed assertion: literal qa-verifier leaks outside the verifier-command section of %s\n' "$f"
    rc=1
  fi
  return $rc
}

run_p2() {
  # The V1 prompt is byte-identical to its repository baseline at HEAD once the
  # AG12 pin-5 qualification is reversed in a scratch copy, and the regions AG10
  # pinned are unchanged inside that baseline. Reversing the qualification is the
  # same reconstruction device this harness used for SO09 before AG10 landed:
  # reverse the shipped body delta, then compare with HEAD. Every other pin stays
  # a direct comparison against the HEAD blob. N5 proves the reconstruction bites.
  local root="$1"
  local rc=0
  local f="$root/$FILE_AG"
  local tmpd n
  tmpd="$(mktemp -d)"
  head_blob "$FILE_AG" > "$tmpd/head"

  sed 's|The orchestrator holds no verifier command grant; the verifier'\''s shell deny-list floor lives in the verifier'\''s own profile configuration, provisioned outside this repository — not in a prompt default and not in this side'\''s configuration. That last phrase is about the shell deny-list floor only: the typed-tool permission rules for the QA tools ship with the V2 track'\''s configuration; this first track reaches the verifier through its narrow shell command grant.|The orchestrator holds no verifier command grant; the deny-list floor lives in the verifier'\''s own profile configuration, provisioned outside this repository — not in a prompt default and not in this side'\''s configuration.|' "$f" > "$tmpd/reconstructed"

  if ! cmp -s "$tmpd/reconstructed" "$tmpd/head"; then
    printf '  failed assertion: %s does not match its HEAD baseline after reversing the AG12 qualification\n' "$FILE_AG"
    rc=1
  fi

  frontmatter_of "$f" > "$tmpd/fm_e"
  frontmatter_of "$tmpd/head" > "$tmpd/fm_h"
  if ! cmp -s "$tmpd/fm_e" "$tmpd/fm_h"; then
    printf '  failed assertion: frontmatter block not byte-identical to HEAD for %s\n' "$FILE_AG"
    rc=1
  fi

  cleanup_of "$f" > "$tmpd/cl_e"
  cleanup_of "$tmpd/head" > "$tmpd/cl_h"
  if ! cmp -s "$tmpd/cl_e" "$tmpd/cl_h"; then
    printf '  failed assertion: cleanup section not byte-identical to HEAD for %s\n' "$FILE_AG"
    rc=1
  fi

  headings_of "$f" > "$tmpd/hd_e"
  headings_of "$tmpd/head" > "$tmpd/hd_h"
  if ! cmp -s "$tmpd/hd_e" "$tmpd/hd_h"; then
    printf '  failed assertion: section headings not byte-identical to HEAD for %s\n' "$FILE_AG"
    rc=1
  fi

  n="$(wc -l < "$f")"
  if [[ "$n" -ne 91 ]]; then
    printf '  failed assertion: %s is not 91 lines (got %s)\n' "$FILE_AG" "$n"
    rc=1
  fi

  rm -rf "$tmpd"
  return $rc
}

run_p3() {
  local root="$1"
  local rc=0
  local f="$root/$FILE_AG"
  local tmpd
  tmpd="$(mktemp -d)"
  head_blob "$FILE_AG" > "$tmpd/head"
  frontmatter_of "$f" > "$tmpd/fm_e"
  frontmatter_of "$tmpd/head" > "$tmpd/fm_h"
  if ! cmp -s "$tmpd/fm_e" "$tmpd/fm_h"; then
    printf '  failed assertion: frontmatter/grant block changed vs HEAD for %s\n' "$FILE_AG"
    rc=1
  fi
  rm -rf "$tmpd"

  if [[ "$(sed -n '22p' "$f")" != '    "qa-verifier *": "allow"' ]]; then
    printf '  failed assertion: L22 is not the qa-verifier grant for %s\n' "$FILE_AG"
    rc=1
  fi
  if [[ "$(sed -n '23p' "$f")" != '    "qa-restore *": "allow"' ]]; then
    printf '  failed assertion: L23 is not the qa-restore grant for %s\n' "$FILE_AG"
    rc=1
  fi
  if [[ "$(sed -n '21p' "$f")" != '    "*": "deny"' ]]; then
    printf '  failed assertion: L21 is not the bash deny-all for %s\n' "$FILE_AG"
    rc=1
  fi
  if [[ "$(sed -n '12p' "$f")" != '    "*": "deny"' ]] || [[ "$(sed -n '14p' "$f")" != '    "*": "deny"' ]]; then
    printf '  failed assertion: write/edit deny-all changed for %s\n' "$FILE_AG"
    rc=1
  fi
  if ! grep -qxF -- '  task: "deny"' "$f"; then
    printf '  failed assertion: task scalar deny changed for %s\n' "$FILE_AG"
    rc=1
  fi
  if ! grep -qxF -- '  webfetch: "deny"' "$f" || ! grep -qxF -- '  websearch: "deny"' "$f"; then
    printf '  failed assertion: webfetch/websearch scalar deny changed for %s\n' "$FILE_AG"
    rc=1
  fi
  return $rc
}

run_p4() {
  local root="$1"
  local rc=0
  local f="$root/$FILE_AG"
  local tok
  for tok in 'permission:' '  bash:' '  task:'; do
    if ! grep -qF -- "$tok" "$f"; then
      printf '  failed assertion: first-track token "%s" missing from %s\n' "$tok" "$f"
      rc=1
    fi
  done
  for tok in 'permissions:' '  shell:' '  subagent:'; do
    if grep -qF -- "$tok" "$f"; then
      printf '  failed assertion: V2-native token "%s" present in %s\n' "$tok" "$f"
      rc=1
    fi
  done
  return $rc
}

run_v1() {
  local root="$1" rc=0
  run_p1 "$root" || rc=1
  run_p2 "$root" || rc=1
  run_p3 "$root" || rc=1
  run_p4 "$root" || rc=1
  return $rc
}

# ---------------------------------------------------------------------------
# V2 checks (AG11's converted content).
# ---------------------------------------------------------------------------

run_v2() {
  local root="$1"
  local rc=0
  local f="$root/$FILE_V2"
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
  mkdir -p "$s/opencode_agentic" "$s/opencode_v2"
  cp "$REPO/$FILE_AG" "$s/$FILE_AG"
  cp "$REPO/$FILE_V2" "$s/$FILE_V2"
  printf '%s' "$s"
}

run_n1() {
  # QA case 1 — the tool name removed from the V2 body. The V2 content check
  # must go red; the V1 checks must stay green (V1 is a different file now).
  local rc=0 S
  S="$(new_scratch)"
  sed -i 's/Invoke the `qa_verifier` tool with the request;/Invoke the verifier tool with the request;/' "$S/$FILE_V2"

  if run_v2 "$S" > "$S/v2.out" 2>&1; then
    printf '  failed assertion: N1 V2 stayed green with the tool name removed\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/v2.out" | sed 's/^/  observed: /'
  fi
  if ! run_v1 "$S" > "$S/v1.out" 2>&1; then
    printf '  failed assertion: N1 the V1 checks went red although only V2 was mutated\n'; rc=1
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
  sed -i '/^  - action: shell$/a\    "qa-verifier *": "allow"' "$S/$FILE_V2"
  if run_v2 "$S" > "$S/v2a.out" 2>&1; then
    printf '  failed assertion: N2 V2 stayed green with a qa-verifier shell grant re-added\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/v2a.out" | sed 's/^/  observed: /'
  fi
  rm -rf "$S"

  S="$(new_scratch)"
  sed -i '/^  - action: qa_restore$/,$ s/^    effect: allow$/    effect: allow\n  - action: shell\n    resource: "*"\n    effect: allow/' "$S/$FILE_V2"
  if ! grep -qF '  - action: shell' "$S/$FILE_V2"; then
    printf '  failed assertion: N2 the scratch shell-allow rule was not inserted\n'; rc=1
  fi
  if run_v2 "$S" > "$S/v2b.out" 2>&1; then
    printf '  failed assertion: N2 V2 stayed green with an appended shell allow rule\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/v2b.out" | sed 's/^/  observed: /'
  fi
  rm -rf "$S"

  return $rc
}

run_n3() {
  # QA case 3 — the converted V2 text copied into the V1 tree. The V1 baseline
  # check must go red.
  local rc=0 S
  S="$(new_scratch)"
  cp "$S/$FILE_V2" "$S/$FILE_AG"

  if run_p2 "$S" > "$S/p2.out" 2>&1; then
    printf '  failed assertion: N3 the V1 baseline check stayed green on converted V2 text\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/p2.out" | sed 's/^/  observed: /'
  fi
  if ! run_v2 "$S" > "$S/v2.out" 2>&1; then
    printf '  failed assertion: N3 the V2 check went red on an untouched V2 file\n'; rc=1
  fi

  rm -rf "$S"
  return $rc
}

run_n4() {
  # QA case 4 — the regression gates stay distinguishable from a green run.
  # CQ05 leg: a mutated shipped V1 prompt yields exactly one MISMATCH.
  # AG03 V1 leg: a mutated V1 orchestrator is refused by the narrowing row.
  # AG03 V2 leg: the converted V2 root passes the suite (the AG11 positive).
  local rc=0 S
  S="$(mktemp -d)"

  # --- CQ05 leg -----------------------------------------------------------
  local fix="$S/fixture"
  if ! bash "$REPO/tests/test_cq05_frozen_fixture_qa.sh" --recreate mature "$fix" > "$S/cq05-recreate.out" 2>&1; then
    printf '  failed assertion: CQ05 --recreate failed\n'; rc=1
  else
    local qa="$fix/shipped/opencode_agentic/qa.md"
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

  # --- AG03 V1 leg --------------------------------------------------------
  local prompts="$S/prompts"
  cp -r "$REPO/opencode_agentic" "$prompts"
  node -e 'const fs=require("fs"),p=process.argv[1],lines=fs.readFileSync(p,"utf8").split("\n");let last=-1,inB=false;for(let i=0;i<lines.length;i++){if(/^ {2}bash:\s*$/.test(lines[i])){inB=true;continue;}if(inB&&/^ {4}/.test(lines[i]))last=i;else if(inB)break;}if(last===-1)throw new Error("no bash block");lines.splice(last+1,0,"    \"pytest *\": \"allow\"");fs.writeFileSync(p,lines.join("\n"));' "$prompts/orchestrator.md"

  if AG03_PROMPT_ROOT="$prompts" node "$REPO/tests/test_ag03_opencode_permissions.cjs" > "$S/ag03-neg.out" 2>&1; then
    printf '  failed assertion: AG03 mutated prompt root unexpectedly passed\n'; rc=1
  elif ! grep -qF 'FAIL: orchestrator: the "pytest *" grant is gone' "$S/ag03-neg.out"; then
    printf '  failed assertion: AG03 mutated run did not fail on the expected narrowing assertion\n'; rc=1
  fi

  if ! node "$REPO/tests/test_ag03_opencode_permissions.cjs" --negative-proofs > "$S/ag03-negproofs.out" 2>&1; then
    printf '  failed assertion: AG03 built-in --negative-proofs did not pass\n'; rc=1
  fi

  # --- AG03 V2 leg (the AG11 positive: the converted root passes) ----------
  if ! AG03_PROMPT_ROOT="$REPO/opencode_v2" node "$REPO/tests/test_ag03_opencode_permissions.cjs" > "$S/ag03-v2.out" 2>&1; then
    printf '  failed assertion: the AG03 suite does not pass at the converted V2 prompt root\n'
    grep -m3 '^FAIL' "$S/ag03-v2.out" | sed 's/^/  observed: /'
    rc=1
  fi

  rm -rf "$S"
  return $rc
}

run_n5() {
  # QA case 5 — the AG12 qualification omitted from a scratch V1 prompt. P2's
  # reconstructed HEAD comparison must go red while the direct frontmatter
  # comparison stays green: the reconstruction has teeth rather than passing
  # vacuously. Only scratch copies are touched.
  local rc=0 S hd
  S="$(new_scratch)"
  sed -i 's|That last phrase is about the shell deny-list floor only: the typed-tool permission rules for the QA tools ship with the V2 track'\''s configuration; this first track reaches the verifier through its narrow shell command grant.||' "$S/$FILE_AG"
  if grep -qF 'That last phrase is about the shell deny-list floor only' "$S/$FILE_AG"; then
    printf '  failed assertion: N5 the scratch qualification was not removed\n'; rc=1
  fi

  if run_p2 "$S" > "$S/p2.out" 2>&1; then
    printf '  failed assertion: N5 P2 stayed green with the AG12 qualification omitted\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/p2.out" | sed 's/^/  observed: /'
  fi

  hd="$(mktemp -d)"
  head_blob "$FILE_AG" > "$hd/head"
  frontmatter_of "$S/$FILE_AG" > "$hd/fm_e"
  frontmatter_of "$hd/head" > "$hd/fm_h"
  if ! cmp -s "$hd/fm_e" "$hd/fm_h"; then
    printf '  failed assertion: N5 the frontmatter comparison went red although only the body was mutated\n'; rc=1
  fi

  rm -rf "$hd" "$S"
  return $rc
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

main() {
  echo "AG10 — verifier command named in the QA bridge body (re-scoped by AG11)"
  echo "repo: $REPO"
  echo "HEAD: $(git -C "$REPO" rev-parse --short HEAD)"
  echo

  if run_p1 "$REPO"; then pass "P1 / A1 — literal name in the V1 verifier-command section"; else fail "P1 / A1 — literal name in the V1 verifier-command section"; fi
  if run_p2 "$REPO"; then pass "P2 / A2 — V1 byte-identical to its HEAD baseline"; else fail "P2 / A2 — V1 byte-identical to its HEAD baseline"; fi
  if run_p3 "$REPO"; then pass "P3 / A3 — V1 grant block unchanged"; else fail "P3 / A3 — V1 grant block unchanged"; fi
  if run_p4 "$REPO"; then pass "P4 / A4-part — V1 keeps the first-track idiom"; else fail "P4 / A4-part — V1 keeps the first-track idiom"; fi
  if run_v2 "$REPO"; then pass "V2 / AG11 — converted native permissions naming both tools"; else fail "V2 / AG11 — converted native permissions naming both tools"; fi

  echo
  echo "--- git diff --unified=0 (human record) ---"
  git -C "$REPO" --no-pager diff --unified=0 -- "$FILE_AG" "$FILE_V2" || true
  echo

  if run_n1; then pass "N1 / QA case 1 — V2 tool name removed"; else fail "N1 / QA case 1 — V2 tool name removed"; fi
  if run_n2; then pass "N2 / QA case 2 — shell grant re-added to V2"; else fail "N2 / QA case 2 — shell grant re-added to V2"; fi
  if run_n3; then pass "N3 / QA case 3 — converted V2 text in the V1 tree"; else fail "N3 / QA case 3 — converted V2 text in the V1 tree"; fi
  if run_n4; then pass "N4 / QA case 4 — CQ05 and AG03 legs, V1 red and V2 green distinguishable"; else fail "N4 / QA case 4 — CQ05 and AG03 legs, V1 red and V2 green distinguishable"; fi
  if run_n5; then pass "N5 / QA case 5 — AG12 qualification omitted, reconstructed baseline red and frontmatter green"; else fail "N5 / QA case 5 — AG12 qualification omitted, reconstructed baseline red and frontmatter green"; fi

  echo
  echo "summary: $PASS_N passed, $FAIL_N failed"
  [[ "$FAIL_N" -eq 0 ]]
}

main "$@"
