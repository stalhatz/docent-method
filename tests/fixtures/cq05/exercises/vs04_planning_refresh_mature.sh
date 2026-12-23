#!/usr/bin/env bash
# VS04 exercise for the Mature age (owner VS04, covered age: mature only).
#
# Owner: VS04 planning-document refresh at spec landing. Content, not
# mechanism: the frozen-fixture harness (CQ05) owns recreation/run/check; this
# file owns the actions and the expected answer. It asserts the refresh duty on
# its seven shipped surfaces in the two runtime idioms (both orchestrators, the
# single shared session skill, both roadmap prompts, both project-planner
# prompts), their byte-identity across the trees they repeat in, the
# byte-stability of the step-14 discovery lines and their flag semantics, the
# positive/minimal wording (no design-time disambiguation in any added block),
# and the absence of the duty from the two session-child prompts. Then it walks
# a seeded managed project with real git: a member roadmap, a mention-only
# roadmap, an already-correct member, an unreferenced roadmap, a project plan,
# the four existence combinations, the never-ask flags present and untouched,
# and the branch-commit routing of the refresh inside the landing squash.
#
# A live LLM cannot run inside the fixture, so the refresh is realised as a
# narrow deterministic model over real material and real git: the roadmaps and
# the plan are edited by the model exactly at the depth the shipped prompts
# describe (status, date, pointer, dependency, a mention sentence, a diagram
# tag, a milestone, a narration line, a decision point), and the quality
# judgement stays with the human (CQ05's automation-prepares / human-disposes
# split). All scratch work lives under $FIXTURE_ROOT/vs04-work/ (wiped and
# recreated every invocation); $FIXTURE_ROOT/toy is never mutated.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against vs04_planning_refresh_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?vs04 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from fixture"

# ---------------------------------------------------------------------------
# 1. Shipped-prompt assertions (read from all shipped trees regardless of
#    VARIANT, so the emitted summary is variant-independent).
# ---------------------------------------------------------------------------
OR_AG="$SHIPPED/opencode_v2/orchestrator.md"
OR_PI="$SHIPPED/pi/prompts/orchestrator.md"
RM_AG="$SHIPPED/opencode_v2/roadmap.md"
RM_PI="$SHIPPED/pi/prompts/roadmap.md"
PP_AG="$SHIPPED/opencode_v2/projectplanner.md"
PP_PI="$SHIPPED/pi/prompts/projectplanner.md"
SK="$SHIPPED/skills/non-interactive-session/SKILL.md"
SC_AG="$SHIPPED/opencode_v2/sessionchild.md"
SC_PI="$SHIPPED/pi/prompts/sessionchild.md"

step15_line() { sed -n '/^15\. During the cycle/p' "$1"; }
refresh_bullet() { grep -F 'Planning-document refresh (mandatory landing duty)' "$1"; }
role_block() { awk '/^### Landing refresh \(bounded\)$/{f=1; print; next} f && /^#{1,3} /{exit} f' "$1"; }
accept_line() { sed -n '/^- \*\*accept\*\*/p' "$1"; }
discard_line() { sed -n '/^- \*\*discard\*\*/p' "$1"; }
at_landing_line() { sed -n '/^- \*\*At landing\*\*/p' "$1"; }
exceptional_line() { sed -n '/^- \*\*Exceptional commits\*\*/p' "$1"; }
version_contract_block() { sed -n '/^## Version contract/,/^## Layered voice/p' "$1"; }
discovery_lines() { grep '^    - Discovery moment:' "$1"; }
md_section() {
  awk -v h="$2" '
    $0 == h { found = 1 }
    found && /^## / && $0 != h { exit }
    found { print }
  ' "$1"
}

# The step-14 discovery-moment lines, pinned verbatim from the shipped prompts
# at implementation time. They are the same in both trees and must stay so.
DISCOVERY_APPROACHES_PIN="$(cat <<'PIN'
    - Discovery moment: approaches. If the `never-ask-approaches` line is absent from `AGENTS.local.md` AND a horizontal decision is judged recurrent here (e.g. recurrence across specs, contradictions, re-litigation) AND no No was given recently in this conversation, you MAY present a single salient Yes/No/Never offer under Layered voice to capture it via the `approach` subagent. Silent skip otherwise — never mention the skipped layer.
PIN
)"
DISCOVERY_ROADMAPS_PIN="$(cat <<'PIN'
    - Discovery moment: roadmaps (canonical here; evaluable wherever accumulation is noticed). If the `never-ask-roadmaps` line is absent from `AGENTS.local.md` AND spec accumulation is judged to invite grouping (e.g. orphaned count, connection strength, vague or epic-sized specs) AND no No was given recently in this conversation, you MAY present a single salient Yes/No/Never offer under Layered voice to group via the `roadmap` subagent. The sibling `projectplanner` calendar check at this step follows the calendar moment under `never-ask-project-plan` the same way. Silent skip otherwise — never mention skipped layers.
