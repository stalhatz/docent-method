#!/usr/bin/env bash
# SO04 exercise for the Init age (owner SO04, covered age: init only).
#
# Owner: SO04 spec maturity score. Content, not mechanism: the frozen-fixture
# harness (CQ05) owns recreation/run/check; this file owns the actions and the
# expected answer. It exercises the shipped spec-prompt template and scale, the
# shipped selection-skill maturity rules, deterministic toy drafting and scoring
# against the published anchors, in-write score updates, below-threshold routing,
# the user override, the surfaced contradiction, and the implementation freeze.
#
# The toy-spec drafting cannot invoke a live LLM, so "draft through the shipped
# prompt" is realised as a deterministic scoring model over toy spec content
# written against the shipped template; the quality judgement stays with the
# human (CQ05's automation-prepares / human-disposes split). Marker lines
# (USER-QUESTION:, UNKNOWN:) are deterministic stand-ins for the prose signals
# the model reads.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: init <divergence> line on mismatch; the harness compares captured
# stdout against so04_maturity_init.golden.
set -u

AGE="init"
FIXTURE_ROOT="${FIXTURE_ROOT:?so04 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

# Read a frontmatter value: fm_value <file> <key>.
fm_value() {
  local f="$1" key="$2"
  grep -m1 "^${key}:" "$f" | sed -E "s/^${key}:[[:space:]]*//"
}

# Rewrite the maturity line in place.
set_maturity() {
  local f="$1" m="$2" tmp
  tmp="$(mktemp)"
  sed -E "s/^maturity:.*/maturity: ${m}/" "$f" > "$tmp"
  mv "$tmp" "$f"
}

# Deterministic maturity model over a toy spec's content, judged against the
# published anchors: a bare stub with an open user question and unknown
# feasibility scores at the bottom; a spec with a clear observable surface, a
# QA exercise, settled feasibility, and no user-only question scores at the top.
score_of() {
  local f="$1" s=1
  grep -q '^## Observable surface' "$f" && s=$((s + 2))
  grep -q '^## QA' "$f" && s=$((s + 3))
  grep -q '^## Related specs' "$f" && s=$((s + 1))
  grep -q 'UNKNOWN:' "$f" || s=$((s + 1))
  grep -q 'USER-QUESTION:' "$f" || s=$((s + 2))
  [[ $s -gt 10 ]] && s=10
  printf '%d' "$s"
}

# Assign (as the drafting agent would, in the same write) and return the score.
draft_score() {
  local f="$1" s
  s="$(score_of "$f")"
  set_maturity "$f" "$s"
  printf '%s' "$s"
}

# Selection routing over the score and the visible signals; below-threshold
# specs go to a non-planning terminal, never dropped.
route_of() {
  local f="$1" m
  if grep -q '^implemented_git_tag:' "$f"; then
    echo "excluded-implemented"; return
  fi
  m="$(fm_value "$f" maturity)"
  if grep -q 'USER-QUESTION:' "$f"; then
    echo "answer-open-questions"; return
  fi
  if [[ "$m" -ge 7 ]]; then
    echo "planning"; else
    echo "elaboration"
  fi
}

# A user instruction to plan wins over the score.
route_with_override() {
  local f="$1" wish="$2"
  if [[ "$wish" == "plan" ]]; then
    echo "planning"; return
  fi
  route_of "$f"
}

# Advisory read-time contradiction check: a top score beside a user question is
# surfaced, not silently trusted or auto-corrected.
surface_discrepancy() {
  local f="$1" m
  m="$(fm_value "$f" maturity)"
  if [[ "$m" == "10" ]] && grep -q 'USER-QUESTION:' "$f"; then
    echo "surfaced"; else
    echo "trusted"
  fi
}

# --- Shipped spec prompt: template order and self-sufficient scale ---
check_prompt() {
  local f="$1" label="$2" sl ml dl
  [[ -f "$f" ]] || fail "shipped spec prompt missing: $label"
  sl="$(grep -n '^size: <small/medium/big>$' "$f" | head -1 | cut -d: -f1)"
  ml="$(grep -n '^maturity: <1-10>$' "$f" | head -1 | cut -d: -f1)"
  dl="$(grep -n '^modified_date:' "$f" | head -1 | cut -d: -f1)"
  [[ -n "$sl" && -n "$ml" && -n "$dl" ]] || fail "shipped template incomplete in $label"
  [[ "$sl" -lt "$ml" && "$ml" -lt "$dl" ]] ||
    fail "maturity not ordered size<maturity<modified_date in $label"
  grep -q 'plain integer from 1 to 10' "$f" || fail "1-10 integer rule absent in $label"
  grep -q 'feasibility unknown' "$f" || fail "anchor 1 absent in $label"
  grep -q 'ready for planning' "$f" || fail "anchor 10 absent in $label"
  grep -q 'keeps the score it froze with' "$f" || fail "freeze rule absent in $label"
  grep -q 'surfaces the discrepancy' "$f" || fail "contradiction rule absent in $label"
  grep -q 'one-line rationale' "$f" || fail "report duty absent in $label"
}

