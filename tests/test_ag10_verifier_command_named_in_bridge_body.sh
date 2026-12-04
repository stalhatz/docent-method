#!/usr/bin/env bash
# AG10 — the verifier command named in the QA bridge body.
#
# Purpose
#   Mechanical proof of assertions A1–A4 for AG10: the literal verifier command
#   `qa-verifier` is named in the model-visible body of the `## Verifier command`
#   section of both shipped bridge prompts (opencode_agentic/qa.md and
#   opencode_v2/qa.md), the two files stay byte-identical, the frontmatter grant
#   is unchanged, both trees keep their first-track-shaped permission syntax,
#   and every one of those checks is shown to bite via scratch-copy negatives
#   N1–N4 (QA cases 1–4).
#
# Usage
#   bash tests/test_ag10_verifier_command_named_in_bridge_body.sh
#
#   The script is standalone: it is wired into no other harness. It reads the
#   real shipped files, and for A2/A3 it compares each against `git show
#   HEAD:<path>`. The A2 reconstruction now also inverts the six SO09 §3.3 body
#   deltas before the HEAD comparison; it reverses the AG10 name change only
#   when HEAD predates AG10, so on this branch (HEAD already carries AG10) the
#   named command stays in the baseline. Run it BEFORE the landing commit, while
#   HEAD still holds the pre-SO09 text. After landing, the baseline comparison is
#   expected to be obsolete (HEAD will already carry the change), which is why
#   this proof is a drafting/landing gate rather than a permanent regression.
#
#   N3 invokes the two existing regression gates as negative proof
#   (tests/test_cq05_frozen_fixture_qa.sh and
#   tests/test_ag03_opencode_permissions.cjs) over scratch copies only; the live
#   repository is never mutated. Every scratch tree is removed at the end.
#
# Exit: 0 if every check passes, 1 otherwise.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$SCRIPT_DIR")"

FILE_AG="opencode_agentic/qa.md"
FILE_V2="opencode_v2/qa.md"

OLD_SENTENCE='Invoke the verifier CLI.'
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