PIN
)"

# The added orchestrator blocks are byte-identical across the two trees and
# carry the positive duty; the step-15 ordering is bump kind -> refresh ->
# version bump -> squash.
for o in "$OR_AG" "$OR_PI"; do
  [[ -f "$o" ]] || fail "orchestrator prompt missing: $o"
  [[ "$(refresh_bullet "$o" | wc -l)" -eq 1 ]] || fail "refresh sub-bullet not present exactly once in $o"
  rb="$(refresh_bullet "$o")"
  for tok in \
    'mandatory landing duty' \
    'refresh them on the branch before the squash forms' \
    'after the bump kind is determined' \
    'Every roadmap the spec is part of is updated in full' \
    'implemented status with the landing date' \
    'the next pointer advanced' \
    'the dependencies it satisfied resolved' \
    'only mentions it is verified and minimally corrected' \
    'does not reference it gets no work' \
    'status plus sequencing depth' \
    'branch commits in branch-commit mode so the squash carries them' \
    'surface it with the options'; do
    grep -qF "$tok" <<<"$rb" || fail "refresh duty token missing from $o: $tok"
  done
  s15="$(step15_line "$o")"
  [[ -n "$s15" ]] || fail "step-15 line missing from $o"
  [[ "$s15" == *"bump kind"*"refresh the planning documents"*"squash merge forms"* ]] ||
    fail "step-15 order is not bump kind -> refresh -> squash in $o"
  al="$(at_landing_line "$o")"
  grep -qF 'refresh the planning documents (step 15' <<<"$al" ||
    fail "version-contract at-landing bullet lacks the refresh in $o"
  [[ "$al" == *"refresh the planning documents (step 15"*"author the single version-file edit"* ]] ||
    fail "version-contract refresh does not precede the version-file authoring in $o"
  grep -qF 'planning-document refresh rides that commit' <<<"$(exceptional_line "$o")" ||
    fail "exceptional direct commit does not carry the refresh in $o"
  for pin in "$DISCOVERY_APPROACHES_PIN" "$DISCOVERY_ROADMAPS_PIN"; do
    grep -qxF "$pin" <<<"$(discovery_lines "$o")" || fail "step-14 discovery line changed in $o"
  done
  for sec in '## Discovery initiative' '## Discovery offer shape (Yes/No/Never under Layered voice)'; do
    for flag in never-ask-roadmaps never-ask-approaches never-ask-project-plan; do
      md_section "$o" "$sec" | grep -qF "$flag" ||
        fail "flag semantics lost from '$sec' in $o: $flag"
    done
  done
done
[[ "$(step15_line "$OR_AG")" == "$(step15_line "$OR_PI")" ]] ||
  fail "step-15 landing line differs between opencode_v2 and pi orchestrators"
[[ "$(refresh_bullet "$OR_AG")" == "$(refresh_bullet "$OR_PI")" ]] ||
  fail "refresh sub-bullet differs between opencode_v2 and pi orchestrators"
[[ "$(version_contract_block "$OR_AG")" == "$(version_contract_block "$OR_PI")" ]] ||
  fail "version-contract blocks differ between opencode_v2 and pi orchestrators"
[[ "$(md_section "$OR_AG" '## Discovery initiative')" == "$(md_section "$OR_PI" '## Discovery initiative')" ]] ||
  fail "Discovery initiative sections differ between the two orchestrators"
[[ "$(md_section "$OR_AG" '## Discovery offer shape (Yes/No/Never under Layered voice)')" == "$(md_section "$OR_PI" '## Discovery offer shape (Yes/No/Never under Layered voice)')" ]] ||
  fail "Discovery offer shape sections differ between the two orchestrators"

# Shared skill: the refresh precedes the squash in the accept verdict, is stated
# once, and the discard verdict leaves the planning documents untouched. Every
# VS02/NS01 pin survives.
[[ -f "$SK" ]] || fail "non-interactive-session skill missing"
acc="$(accept_line "$SK")"
[[ -n "$acc" ]] || fail "skill accept verdict missing"
for tok in 'refresh the planning documents on the branch first' "orchestrator's mandatory landing duty" 'through the roadmap and projectplanner roles' 'branch-commit mode'; do
  grep -qF "$tok" <<<"$acc" || fail "skill accept beat lacks: $tok"
done
[[ "$acc" == *"refresh the planning documents on the branch first"*"land the accepted work by squash"* ]] ||
  fail "skill accept beat does not refresh before the squash"
[[ "$(grep -cF 'refresh the planning documents' "$SK")" -eq 1 ]] ||
  fail "skill refresh phrase is not stated exactly once"
grep -qF 'the planning documents stay untouched' <<<"$(discard_line "$SK")" ||
  fail "skill discard verdict does not leave planning untouched"