check_prompt "$FIXTURE_ROOT/shipped/pi/prompts/spec.md" pi
check_prompt "$FIXTURE_ROOT/shipped/opencode/spec.md" opencode
check_prompt "$FIXTURE_ROOT/shipped/opencode_agentic/spec.md" opencode_agentic

# --- Shipped selection skills: Maturity column and below-threshold routing ---
SK_NEXT="$FIXTURE_ROOT/shipped/skills/next-specs-candidates/SKILL.md"
SK_BEST="$FIXTURE_ROOT/shipped/skills/best-next-spec/SKILL.md"
[[ -f "$SK_NEXT" && -f "$SK_BEST" ]] || fail "shipped selection skill missing"
grep -q 'Maturity' "$SK_NEXT" || fail "Maturity column absent from next-specs-candidates"
grep -q 'below the threshold' "$SK_NEXT" || fail "below-threshold routing absent from next-specs-candidates"
grep -q 'one-line rationale' "$SK_NEXT" || fail "score rationale absent from next-specs-candidates"
grep -q 'Maturity' "$SK_BEST" || fail "Maturity reading absent from best-next-spec"
grep -q 'below the threshold' "$SK_BEST" || fail "below-threshold routing absent from best-next-spec"
grep -q 'surface' "$SK_BEST" || fail "contradiction rule absent from best-next-spec"

# --- Real Init-age toy material: add / list / done, no tags ---
TOY="$FIXTURE_ROOT/toy"
[[ -f "$TOY/todo.js" ]] || fail "toy CLI missing at init"
cd "$TOY" || fail "cannot enter toy directory"
rm -f todo.json
out_add1="$(node todo.js add 'elaborate stub spec')" || fail "toy add exited $?"
[[ "$out_add1" == "added 1" ]] || fail "toy add printed '$out_add1'"
out_add2="$(node todo.js add 'elaborate lightly specified spec')" || fail "toy add exited $?"
[[ "$out_add2" == "added 2" ]] || fail "toy add printed '$out_add2'"
out_add3="$(node todo.js add 'implement fully specified spec')" || fail "toy add exited $?"
[[ "$out_add3" == "added 3" ]] || fail "toy add printed '$out_add3'"
out_list="$(node todo.js list)" || fail "toy list exited $?"
[[ "$out_list" == "$(printf '1: elaborate stub spec\n2: elaborate lightly specified spec\n3: implement fully specified spec')" ]] ||
  fail "toy list showed '$out_list'"

# --- Draft a stub, a lightly specified spec, and a fully specified spec ---
SPECS="$TOY/specs"
mkdir -p "$SPECS"

cat > "$SPECS/stub-spec.md" <<'EOF'
---
code: TST01
size: small
maturity: 0
modified_date: 2026-09-13
approaches: []
---

# Stub spec

## Introduction

A need exists, but what it is and whether it is worth doing are not yet clear.

## Open questions

USER-QUESTION: who is this for?
UNKNOWN: feasibility is not established.
EOF

cat > "$SPECS/lightly-spec.md" <<'EOF'
---
code: TST02
size: medium
maturity: 0
modified_date: 2026-09-13
approaches: []
---

# Lightly specified spec

## Introduction

A known need with a sketched direction and a stated observable surface.

## Target state

The toy to-do gains a predictable behaviour for the stated need.

## Observable surface

The user sees the stated behaviour change.

## Related specs

### Depends upon (if applicable)

None.

UNKNOWN: feasibility is not established.
EOF

cat > "$SPECS/fully-spec.md" <<'EOF'
---
code: TST03
size: medium
maturity: 0
modified_date: 2026-09-13
approaches: []
---

# Fully specified spec

## Introduction

A known need, fully debated, ready for planning.

## Target state

The toy to-do gains the stated behaviour, with its edges fixed.

## Observable surface

The user sees each stated behaviour change, with no open case.

## QA

A real-complexity exercise on the toy: add a task, list it, mark it done.

## Related specs

### Depends upon (if applicable)

None.
EOF

s_stub="$(draft_score "$SPECS/stub-spec.md")"
s_light="$(draft_score "$SPECS/lightly-spec.md")"
s_full="$(draft_score "$SPECS/fully-spec.md")"

[[ "$s_stub" -lt "$s_light" && "$s_light" -lt "$s_full" ]] ||
  fail "drafted scores not ordered M(stub)<M(lightly)<M(fully) ($s_stub,$s_light,$s_full)"
[[ "$(fm_value "$SPECS/stub-spec.md" maturity)" == "$s_stub" ]] ||
  fail "stub frontmatter does not carry the assigned score"
[[ "$(fm_value "$SPECS/fully-spec.md" maturity)" == "$s_full" ]] ||
  fail "fully specified frontmatter does not carry the assigned score"

# --- Selection routing and the user override (before elaboration changes it) ---
route_stub="$(route_of "$SPECS/stub-spec.md")"
route_light="$(route_of "$SPECS/lightly-spec.md")"
route_full="$(route_of "$SPECS/fully-spec.md")"
[[ "$route_full" == "planning" ]] ||
  fail "fully specified spec (${s_full}) not offered as a planning candidate"