# The `## Verifier command` section: from that heading up to (not including)
# the next `^## ` heading.
section_of() {
  awk 'BEGIN{inS=0}
    /^## Verifier command$/ {inS=1; next}
    inS && /^## / {inS=0}
    inS {print}' "$1"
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

# The post-call cleanup section (the pinned L48-onward region) to EOF.
cleanup_of() {
  awk '/^## Post-call project-state cleanup$/ {p=1} p {print}' "$1"
}

# Every `## ` heading line, in order.
headings_of() {
  grep '^## ' "$1" || true
}

# HEAD blob of a repo-relative path.
head_blob() {
  git -C "$REPO" show "HEAD:$1"
}

# Reconstruct the baseline from a (possibly edited) file by reversing the six
# SO09 §3.3 body replacements. The expressions with backticks and apostrophes
# use a double-quoted form so both stay literal. The AG10 name change is
# reversed separately in run_p2, and only when HEAD still predates AG10 — the
# AG10 landing is already in HEAD on this branch, so recon must otherwise keep
# the named command to match it.
reconstruct_baseline() {
  sed \
    -e "s|You hold the bounded, numbered list the orchestrator handed you — the checks this quality-assurance exercise is to establish —|You hold the spec's intent and basic hypotheses — what the quality-assurance exercise is trying to establish —|" \
    -e "s|Use exactly the bounded, numbered list the orchestrator handed you — the newly added behaviour the automatic tests did not check — phrased as instructions you would give a person. Derive nothing from the landing spec's sections; no checklist is rebuilt from a specification.|Build the list from the landing spec's \`## Observable surface\` and \`## QA\` sections — the concrete testing surface, real data, inputs, fixtures and expected behaviour — phrased as instructions you would give a person.|" \
    -e "s|It carries the bounded, numbered list you handed over (or a reference to it),|It carries the landing spec's identity, the checklist you handed over (or a reference to it),|" \
    -e 's|hand back the bounded, numbered list the orchestrator handed you|hand back the checklist you built|' \
    -e "s|rebuild the request again from the bounded, numbered list the orchestrator handed for this delegation|build the request again from this landing spec's observable surface and QA section|" \
    -e 's|you recognise it using the bounded list you hold|you recognise it using the spec intent you hold|' \
    "$1"
}

# Reverse the AG10 name change (used only when HEAD predates AG10).
reconstruct_pre_ag10_name() {
  sed 's|Invoke the verifier command `qa-verifier` (the verifier CLI)\.|Invoke the verifier CLI.|' "$1"
}

# ---------------------------------------------------------------------------
# Positive checks. Each returns 0 when every assertion holds and prints the
# failing assertion(s) otherwise.
# ---------------------------------------------------------------------------

run_p1() {
  local root="$1" rc=0
  local f_ag="$root/$FILE_AG" f_v2="$root/$FILE_V2" f
  for f in "$f_ag" "$f_v2"; do
    if ! section_of "$f" | grep -qF -- "$TOKEN"; then
      printf '  failed assertion: literal %s absent from the verifier-command section of %s\n' "$TOKEN" "$f"
      rc=1
    fi
    if ! section_of "$f" | grep -qF -- "$NEW_SENTENCE"; then
      printf '  failed assertion: pinned sentence absent from the verifier-command section of %s\n' "$f"
      rc=1
    fi
    if body_outside_section "$f" | grep -qF -- 'qa-verifier'; then
      printf '  failed assertion: literal qa-verifier leaks outside the verifier-command section of %s\n' "$f"
      rc=1
    fi
  done
  if ! grep -qF -- "$NEW_SENTENCE" "$f_ag" || ! grep -qF -- "$NEW_SENTENCE" "$f_v2"; then
    printf '  failed assertion: the pinned sentence is not present in both trees\n'
    rc=1
  fi
  return $rc
}

run_p2() {
  local root="$1" rc=0
  local f_ag="$root/$FILE_AG" f_v2="$root/$FILE_V2"
  local pair rel f tmpd n

  if ! cmp -s "$f_ag" "$f_v2"; then
    printf '  failed assertion: the two prompt files are not byte-identical\n'
    rc=1
  fi

  for pair in "$FILE_AG|$f_ag" "$FILE_V2|$f_v2"; do
    rel="${pair%%|*}"
    f="${pair#*|}"
    tmpd="$(mktemp -d)"

    reconstruct_baseline "$f" > "$tmpd/recon"
    head_blob "$rel" > "$tmpd/head"
    # If HEAD still predates AG10, reverse the name change too so the baseline
    # matches. On a post-AG10 HEAD the name is already part of the baseline.
    if grep -qF -- 'Invoke the verifier CLI.' "$tmpd/head"; then
      reconstruct_pre_ag10_name "$tmpd/recon" > "$tmpd/recon.ag10"
      mv "$tmpd/recon.ag10" "$tmpd/recon"
    fi
    if ! cmp -s "$tmpd/recon" "$tmpd/head"; then
      printf '  failed assertion: baseline reconstruction differs from HEAD for %s\n' "$rel"
      rc=1
    fi

    frontmatter_of "$f" > "$tmpd/fm_e"
    frontmatter_of "$tmpd/head" > "$tmpd/fm_h"
    if ! cmp -s "$tmpd/fm_e" "$tmpd/fm_h"; then
      printf '  failed assertion: frontmatter block not byte-identical to HEAD for %s\n' "$rel"
      rc=1
    fi

    cleanup_of "$tmpd/recon" > "$tmpd/cl_e"
    cleanup_of "$tmpd/head" > "$tmpd/cl_h"
    if ! cmp -s "$tmpd/cl_e" "$tmpd/cl_h"; then
      printf '  failed assertion: cleanup section not byte-identical to HEAD for %s\n' "$rel"
      rc=1
    fi

    headings_of "$f" > "$tmpd/hd_e"
    headings_of "$tmpd/head" > "$tmpd/hd_h"
    if ! cmp -s "$tmpd/hd_e" "$tmpd/hd_h"; then
      printf '  failed assertion: section headings not byte-identical to HEAD for %s\n' "$rel"
      rc=1
    fi

    n="$(wc -l < "$f")"
    if [[ "$n" -ne 91 ]]; then
      printf '  failed assertion: %s is not 91 lines (got %s)\n' "$rel" "$n"
      rc=1
    fi

    rm -rf "$tmpd"
  done
  return $rc
}

run_p3() {
  local root="$1" rc=0
  local pair rel f tmpd

  for pair in "$FILE_AG|$root/$FILE_AG" "$FILE_V2|$root/$FILE_V2"; do
    rel="${pair%%|*}"
    f="${pair#*|}"

    tmpd="$(mktemp -d)"
    head_blob "$rel" > "$tmpd/head"
    frontmatter_of "$f" > "$tmpd/fm_e"
    frontmatter_of "$tmpd/head" > "$tmpd/fm_h"
    if ! cmp -s "$tmpd/fm_e" "$tmpd/fm_h"; then
      printf '  failed assertion: frontmatter/grant block changed vs HEAD for %s\n' "$rel"
      rc=1
    fi
    rm -rf "$tmpd"

    if [[ "$(sed -n '22p' "$f")" != '    "qa-verifier *": "allow"' ]]; then
      printf '  failed assertion: L22 is not the qa-verifier grant for %s\n' "$rel"
      rc=1
    fi
    if [[ "$(sed -n '23p' "$f")" != '    "qa-restore *": "allow"' ]]; then
      printf '  failed assertion: L23 is not the qa-restore grant for %s\n' "$rel"
      rc=1
    fi
    if [[ "$(sed -n '21p' "$f")" != '    "*": "deny"' ]]; then
      printf '  failed assertion: L21 is not the bash deny-all for %s\n' "$rel"
      rc=1
    fi
    if [[ "$(sed -n '12p' "$f")" != '    "*": "deny"' ]] || [[ "$(sed -n '14p' "$f")" != '    "*": "deny"' ]]; then
      printf '  failed assertion: write/edit deny-all changed for %s\n' "$rel"
      rc=1
    fi
    if ! grep -qxF -- '  task: "deny"' "$f"; then
      printf '  failed assertion: task scalar deny changed for %s\n' "$rel"
      rc=1
    fi
    if ! grep -qxF -- '  webfetch: "deny"' "$f" || ! grep -qxF -- '  websearch: "deny"' "$f"; then
      printf '  failed assertion: webfetch/websearch scalar deny changed for %s\n' "$rel"
      rc=1
    fi
  done
  return $rc
}

run_p4() {
  local root="$1" rc=0
  local f tok
  for f in "$root/$FILE_AG" "$root/$FILE_V2"; do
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
  done
  return $rc
}

# ---------------------------------------------------------------------------
# Negative proofs (QA cases 1–4). Each mutates scratch copies only.
# ---------------------------------------------------------------------------

run_n1() {
  # QA case 1 — the name removed from one body. P1 and P2 must go red; P3
  # (the grant) must stay green, proving the grant was never the thing checked.
  local rc=0 S
  S="$(mktemp -d)"
  mkdir -p "$S/opencode_agentic" "$S/opencode_v2"
  cp "$REPO/$FILE_AG" "$S/$FILE_AG"
  cp "$REPO/$FILE_V2" "$S/$FILE_V2"
  sed -i 's/Invoke the verifier command `qa-verifier` (the verifier CLI)\./Invoke the verifier CLI./' "$S/$FILE_V2"

  if run_p1 "$S" > "$S/p1.out" 2>&1; then
    printf '  failed assertion: N1 P1 stayed green with the name removed from one body\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/p1.out" | sed 's/^/  observed: /'
  fi
  if run_p2 "$S" > "$S/p2.out" 2>&1; then
    printf '  failed assertion: N1 P2 stayed green although the files differ\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/p2.out" | sed 's/^/  observed: /'
  fi
  if ! run_p3 "$S" > "$S/p3.out" 2>&1; then
    printf '  failed assertion: N1 P3 (grant) went red, but removing the name must not touch the grant\n'; rc=1
  fi

  rm -rf "$S"
  return $rc
}

run_n2() {
  # QA case 2 — a permission entry added. P3 must go red on the frontmatter
  # comparison; P1 stays green because only the grant was touched.
  local rc=0 S
  S="$(mktemp -d)"
  mkdir -p "$S/opencode_agentic" "$S/opencode_v2"
  cp "$REPO/$FILE_AG" "$S/$FILE_AG"
  cp "$REPO/$FILE_V2" "$S/$FILE_V2"
  sed -i '/    "qa-verifier \*": "allow"/a\    "cat *": "allow"' "$S/$FILE_AG"

  if run_p3 "$S" > "$S/p3.out" 2>&1; then
    printf '  failed assertion: N2 P3 stayed green after a permission entry was added\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/p3.out" | sed 's/^/  observed: /'
  fi
  if ! run_p1 "$S" > "$S/p1.out" 2>&1; then
    printf '  failed assertion: N2 P1 went red, but only the grant was mutated\n'; rc=1
  fi

  rm -rf "$S"
  return $rc
}

run_n3() {
  # QA case 3 — a broken prompt root is distinguishable from a green one.
  # Two legs, both over scratch copies: CQ05 (frozen-fixture) and AG03
  # (permission suite). Each leg is green over the unmoved tree and red over
  # the mutated one.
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

  # --- AG03 leg -----------------------------------------------------------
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

  rm -rf "$S"
  return $rc
}

run_n4() {
  # QA case 4 — a half conversion in the V2 tree only. Byte-parallelism and the
  # V2-native-token check must go red, while the first tree stays clean.
  local rc=0 S
  S="$(mktemp -d)"
  mkdir -p "$S/opencode_agentic" "$S/opencode_v2"
  cp "$REPO/$FILE_AG" "$S/$FILE_AG"
  cp "$REPO/$FILE_V2" "$S/$FILE_V2"
  sed -i -e 's/^permission:/permissions:/' -e 's/^  bash:/  shell:/' -e 's/^  task:/  subagent:/' "$S/$FILE_V2"

  if run_p2 "$S" > "$S/p2.out" 2>&1; then
    printf '  failed assertion: N4 P2 stayed green after a half conversion\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/p2.out" | sed 's/^/  observed: /'
  fi
  if run_p4 "$S" > "$S/p4.out" 2>&1; then
    printf '  failed assertion: N4 P4 stayed green after a half conversion\n'; rc=1
  else
    grep -m1 'failed assertion' "$S/p4.out" | sed 's/^/  observed: /'
  fi
  if grep -qE '^(permissions:|  shell:|  subagent:)' "$S/$FILE_AG"; then
    printf '  failed assertion: N4 the first tree was not left clean by the half conversion\n'; rc=1
  fi

  rm -rf "$S"
  return $rc
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

main() {
  echo "AG10 — verifier command named in the QA bridge body"
  echo "repo: $REPO"
  echo "HEAD: $(git -C "$REPO" rev-parse --short HEAD)"
  echo

  if run_p1 "$REPO"; then pass "P1 / A1 — literal name in the verifier-command section of the body"; else fail "P1 / A1 — literal name in the verifier-command section of the body"; fi
  if run_p2 "$REPO"; then pass "P2 / A2 — byte-parallel and baseline-confined"; else fail "P2 / A2 — byte-parallel and baseline-confined"; fi
  if run_p3 "$REPO"; then pass "P3 / A3 — grant block unchanged"; else fail "P3 / A3 — grant block unchanged"; fi
  if run_p4 "$REPO"; then pass "P4 / A4-part — conversion boundary"; else fail "P4 / A4-part — conversion boundary"; fi

  echo
  echo "--- git diff --unified=0 (human record) ---"
  git -C "$REPO" --no-pager diff --unified=0 -- "$FILE_AG" "$FILE_V2" || true
  echo

  if run_n1; then pass "N1 / QA case 1 — name removed from one body"; else fail "N1 / QA case 1 — name removed from one body"; fi
  if run_n2; then pass "N2 / QA case 2 — permission entry added"; else fail "N2 / QA case 2 — permission entry added"; fi
  if run_n3; then pass "N3 / QA case 3 — broken root distinguishable from green"; else fail "N3 / QA case 3 — broken root distinguishable from green"; fi
  if run_n4; then pass "N4 / QA case 4 — half conversion"; else fail "N4 / QA case 4 — half conversion"; fi

  echo
  echo "summary: $PASS_N passed, $FAIL_N failed"
  [[ "$FAIL_N" -eq 0 ]]
}

main "$@"