for tok in \
  'land the accepted work by squash' \
  '--no-ff' \
  'squash body naming the `ns/…` branch' \
  'strip the branch-only session notes before the squash commit forms' \
  'versionner branch-commit mode' \
  'branch list is the mandate' \
  'NS-TERMINAL' \
  'NS-STATUS'; do
  grep -qF -- "$tok" "$SK" || fail "VS02/NS01 skill pin lost: $tok"
done

# Roadmap role x2: the bounded landing-refresh block with the three labelled
# tiers, the structure-preservation rule, the no-planning-numbers rule, the
# status-and-sequencing bound, the escalation and the metadata update.
for r in "$RM_AG" "$RM_PI"; do
  [[ -f "$r" ]] || fail "roadmap prompt missing: $r"
  blk="$(role_block "$r")"
  grep -qF '### Landing refresh (bounded)' <<<"$blk" || fail "landing refresh block absent from $r"
  for tok in \
    'Member' \
    'Mentioned' \
    'Not referenced' \
    'tracked place in the ordering structure' \
    'its status becomes implemented with the landing date' \
    'it leaves the planned or next set' \
    'the next pointer advances' \
    'dependencies the completion satisfies' \
    'already reads implemented is verified against those facts' \
    'correct it minimally when it does not' \
    'Restructure nothing for a mention: no row, node, sequence step, or done-section entry is added, moved, or reordered' \
    'a status column stays a status column' \
    'adds no planning numbers' \
    'status and sequencing' \
    'not re-discussed or re-scoped' \
    'surface the conflict' \
    'Record the landing date; if you name the implementation marker, name its deterministic tag path, never a commit hash' \
    'modified_date'; do
    grep -qF "$tok" <<<"$blk" || fail "roadmap refresh token missing from $r: $tok"
  done
done
[[ "$(role_block "$RM_AG")" == "$(role_block "$RM_PI")" ]] ||
  fail "roadmap landing-refresh blocks differ between opencode_v2 and pi"

# Project-planner role x2: the bounded plan refresh at status-plus-sequencing
# depth, with the not-re-planned bound, the escalation and the metadata update.
for p in "$PP_AG" "$PP_PI"; do
  [[ -f "$p" ]] || fail "projectplanner prompt missing: $p"
  pblk="$(role_block "$p")"
  grep -qF '### Landing refresh (bounded)' <<<"$pblk" || fail "landing refresh block absent from $p"
  for tok in \
    'status plus sequencing depth' \
    'implemented in every table and diagram that carries it' \
    'calendar bars and milestones' \
    'done or reached' \
    'narration states what is now true' \
    'sequencing and decision points' \
    'not re-planned' \
    'objective hierarchy, the selected scenario and its rationale' \
    'surface the conflict' \
    'Record the landing date; if you name the implementation marker, name its deterministic tag path, never a commit hash' \
    'modified_date'; do
    grep -qF "$tok" <<<"$pblk" || fail "projectplanner refresh token missing from $p: $tok"
  done
done
[[ "$(role_block "$PP_AG")" == "$(role_block "$PP_PI")" ]] ||
  fail "projectplanner landing-refresh blocks differ between opencode_v2 and pi"

# Children x2: the refresh duty stays with the parent at accept, never the child.
for sc in "$SC_AG" "$SC_PI"; do
  [[ -f "$sc" ]] || fail "sessionchild prompt missing: $sc"
  grep -qF 'Planning-document refresh' "$sc" && fail "sessionchild carries the refresh duty: $sc"
  grep -qF 'refresh the planning documents' "$sc" && fail "sessionchild carries the refresh duty: $sc"
done

# Positive/minimal wording: the design-time disambiguations are absent from
# every added block (the directory-gating contrast, future-facing versus
# historical, offer suppression, and the "not a discovery offer" clause).
check_positive_minimal() {
  local label="$1" text="$2" tok
  [[ -n "$text" ]] || fail "added block empty: $label"
  for tok in directory folder historical future suppress never-ask 'Yes/No/Never' discovery offer; do
    grep -qiF "$tok" <<<"$text" && fail "design-time disambiguation '$tok' in added block: $label"
  done
}
check_positive_minimal "O1 (opencode_v2)" "$(refresh_bullet "$OR_AG")"
check_positive_minimal "O1 (pi)" "$(refresh_bullet "$OR_PI")"
check_positive_minimal "version-contract at landing (opencode_v2)" "$(at_landing_line "$OR_AG")"
check_positive_minimal "version-contract at landing (pi)" "$(at_landing_line "$OR_PI")"
check_positive_minimal "version-contract exceptional (opencode_v2)" "$(exceptional_line "$OR_AG")"
check_positive_minimal "version-contract exceptional (pi)" "$(exceptional_line "$OR_PI")"
check_positive_minimal "skill accept" "$acc"
check_positive_minimal "skill discard" "$(discard_line "$SK")"
check_positive_minimal "R1 (opencode_v2)" "$(role_block "$RM_AG")"
check_positive_minimal "R1 (pi)" "$(role_block "$RM_PI")"
check_positive_minimal "P1 (opencode_v2)" "$(role_block "$PP_AG")"
check_positive_minimal "P1 (pi)" "$(role_block "$PP_PI")"