[[ "$route_light" == "elaboration" ]] ||
  fail "below-threshold lightly specified spec not routed to elaboration"
[[ "$route_stub" == "answer-open-questions" ]] ||
  fail "stub not routed to answering open questions"
[[ "$(route_with_override "$SPECS/stub-spec.md" plan)" == "planning" ]] ||
  fail "explicit user instruction to plan a below-threshold spec not served"

# --- Elaboration: score rises in one write, then falls when a new unknown appears ---
cat > "$SPECS/lightly-spec.md" <<'EOF'
---
code: TST02
size: medium
maturity: 0
modified_date: 2026-09-13
approaches: []
---

# Lightly specified spec

## Introduction

A known need with a sketched direction and a stated observable surface.

## Target state

The toy to-do gains a predictable behaviour for the stated need.

## Observable surface

The user sees the stated behaviour change.

## QA

A real-complexity exercise on the toy: add a task, list it, mark it done.

## Related specs

### Depends upon (if applicable)

None.
EOF
s_light_a="$(draft_score "$SPECS/lightly-spec.md")"
[[ "$s_light_a" -gt "$s_light" ]] ||
  fail "elaboration did not raise the score in the same write ($s_light -> $s_light_a)"

cat > "$SPECS/lightly-spec.md" <<'EOF'
---
code: TST02
size: medium
maturity: 0
modified_date: 2026-09-13
approaches: []
---

# Lightly specified spec

## Introduction

A known need with a sketched direction and a stated observable surface.

## Target state

The toy to-do gains a predictable behaviour for the stated need.

## Observable surface

The user sees the stated behaviour change.

## QA

A real-complexity exercise on the toy: add a task, list it, mark it done.

## Open questions

UNKNOWN: the new integration is unproven.
EOF
s_light_b="$(draft_score "$SPECS/lightly-spec.md")"
[[ "$s_light_b" -lt "$s_light_a" ]] ||
  fail "a newly uncovered unknown did not lower the score ($s_light_a -> $s_light_b)"

# --- Deliberate contradiction: a claimed 10 beside a question only the user can answer ---
cat > "$SPECS/contradiction-spec.md" <<'EOF'
---
code: TST04
size: medium
maturity: 10
modified_date: 2026-09-13
approaches: []
---

# Contradiction spec

## Introduction

Claims the top score while still carrying a question only the user can answer.

## Open questions

USER-QUESTION: which of the two behaviours should win?
EOF
[[ "$(surface_discrepancy "$SPECS/contradiction-spec.md")" == "surfaced" ]] ||
  fail "claimed 10 beside a user question was not surfaced"

# --- Implementation freeze: score fixed, dropped from live selection ---
m_full_before="$(fm_value "$SPECS/fully-spec.md" maturity)"
cat > "$SPECS/fully-spec.md" <<'EOF'
---
code: TST03
size: medium
maturity: 10
modified_date: 2026-09-13
approaches: []
implemented_git_tag: specs/tst03/implemented
---

# Fully specified spec

## Introduction

A known need, fully debated, ready for planning.

## Target state

The toy to-do gains the stated behaviour, with its edges fixed.

## Observable surface

The user sees each stated behaviour change, with no open case.

## QA

A real-complexity exercise on the toy: add a task, list it, mark it done.

## Related specs

### Depends upon (if applicable)

None.
EOF
[[ "$(fm_value "$SPECS/fully-spec.md" maturity)" == "$m_full_before" ]] ||
  fail "maturity changed at implementation (froze at $m_full_before)"
[[ "$(route_of "$SPECS/fully-spec.md")" == "excluded-implemented" ]] ||
  fail "implemented spec still treated as a live selection candidate"

# --- Fixed, deterministic success output (no timestamps, no absolute paths) ---
echo "SO04 maturity Init-age exercise"
echo "prompt: maturity template ordered size<maturity<modified_date across 3 spec variants"
echo "prompt: 1-10 integer rule, anchors 1 and 10, freeze and contradiction rules present"
echo "skills: Maturity column and below-threshold routing in both selection skills"
echo "toy ops: add/list at init ($out_add1, $out_add2, $out_add3; 3 items listed)"
echo "draft scores: stub=$s_stub lightly=$s_light fully=$s_full"
echo "ordering: M(stub) < M(lightly) < M(fully)"
echo "routing: stub -> answer open questions; lightly -> elaborate first (below threshold, never dropped)"
echo "selection: fully=$s_full offered as a planning candidate"
echo "override: user plans a below-threshold spec -> served"
echo "elaboration: lightly rises in one write $s_light -> $s_light_a"
echo "new unknown: lightly falls in the next write $s_light_a -> $s_light_b"
echo "contradiction: claimed 10 beside a user question -> discrepancy surfaced"
echo "freeze: fully implemented at maturity $m_full_before -> out of live selection, score unchanged"
exit 0