# ---------------------------------------------------------------------------
# 2. Real managed-project material: seed a project, model the refresh at the
#    shipped depth, and assert the outcomes over real files and real git.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/vs04-work"
rm -rf "$WORK"
mkdir -p "$WORK"

LANDING_DATE="2026-09-23"
export GIT_AUTHOR_NAME="VS04 QA" GIT_AUTHOR_EMAIL="vs04-qa@example.invalid"
export GIT_COMMITTER_NAME="VS04 QA" GIT_COMMITTER_EMAIL="vs04-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-09-23T12:00:00+00:00" GIT_COMMITTER_DATE="2026-09-23T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

REFRESH_LOG="$WORK/refresh.log"

seed_spec() {
  local proj="$1"
  mkdir -p "$proj/specs"
  cat > "$proj/specs/AA01_demo.md" <<'EOF'
---
code: AA01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# AA01 demo

## Target state

The shared helper exists and its first consumer can use it.
EOF
}

seed_common() {
  local proj="$1"
  mkdir -p "$proj"
  printf '1.2.3\n' > "$proj/VERSION"
  cat > "$proj/CONTRIBUTING.md" <<'EOF'
# Contributing

## Versioning

The version lives in the `VERSION` file. Each commit that lands on the shared
branch updates it with one bump.
EOF
  cat > "$proj/AGENTS.local.md" <<'EOF'
never-ask-roadmaps
never-ask-approaches
never-ask-project-plan
EOF
  seed_spec "$proj"
}

seed_rm_a() {
  cat > "$1/roadmaps/RM_A.md" <<'EOF'
---
modified_date: 2026-09-01
approaches: []
---

# Roadmap: Alpha

## Long-term ambition

Deliver the alpha capability set.

## Selected scenario

```mermaid
flowchart LR
    AA01[AA01 - foundation] --> BB01[BB01 - next capability]
```

## Planned specs

| Order | Spec | Status |
|---|---|---|
| 1 | AA01 | planned |
| 2 | BB01 | planned |

Next: AA01

BB01 depends on AA01

## Done

- none yet

When AA01 lands, BB01 reuses its shared helper.
EOF
}

seed_rm_b() {
  cat > "$1/roadmaps/RM_B.md" <<'EOF'
---
modified_date: 2026-09-01
approaches: []
---

# Roadmap: Beta

## Long-term ambition

Deliver the beta capability set.

## Selected scenario

```mermaid
flowchart LR
    DD01[DD01 - beta capability]
```

## Planned specs

| Order | Spec | Status |
|---|---|---|
| 1 | DD01 | planned |

Next: DD01

## Done

- none yet

AA01 will introduce the shared helper.

| Spec | Rationale |
|---|---|
| DD01 | DD01 builds on AA01's helper once it lands. |
EOF
}

seed_rm_c() {
  cat > "$1/roadmaps/RM_C.md" <<'EOF'
---
modified_date: 2026-08-15
approaches: []
---

# Roadmap: Gamma

## Long-term ambition

Deliver the gamma capability set.

## Selected scenario

```mermaid
flowchart LR
    CC01[CC01 - gamma capability]
```

## Planned specs

| Order | Spec | Status |
|---|---|---|
| 1 | CC01 | planned |

Next: CC01
EOF
}

seed_rm_d() {
  cat > "$1/roadmaps/RM_D.md" <<'EOF'
---
modified_date: 2026-09-23
approaches: []
---

# Roadmap: Delta

## Long-term ambition

Deliver the delta capability set.

## Selected scenario

```mermaid
flowchart LR
    AA01[AA01 - foundation] --> BB01[BB01 - next capability]
```

## Planned specs

| Order | Spec | Status |
|---|---|---|
| 1 | AA01 | implemented 2026-09-23 |
| 2 | BB01 | planned |

Next: BB01

BB01 depends on AA01 (resolved 2026-09-23)
EOF
}

seed_plan() {
  cat > "$1/PROJECT_PLAN.md" <<'EOF'
---
modified_date: 2026-09-01
approaches: []
---

# Project Plan

## Objective hierarchy

Deliver the alpha and beta capability sets.

## Selected scenario

Scenario Alpha: the shortest credible path to the shared helper.

### Diagrams

```mermaid
gantt
    title Project Plan
    dateFormat YYYY-MM-DD
    section Alpha Roadmap
    AA01 foundation      :active, a1, 2026-09-01, 2026-09-23
    BB01 next capability :        b1, after a1, 10d
```

### Milestones

| Milestone | Spec | State |
|---|---|---|
| Shared helper landed | AA01 | planned |

## Narration

The project is building the shared helper.

## Sequencing

1. AA01 first.
2. BB01 after.

## Decision points

- Choose the helper location: open (resolved by AA01).
EOF
}

# The member discriminator: AA01 has a tracked place in the ordering structure
# (a planned table row), as opposed to prose that merely mentions it.
is_member() { grep -qE '^\| *[0-9]+ *\| *AA01 *\|' "$1"; }

refresh_member() {
  local f="$1" name="$2"
  if grep -qE '^\| *[0-9]+ *\| *AA01 *\| *implemented' "$f"; then
    # Already correct is a no-op, not skipped: verify the representation, then
    # record the verification.
    grep -q '^Next: BB01$' "$f" || fail "already-correct member lacks the advanced next pointer: $name"
    grep -q 'BB01 depends on AA01 (resolved' "$f" ||
      fail "already-correct member lacks the resolved dependency: $name"
    grep -q "implemented $LANDING_DATE" "$f" ||
      fail "already-correct member lacks the landing date: $name"
    echo "verified: $name already correct" >> "$REFRESH_LOG"
    return 0
  fi
  sed -i "s/^| 1 | AA01 | planned |$/| 1 | AA01 | implemented $LANDING_DATE |/" "$f"
  sed -i 's/^Next: AA01$/Next: BB01/' "$f"
  sed -i "s/^BB01 depends on AA01$/BB01 depends on AA01 (resolved $LANDING_DATE)/" "$f"
  sed -i 's/^When AA01 lands, BB01 reuses its shared helper\.$/AA01 landed, so BB01 reuses its shared helper./' "$f"
  sed -i "s/^modified_date: .*$/modified_date: $LANDING_DATE/" "$f"
  grep -q "implemented $LANDING_DATE" "$f" || fail "member row not updated: $name"
  echo "refreshed: $name (member)" >> "$REFRESH_LOG"
}

refresh_mention() {
  local f="$1" name="$2"
  sed -i 's/^AA01 will introduce the shared helper\.$/AA01 introduced the shared helper./' "$f"
  sed -i "s/^| DD01 | DD01 builds on AA01's helper once it lands\. |$/| DD01 | DD01 builds on AA01's helper, now landed. |/" "$f"
  sed -i "s/^modified_date: .*$/modified_date: $LANDING_DATE/" "$f"
  echo "refreshed: $name (mention)" >> "$REFRESH_LOG"
}

refresh_roadmap() {
  local f="$1" name
  name="roadmaps/$(basename "$f")"
  if is_member "$f"; then
    refresh_member "$f" "$name"
  elif grep -q 'AA01' "$f"; then
    refresh_mention "$f" "$name"
  else
    return 2
  fi
}

refresh_plan() {
  local f="$1"
  grep -q 'AA01' "$f" || return 2
  sed -i 's/^    AA01 foundation      :active, a1, 2026-09-01, 2026-09-23$/    AA01 foundation      :done, a1, 2026-09-01, 2026-09-23/' "$f"
  sed -i 's/^| Shared helper landed | AA01 | planned |$/| Shared helper landed | AA01 | reached |/' "$f"
  sed -i "s/^The project is building the shared helper\.$/AA01 landed on $LANDING_DATE; the shared helper is in place./" "$f"
  sed -i "s/^1\. AA01 first\.$/1. AA01 landed $LANDING_DATE./" "$f"
  sed -i 's/^2\. BB01 after\.$/2. BB01 next./' "$f"
  sed -i "s/^- Choose the helper location: open (resolved by AA01)\.$/- Choose the helper location: closed by AA01 ($LANDING_DATE)./" "$f"
  sed -i "s/^modified_date: .*$/modified_date: $LANDING_DATE/" "$f"
  echo "refreshed: PROJECT_PLAN.md (status plus sequencing)" >> "$REFRESH_LOG"
}

# The orchestrator's mandatory landing duty, modelled narrowly: each document
# that exists is refreshed independently; a document that references the spec
# nowhere gets no work.
refresh_project() {
  local proj="$1" f
  : > "$REFRESH_LOG"
  if [[ -d "$proj/roadmaps" ]]; then
    for f in "$proj"/roadmaps/*.md; do
      [[ -e "$f" ]] || continue
      refresh_roadmap "$f" || true
    done
  fi
  if [[ -f "$proj/PROJECT_PLAN.md" ]]; then
    refresh_plan "$proj/PROJECT_PLAN.md" || true
  fi
}

# Version-arithmetic model: apply the determined component to the version file.
bump() {
  local comp="$1" vf="$2" maj min pat
  maj="$(cut -d. -f1 "$vf")"
  min="$(cut -d. -f2 "$vf")"
  pat="$(cut -d. -f3 "$vf")"
  case "$comp" in
    minor) printf '%s.%s.0\n' "$maj" "$((min + 1))" > "$vf" ;;
    patch) printf '%s.%s.%s\n' "$maj" "$min" "$((pat + 1))" > "$vf" ;;
    *) fail "unknown bump component: $comp" ;;
  esac
}

# --- The main managed project: both documents, four roadmaps, flags. ---
PROJ="$WORK/proj"
seed_common "$PROJ"
mkdir -p "$PROJ/roadmaps"
seed_rm_a "$PROJ"
seed_rm_b "$PROJ"
seed_rm_c "$PROJ"
seed_rm_d "$PROJ"
seed_plan "$PROJ"
git -C "$PROJ" init -q
git -C "$PROJ" symbolic-ref HEAD refs/heads/main
git -C "$PROJ" config user.name "VS04 QA"
git -C "$PROJ" config user.email "vs04-qa@example.invalid"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(project): seed managed planning project"
MAIN0="$(git -C "$PROJ" rev-parse main)"
BASE_VER="$(cat "$PROJ/VERSION")"
FLAGS_HASH0="$(sha256sum "$PROJ/AGENTS.local.md")"

# Snapshot the two documents whose outcome is byte-identity or a bounded diff.
cp "$PROJ/roadmaps/RM_C.md" "$WORK/rm_c.before"
cp "$PROJ/roadmaps/RM_D.md" "$WORK/rm_d.before"
cp "$PROJ/roadmaps/RM_B.md" "$WORK/rm_b.before"
sed -n '/^## Selected scenario$/,/^### Diagrams$/p' "$PROJ/PROJECT_PLAN.md" > "$WORK/plan_scenario.before"

# --- Branch-commit routing: the refresh edits are branch commits. ---
git -C "$PROJ" checkout -q -b spec/AA01
cat > "$PROJ/lib.js" <<'EOF'
// shared helper
function helper() { return 1; }
module.exports = { helper };
EOF
git -C "$PROJ" add lib.js
git -C "$PROJ" commit -q -m "feat(aa01): add the shared helper"

refresh_project "$PROJ"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "docs(planning): refresh roadmaps and project plan for AA01" \
  -m "Branch commit in branch-commit mode: no version bump, no freeze, no implementation tag."
REFRESH_SHA="$(git -C "$PROJ" rev-parse HEAD)"

[[ "$(cat "$PROJ/VERSION")" == "$BASE_VER" ]] || fail "the refresh commit moved the version"
[[ -z "$(git -C "$PROJ" log main..spec/AA01 -- VERSION)" ]] || fail "a branch commit touched the version file"
grep -rq 'implemented_git_tag' "$PROJ/specs" && fail "the refresh commit froze a spec"
if git -C "$PROJ" tag --points-at "$REFRESH_SHA" | grep -q 'implemented'; then
  fail "the refresh commit carries an implementation tag"
fi
[[ "$(git -C "$PROJ" rev-parse main)" == "$MAIN0" ]] || fail "main moved during the branch refresh"

# Member roadmap: implemented + dated, out of the planned set, next pointer
# advanced, satisfied dependency resolved, mention kept true, date current.
grep -q "| 1 | AA01 | implemented $LANDING_DATE |" "$PROJ/roadmaps/RM_A.md" ||
  fail "member row not implemented with the landing date"
grep -q '^| 1 | AA01 | planned |$' "$PROJ/roadmaps/RM_A.md" && fail "AA01 still in the planned set"
grep -q '^Next: BB01$' "$PROJ/roadmaps/RM_A.md" || fail "next pointer not advanced"
grep -q "BB01 depends on AA01 (resolved $LANDING_DATE)" "$PROJ/roadmaps/RM_A.md" ||
  fail "satisfied dependency not resolved"
grep -q '^AA01 landed, so BB01 reuses its shared helper\.$' "$PROJ/roadmaps/RM_A.md" ||
  fail "member roadmap's mention line not kept true"
grep -qE '\b[0-9a-f]{7,40}\b' "$PROJ/roadmaps/RM_A.md" && fail "member roadmap cites a commit hash"
grep -q "^modified_date: $LANDING_DATE$" "$PROJ/roadmaps/RM_A.md" ||
  fail "member roadmap's modified_date not current"

# Already-correct member: verified with no edit (byte-identical, date included),
# and the run logs the verification instead of skipping it.
cmp -s "$WORK/rm_d.before" "$PROJ/roadmaps/RM_D.md" ||
  fail "already-correct member was edited"
grep -q 'verified: roadmaps/RM_D.md' "$REFRESH_LOG" ||
  fail "already-correct member was skipped, not verified"

# Mention-only roadmap: every stale statement minimally corrected, nothing
# restructured, no AA01 row created.
grep -q '^AA01 introduced the shared helper\.$' "$PROJ/roadmaps/RM_B.md" ||
  fail "standalone stale mention not corrected"
grep -q "DD01 builds on AA01's helper, now landed\." "$PROJ/roadmaps/RM_B.md" ||
  fail "rationale mention not corrected"
grep -q 'will introduce' "$PROJ/roadmaps/RM_B.md" && fail "stale mention left uncorrected"
grep -q 'once it lands' "$PROJ/roadmaps/RM_B.md" && fail "stale rationale left uncorrected"
[[ "$(grep -c '^|' "$WORK/rm_b.before")" -eq "$(grep -c '^|' "$PROJ/roadmaps/RM_B.md")" ]] ||
  fail "mention refresh changed the row count"
[[ "$(grep -c '^    [A-Z][A-Z0-9]*\[' "$WORK/rm_b.before")" -eq "$(grep -c '^    [A-Z][A-Z0-9]*\[' "$PROJ/roadmaps/RM_B.md")" ]] ||
  fail "mention refresh changed the mermaid node count"
[[ "$(sed -n '/^## Done$/,$p' "$WORK/rm_b.before" | grep -c '^- ')" -eq "$(sed -n '/^## Done$/,$p' "$PROJ/roadmaps/RM_B.md" | grep -c '^- ')" ]] ||
  fail "mention refresh changed the done-section entry count"
[[ "$(grep '^#' "$WORK/rm_b.before")" == "$(grep '^#' "$PROJ/roadmaps/RM_B.md")" ]] ||
  fail "mention refresh changed the heading set"
grep -qE '^\| *[0-9]+ *\| *AA01 *\|' "$PROJ/roadmaps/RM_B.md" && fail "mention refresh created an AA01 row"
while IFS= read -r dl; do
  case "$dl" in
    "< AA01 will introduce the shared helper." | \
    "> AA01 introduced the shared helper." | \
    "< | DD01 | DD01 builds on AA01's helper once it lands. |" | \
    "> | DD01 | DD01 builds on AA01's helper, now landed. |" | \
    "< modified_date: 2026-09-01" | \
    "> modified_date: $LANDING_DATE") ;;
    *) fail "mention refresh changed an unexpected line: $dl" ;;
  esac
done < <(diff "$WORK/rm_b.before" "$PROJ/roadmaps/RM_B.md" | grep -E '^[<>]')

# Unreferenced roadmap: no work at all.
cmp -s "$WORK/rm_c.before" "$PROJ/roadmaps/RM_C.md" || fail "unreferenced roadmap was edited"
grep -q '^modified_date: 2026-08-15$' "$PROJ/roadmaps/RM_C.md" ||
  fail "unreferenced roadmap's modified_date moved"
grep -q 'RM_C.md' "$REFRESH_LOG" && fail "unreferenced roadmap produced a log line"

# Project plan: bar done, milestone reached, narration current, sequencing and
# decision point updated; the scenario and its rationale untouched.
grep -q '^    AA01 foundation      :done,' "$PROJ/PROJECT_PLAN.md" || fail "gantt bar not done"
grep -q '^| Shared helper landed | AA01 | reached |$' "$PROJ/PROJECT_PLAN.md" ||
  fail "milestone not reached"
grep -q "^AA01 landed on $LANDING_DATE; the shared helper is in place\.$" "$PROJ/PROJECT_PLAN.md" ||
  fail "narration not current"
grep -q "^1\. AA01 landed $LANDING_DATE\.$" "$PROJ/PROJECT_PLAN.md" || fail "sequencing line not updated"
grep -q '^2\. BB01 next\.$' "$PROJ/PROJECT_PLAN.md" || fail "next sequencing line not updated"
grep -q "^- Choose the helper location: closed by AA01 ($LANDING_DATE)\.$" "$PROJ/PROJECT_PLAN.md" ||
  fail "resolved decision point not closed"
sed -n '/^## Selected scenario$/,/^### Diagrams$/p' "$PROJ/PROJECT_PLAN.md" > "$WORK/plan_scenario.after"
cmp -s "$WORK/plan_scenario.before" "$WORK/plan_scenario.after" ||
  fail "project-plan scenario or rationale was re-planned"
grep -qE '\b[0-9a-f]{7,40}\b' "$PROJ/PROJECT_PLAN.md" && fail "project plan cites a commit hash"
grep -q "^modified_date: $LANDING_DATE$" "$PROJ/PROJECT_PLAN.md" ||
  fail "project plan's modified_date not current"

# Flags: the refresh ran with all three never-ask flags present and wrote none.
[[ "$(sha256sum "$PROJ/AGENTS.local.md")" == "$FLAGS_HASH0" ]] ||
  fail "the refresh changed AGENTS.local.md"
for flag in never-ask-roadmaps never-ask-approaches never-ask-project-plan; do
  grep -qxF "$flag" "$PROJ/AGENTS.local.md" || fail "seed lost a never-ask flag: $flag"
done
grep -q 'refreshed: roadmaps/RM_A.md (member)' "$REFRESH_LOG" ||
  fail "the refresh did not run under the never-ask flags"

# Then the modelled squash: the marker plus one minor bump (the branch carries
# a feat) plus the tag, all on the squash commit, which carries the refresh.
git -C "$PROJ" checkout -q main
git -C "$PROJ" merge --squash spec/AA01 >/dev/null 2>&1 || fail "squash staging failed for spec/AA01"
sed -i 's|^approaches: \[\]$|approaches: []\nimplemented_git_tag: specs/aa01/implemented|' "$PROJ/specs/AA01_demo.md"
git -C "$PROJ" add specs/AA01_demo.md
bump minor "$PROJ/VERSION"
git -C "$PROJ" add VERSION
git -C "$PROJ" commit -q -m "feat(aa01): land the AA01 shared helper" -m "Landed from spec/AA01 by squash merge."
git -C "$PROJ" tag specs/aa01/implemented
SQ="$(git -C "$PROJ" rev-parse main)"
git -C "$PROJ" show --name-only --format= "$SQ" | grep -qx 'roadmaps/RM_A.md' ||
  fail "the landing commit does not carry the roadmap refresh"
git -C "$PROJ" show --name-only --format= "$SQ" | grep -qx 'PROJECT_PLAN.md' ||
  fail "the landing commit does not carry the plan refresh"
[[ "$(git -C "$PROJ" rev-list --count "$MAIN0..main")" -eq 1 ]] ||
  fail "main gained more than the one landing commit"
[[ "$(git -C "$PROJ" rev-list --count "$MAIN0..main" -- VERSION)" -eq 1 ]] ||
  fail "the version moved more than once"
[[ "$(cat "$PROJ/VERSION")" == "1.3.0" ]] || fail "minor bump wrong: $BASE_VER -> $(cat "$PROJ/VERSION")"
[[ "$(git -C "$PROJ" rev-parse specs/aa01/implemented)" == "$SQ" ]] ||
  fail "the freeze tag does not resolve to the squash commit"

# --- Independence: each document is refreshed only when it exists. ---
PROJ_RM="$WORK/proj_roadmaps_only"
seed_common "$PROJ_RM"
mkdir -p "$PROJ_RM/roadmaps"
seed_rm_a "$PROJ_RM"
refresh_project "$PROJ_RM"
[[ ! -e "$PROJ_RM/PROJECT_PLAN.md" ]] || fail "a project plan was created where none existed"
grep -q "implemented $LANDING_DATE" "$PROJ_RM/roadmaps/RM_A.md" ||
  fail "roadmaps-only refresh did not refresh the roadmap"

PROJ_PL="$WORK/proj_plan_only"
seed_common "$PROJ_PL"
seed_plan "$PROJ_PL"
refresh_project "$PROJ_PL"
[[ ! -e "$PROJ_PL/roadmaps" ]] || fail "a roadmaps directory was created where none existed"
grep -q '^    AA01 foundation      :done,' "$PROJ_PL/PROJECT_PLAN.md" ||
  fail "plan-only refresh did not refresh the plan"

PROJ_NONE="$WORK/proj_neither"
seed_common "$PROJ_NONE"
NONE_BEFORE="$(find "$PROJ_NONE" -type f | sort)"
refresh_project "$PROJ_NONE"
[[ "$(find "$PROJ_NONE" -type f | sort)" == "$NONE_BEFORE" ]] ||
  fail "the refresh created or changed a file where no planning document exists"
[[ ! -s "$REFRESH_LOG" ]] || fail "the refresh logged work where no planning document exists"

# ---------------------------------------------------------------------------
# 3. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "VS04 planning-document refresh at landing Mature-age exercise"
echo "orchestrators: refresh duty x2, ordered bump kind -> refresh -> version bump -> squash; discovery lines byte-stable"
echo "version-contract: refresh before the version-file authoring; exceptional direct commit carries it"
echo "skill-accept: refresh before the squash in the single shared skill; discard leaves planning untouched; --no-ff quote and ns/ markers intact"
echo "roadmap-role: bounded refresh x2 (member full, mention verify-and-correct, unreferenced no work, no restructuring, no planning numbers); blocks byte-identical"
echo "projectplanner-role: bounded refresh x2 (diagram status, milestones, narration, sequencing/decision points, no re-planning); blocks byte-identical"
echo "wording: positive rules present; design-time disambiguations absent from every added block"
echo "member: implemented + dated, out of the planned set, next pointer advanced, satisfied dependency resolved, no commit hash cited, modified_date current"
echo "member-already-correct: verified with no edit (not skipped)"
echo "mention: stale statement minimally corrected; rows, nodes, steps, done entries unchanged"
echo "unreferenced: no work; modified_date unchanged"
echo "project-plan: bar done, milestone reached, narration current, sequencing and decision point updated; scenario untouched, no commit hash cited"
echo "independence: roadmaps only -> plan untouched; plan only -> roadmaps untouched; neither -> no work"
echo "flags: refresh runs with never-ask flags present and writes none"
echo "branch-commit: refresh edits ride the squash; no bump, no marker, no tag on the branch commit"
exit 0
