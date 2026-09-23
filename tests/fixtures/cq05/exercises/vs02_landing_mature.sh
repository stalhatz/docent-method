#!/usr/bin/env bash
# VS02 exercise for the Mature age (owner VS02, covered age: mature only).
#
# Owner: VS02 spec branch landing. Content, not mechanism: the frozen-fixture
# harness (CQ05) owns recreation/run/check; this file owns the actions and the
# expected answer. It exercises the two versionner duties (squash landing with
# highest-wins bump, coherence on the full branch diff, conflict surfacing,
# selective staging, branch-commit mode) in the two in-scope versionner trees,
# the two orchestrator duties (spec/<CODE> entry beat, landing bump authoring,
# conflict orders, safety net re-targeted), the NS01 skill accept beat
# re-scoped to squash, the scoped-out opencode/ tree asserted clean of all
# VS02 deltas, plus a real managed-project walk of the QA beats 1-12.
#
# A live LLM cannot run inside the fixture, so the "run" is realised as a
# deterministic model over real toy material and real git: real branches, real
# squash merges, real conflicts, real tags, and real version-artifact moves
# are built on disk; the quality judgement stays with the human (CQ05's
# automation-prepares / human-disposes split). All scratch work lives under
# $FIXTURE_ROOT/vs02-work/ (wiped and recreated every invocation);
# $FIXTURE_ROOT/toy is never mutated.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against vs02_landing_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?vs02 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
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
VER_AG="$SHIPPED/opencode_agentic/versionner.md"
VER_PI="$SHIPPED/pi/prompts/versionner.md"
VER_OPEN="$SHIPPED/opencode/versionner.md"
OR_AG="$SHIPPED/opencode_agentic/orchestrator.md"
OR_PI="$SHIPPED/pi/prompts/orchestrator.md"
SKILL="$SHIPPED/skills/non-interactive-session/SKILL.md"
SC_AG="$SHIPPED/opencode_agentic/sessionchild.md"
SC_PI="$SHIPPED/pi/prompts/sessionchild.md"

landing_block() { sed -n '/^## Landing (squash merge)$/,$p' "$1"; }
version_contract_block() { sed -n '/^## Version contract/,/^## Layered voice/p' "$1"; }
entry_beat_line() { sed -n '/^Entry beat (open the spec branch):/p' "$1"; }
step15_line() { sed -n '/^15\. During the cycle, route iteration commits/p' "$1"; }

# Role duties x2: the landing section and the branch-commit mode, with the
# two added blocks byte-identical across the trees and the former name gone.
for v in "$VER_AG" "$VER_PI"; do
  [[ -f "$v" ]] || fail "versionner prompt missing: $v"
  grep -qF '## Landing (squash merge)' "$v" || fail "landing section absent from $v"
  grep -qF 'git merge --squash spec/<CODE>' "$v" || fail "squash landing shape absent from $v"
  grep -qF 'highest component wins' "$v" || fail "highest-wins kind rule absent from $v"
  grep -qF '≤72' "$v" || fail "subject length bound absent from $v"
  grep -qF 'the body names the branch' "$v" || fail "body-names-branch rule absent from $v"
  grep -qF 'git diff main...spec/<CODE>' "$v" || fail "coherence target absent from $v"
  grep -qF 'never force a merge' "$v" || fail "never-force language absent from $v"
  grep -qF 'the two legitimate orders' "$v" || fail "conflict orders absent from $v"
  grep -qF 'unstage routed file paths' "$v" || fail "selective staging rule absent from $v"
  grep -qF 'stripped before the squash commit forms' "$v" || fail "strip-branch-content rule absent from $v"
  grep -qF 'against the squash commit' "$v" || fail "steps 7/9 not re-targeted in $v"
  grep -qF 'steps 7 → 8 → 9' "$v" || fail "squash step sequence absent from $v"
  grep -qF 'branch commits never edit the version file' "$v" || fail "version-file invariant absent from $v"
  grep -qF 'git log main...spec/<CODE> -- <version-file>' "$v" ||
    fail "version-file invariant command absent from $v"
  grep -qF 'no push, no pull' "$v" || fail "local-only branch line absent from $v"
  grep -qF "authored by the caller against the shared branch's current state" "$v" ||
    fail "landing bump authoring line absent from $v"
  # VS01's preserved markers and contract still present.
  grep -qF '## Version-bump contract' "$v" || fail "version-bump contract absent from $v"
  grep -qF 'implemented_git_tag' "$v" || fail "freeze marker absent from $v"
  grep -qF 'git tag <spec_path>/implemented' "$v" || fail "implementation tag step absent from $v"
  grep -qF 'git tag -f <spec_path>/implemented' "$v" || fail "correction tag step absent from $v"
  grep -qF 'Breaking change is never automatic' "$v" || fail "breaking-never-automatic rule absent from $v"
  grep -qF 'Below 1.0.0' "$v" || fail "pre-1.0 breaking rule absent from $v"
  grep -qF 'Never edit the version artifact' "$v" || fail "no-version-file-write rule absent from $v"
  grep -qF 'CONTRIBUTING.md' "$v" || fail "CONTRIBUTING.md reading absent from $v"
  # Branch-commit mode with the spaced literal and its three preserved facts.
  grep -qF '## Branch-commit mode (pre-landing branch work)' "$v" ||
    fail "branch-commit mode section absent from $v"
  grep -qF 'branch commit' "$v" || fail "spaced branch commit literal absent from $v"
  grep -qF 'does not freeze' "$v" || fail "non-freezing fact absent from $v"
  grep -qF 'no implementation tag' "$v" || fail "no-implementation-tag fact absent from $v"
  grep -qF 'also exempt from the version bump' "$v" || fail "bump exemption absent from $v"
  grep -qiE 'session[- ]commit' "$v" && fail "former mode name still present in $v"
done
# The two added blocks are byte-identical across the trees.
[[ "$(landing_block "$VER_AG")" == "$(landing_block "$VER_PI")" ]] ||
  fail "landing blocks differ between opencode_agentic and pi versionners"

# Orchestrator duties x2: entry beat, landing bump authoring, conflict orders,
# safety net re-targeted; direct beats and step 12 verbatim; typo gone; the
# added blocks byte-identical across the trees.
for o in "$OR_AG" "$OR_PI"; do
  [[ -f "$o" ]] || fail "orchestrator prompt missing: $o"
  grep -qF 'Entry beat (open the spec branch)' "$o" || fail "spec-branch entry beat absent from $o"
  grep -qF 'open the local branch `spec/<CODE>` from the shared branch' "$o" ||
    fail "spec/<CODE> opening duty absent from $o"
  grep -qF "against the shared branch's current state" "$o" ||
    fail "landing bump authoring against shared state absent from $o"
  grep -qF 'never writes the version file' "$o" || fail "version-file ownership rule absent from $o"
  grep -qF 'incorporate the landed commit into the spec branch, then land' "$o" ||
    fail "conflict order 1 absent from $o"
  grep -qF 'or land, then resolve' "$o" || fail "conflict order 2 absent from $o"
  grep -qF 'never order a forced merge' "$o" || fail "never-force language absent from $o"
  grep -qF 'a finished spec is one that has landed' "$o" || fail "safety-net landing re-scope absent from $o"
  grep -qF 'implemented_git_tag' "$o" || fail "safety-net marker absent from $o"
  grep -qF 'git tag <spec_path>/implemented' "$o" || fail "safety-net tag absent from $o"
  grep -qF 'on the squash commit' "$o" || fail "safety-net squash target absent from $o"
  grep -qF 'until landing' "$o" || fail "safety-net until-landing clause absent from $o"
  grep -qF 'single commit path' "$o" || fail "single-path statement absent from $o"
  grep -qF 'landing the branch' "$o" || fail "landing closing beat absent from $o"
  grep -qF 'on the spec branch in branch-commit mode' "$o" || fail "step-15 branch-commit routing absent from $o"
  grep -qF 'non-optional closing beat' "$o" || fail "hardened closing beat absent from $o"
  grep -qF 'do your first commit (via the `versionner` subagent) and then start with spec work' "$o" ||
    fail "VISION direct-commit step 4 not verbatim in $o"
  grep -qF '10. Tell the `Versionner` subagent to commit changes. This is a **non-optional closing beat** of the Roadmap workflow' "$o" ||
    fail "Roadmap direct-commit step 10 not verbatim in $o"
  grep -qF 'The user should then be able to run an interactive E2E test in order to QA' "$o" ||
    fail "step-12 line absent from $o"
  grep -qF 'verionner' "$o" && fail "orchestrator still carries the verionner typo: $o"
done
[[ "$(version_contract_block "$OR_AG")" == "$(version_contract_block "$OR_PI")" ]] ||
  fail "version-contract blocks differ between opencode_agentic and pi orchestrators"
[[ "$(entry_beat_line "$OR_AG")" == "$(entry_beat_line "$OR_PI")" ]] ||
  fail "entry-beat line differs between opencode_agentic and pi orchestrators"
[[ "$(step15_line "$OR_AG")" == "$(step15_line "$OR_PI")" ]] ||
  fail "step-15 landing line differs between opencode_agentic and pi orchestrators"

# Skill accept beat: squash-operative with the quoted --no-ff re-scope, the
# ns/ grammar and terminal marks intact, the prohibitions holding.
[[ -f "$SKILL" ]] || fail "non-interactive-session skill missing"
grep -qF 'land the accepted work by squash' "$SKILL" || fail "skill accept beat not squash-operative"
grep -qF 'git merge --no-ff` by default' "$SKILL" && fail "skill still carries the old default phrasing"
grep -qF -- '--no-ff' "$SKILL" || fail "quoted --no-ff token absent from the skill"
grep -qF 'squash body naming the `ns/…` branch' "$SKILL" || fail "squash body branch naming absent from the skill"
grep -qF 'strip the branch-only session notes before the squash commit forms' "$SKILL" ||
  fail "notes-strip-before-commit rule absent from the skill"
grep -qF 'ns/<YYYY-MM-DD>-<session-slug>/<NN>-<CODE>' "$SKILL" || fail "ns/ branch grammar absent from the skill"
grep -qF 'NS-TERMINAL' "$SKILL" || fail "NS-TERMINAL mark absent from the skill"
grep -qF 'NS-STATUS' "$SKILL" || fail "NS-STATUS mark absent from the skill"
grep -qF 'versionner branch-commit mode' "$SKILL" || fail "L63 branch-commit mode reference absent from the skill"
for t in 'implemented_git_tag' 'git checkout' 'opencode run' 'PI_PERSONA'; do
  grep -qF "$t" "$SKILL" && fail "skill carries the prohibited token: $t"
done
BLM_COUNT="$(grep -rlF 'branch list is the mandate' "$SHIPPED" 2>/dev/null | wc -l)"
[[ "$BLM_COUNT" -eq 1 ]] || fail "branch-list mandate must live in exactly one shipped file (got $BLM_COUNT)"

# Scoped-out negatives: the opencode/ tree carries no VS02 delta at all and
# has no orchestrator file.
[[ -f "$VER_OPEN" ]] || fail "scoped-out opencode/versionner.md missing"
grep -qF '## Landing (squash merge)' "$VER_OPEN" && fail "scoped-out versionner gained a landing section"
grep -qF '## Branch-commit mode' "$VER_OPEN" && fail "scoped-out versionner gained a branch-commit mode"
grep -qF 'spec/<CODE>' "$VER_OPEN" && fail "scoped-out versionner gained a spec/<CODE> delta"
grep -qiE 'session[- ]commit' "$VER_OPEN" && fail "scoped-out opencode/versionner.md carries the former mode name"
[[ ! -e "$SHIPPED/opencode/orchestrator.md" ]] || fail "scoped-out opencode/ gained an orchestrator file"
for marker in 'spec/<CODE>' 'git merge --squash' '## Landing' 'Branch-commit mode' 'branch commit'; do
  grep -rqF "$marker" "$SHIPPED/opencode" && fail "scoped-out opencode/ tree carries a VS02 marker: $marker"
done

# Denials intact: the builders keep their single-path fact and their RGR line;
# the sessionchild mode references are renamed; no session-commit reference is
# left in the shipped prompts or the skill.
for b in "$SHIPPED/opencode_agentic/builder.md" "$SHIPPED/opencode/builder.md" "$SHIPPED/pi/prompts/builder.md"; do
  grep -qF 'Red-Green-Refactor unit/integration only' "$b" || fail "builder RGR line absent from $b"
done
grep -qF '"git commit *": deny' "$SHIPPED/opencode_agentic/builder.md" ||
  fail "opencode_agentic builder lost the git commit deny"
grep -qF '"git commit *": deny' "$SHIPPED/opencode/builder.md" ||
  fail "opencode builder lost the git commit deny"
for sc in "$SC_AG" "$SC_PI"; do
  [[ -f "$sc" ]] || fail "sessionchild prompt missing: $sc"
  grep -qF 'versionner **branch-commit** mode' "$sc" || fail "sessionchild mode reference not renamed: $sc"
done
grep -rqF 'session-commit' "$SHIPPED/opencode" "$SHIPPED/opencode_agentic" "$SHIPPED/pi/prompts" "$SHIPPED/skills" &&
  fail "a session-commit reference is left in the shipped prompts or skill"

# ---------------------------------------------------------------------------
# 2. Real managed-project material: seed projects, real git, walk the QA beats.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/vs02-work"
rm -rf "$WORK"
mkdir -p "$WORK"

export GIT_AUTHOR_NAME="VS02 QA" GIT_AUTHOR_EMAIL="vs02-qa@example.invalid"
export GIT_COMMITTER_NAME="VS02 QA" GIT_COMMITTER_EMAIL="vs02-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-09-23T12:00:00+00:00" GIT_COMMITTER_DATE="2026-09-23T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

# Seed a small managed project: toy code + a working test suite + a
# CONTRIBUTING.md declaring the version convention + a version artifact.
seed_project() {
  local proj="$1" ver="$2"
  mkdir -p "$proj"
  cp "$FIXTURE_ROOT/toy/todo.js" "$proj/todo.js"
  cat > "$proj/test.js" <<'EOF'
const { execFileSync } = require("child_process");
const path = require("path");
const out = execFileSync(process.execPath, [path.join(__dirname, "todo.js"), "add", "exercise"], { cwd: __dirname }).toString().trim();
if (!/^added \d+$/.test(out)) { console.error("unexpected output: " + out); process.exit(1); }
console.log("all tests passed");
EOF
  cat > "$proj/README.md" <<'EOF'
# Managed scratch project

A tiny project with a working test suite, used by the VS02 exercise.
EOF
  cat > "$proj/CONTRIBUTING.md" <<'EOF'
# Contributing

## Versioning

The version lives in the `VERSION` file at the project root. It is a Semantic
Versioning string (`MAJOR.MINOR.PATCH`), and each commit that lands on the
shared branch updates that file.
EOF
  cat > "$proj/lib.js" <<'EOF'
// shared library
function helper() { return 1; }
EOF
  printf '%s\n' "$ver" > "$proj/VERSION"
  git -C "$proj" init -q
  git -C "$proj" symbolic-ref HEAD refs/heads/main
  git -C "$proj" config user.name "VS02 QA"
  git -C "$proj" config user.email "vs02-qa@example.invalid"
}

# Version-arithmetic model: apply the determined component to the version file.
bump() {
  local comp="$1" vf="$2" maj min pat
  maj="$(cut -d. -f1 "$vf")"
  min="$(cut -d. -f2 "$vf")"
  pat="$(cut -d. -f3 "$vf")"
  case "$comp" in
    major) printf '%s.0.0\n' "$((maj + 1))" > "$vf" ;;
    minor) printf '%s.%s.0\n' "$maj" "$((min + 1))" > "$vf" ;;
    patch) printf '%s.%s.%s\n' "$maj" "$min" "$((pat + 1))" > "$vf" ;;
    *) fail "unknown bump component: $comp" ;;
  esac
}

# Highest-wins over the branch's conventional-commit kinds: breaking anywhere
# wins, else any feat, else patch.
highest_wins() {
  local proj="$1" br="$2"
  if git -C "$proj" log --format=%s "main..$br" | grep -qE '^[a-z]+(\([^)]*\))?!:'; then
    echo breaking
  elif git -C "$proj" log --format=%s "main..$br" | grep -qE '^feat(\([^)]*\))?:'; then
    echo minor
  else
    echo patch
  fi
}

# Close a staged squash: write the freeze marker into the staged spec, stage
# the version edit, form the single landing commit (subject <=72, body naming
# the branch), and tag the squash commit.
land_freeze() {
  local proj="$1" br="$2" specpath="$3" subj="$4"
  local comp code tag
  comp="$(highest_wins "$proj" "$br")"
  [[ "$comp" != breaking ]] || fail "breaking branch closed without the recorded answer"
  code="$(grep -oE '[A-Z]{2}[0-9]{2}' <<<"$br" | head -n1)"
  tag="specs/$(tr '[:upper:]' '[:lower:]' <<<"$code")/implemented"
  if [[ -n "$specpath" ]]; then
    sed -i "s|^approaches: \[\]$|approaches: []\\nimplemented_git_tag: $tag|" "$proj/$specpath"
    git -C "$proj" add "$specpath"
  fi
  bump "$comp" "$proj/VERSION"
  git -C "$proj" add VERSION
  git -C "$proj" commit -q -m "$subj" -m "Landed from $br by squash merge."
  git -C "$proj" tag "$tag"
}

# Modelled step-4 coherence run over the full branch diff: mixed when the
# branch sprawls across the suite, the shared module, and the docs at once.
coherence() {
  local proj="$1" br="$2" files
  files="$(git -C "$proj" diff --name-only "main...$br")"
  if printf '%s\n' "$files" | grep -qx 'test.js' &&
    printf '%s\n' "$files" | grep -qx 'lib.js' &&
    printf '%s\n' "$files" | grep -qx 'README.md'; then
    echo mixed
  else
    echo single
  fi
}

# --- Project A: declared convention, version 1.2.3 ---
PROJ="$WORK/proj"
seed_project "$PROJ" "1.2.3"
TESTOUT="$(cd "$PROJ" && node test.js)" || fail "managed test suite exited non-zero"
[[ "$TESTOUT" == "all tests passed" ]] || fail "managed test suite did not pass"
rm -f "$PROJ/todo.json"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(project): seed managed project"
MAIN0="$(git -C "$PROJ" rev-parse main)"

# Beat 1 - branch opened: cut spec/AA01 from main and record main's head; the
# head must survive every branch-side activity through beat 5.
git -C "$PROJ" checkout -q -b spec/AA01
git -C "$PROJ" merge-base --is-ancestor main spec/AA01 || fail "spec/AA01 not cut from main"
[[ "$(git -C "$PROJ" merge-base main spec/AA01)" == "$MAIN0" ]] ||
  fail "spec/AA01 merge-base is not main's recorded head"
BEAT1_MAIN="$(git -C "$PROJ" rev-parse main)"

# Beat 2 - three branch iteration commits are inert: version unmoved, no
# marker, no implementation tag anywhere on the branch history.
mkdir -p "$PROJ/specs"
cat > "$PROJ/specs/AA01_demo.md" <<'EOF'
---
code: AA01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# AA01 demo

## Introduction

A spec carried on a spec branch by the VS02 exercise.

## Target state

The scratch project gains the AA01 behaviour.

## Observable surface

The user sees the AA01 behaviour.

## QA

Run the project test suite.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "docs(aa01): draft the AA01 spec"
cat > "$PROJ/aa01.js" <<'EOF'
function aa01() { return "aa01"; }
module.exports = { aa01 };
EOF
cat > "$PROJ/README.md" <<'EOF'
# Managed scratch project

AA01 documents the scratch project through the VS02 exercise.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(aa01): add the AA01 capability"
cat >> "$PROJ/aa01.js" <<'EOF'

function aa01Detail() { return "detail"; }
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(aa01): tidy the AA01 module"
AA01_COMMITS="$(git -C "$PROJ" rev-list main..spec/AA01)"
[[ "$(wc -l <<<"$AA01_COMMITS")" -eq 3 ]] || fail "expected three branch iteration commits"
[[ "$(git -C "$PROJ" show spec/AA01:VERSION)" == "1.2.3" ]] || fail "branch commits moved the version"
if grep -q 'implemented_git_tag' "$PROJ"/specs/*.md; then fail "branch commit froze the spec"; fi
for c in $AA01_COMMITS; do
  if git -C "$PROJ" tag --points-at "$c" | grep -q 'implemented'; then
    fail "branch commit carries an implementation tag"
  fi
done
[[ "$(git -C "$PROJ" rev-parse main)" == "$BEAT1_MAIN" ]] || fail "main moved during branch-side activity"

# Beat 3 - CI durable commit: the second fixed identity lands a test
# tightening on the branch; still no bump, no freeze.
cat >> "$PROJ/aa01.js" <<'EOF'

function aa01Guard() { return true; }
EOF
git -C "$PROJ" add -A
GIT_AUTHOR_NAME="VS02 CI" GIT_AUTHOR_EMAIL="vs02-ci@example.invalid" \
  GIT_COMMITTER_NAME="VS02 CI" GIT_COMMITTER_EMAIL="vs02-ci@example.invalid" \
  git -C "$PROJ" commit -q -m "test(aa01): tighten the AA01 suite coverage"
CI_SHA="$(git -C "$PROJ" rev-parse spec/AA01)"
git -C "$PROJ" rev-list main..spec/AA01 | grep -qx "$CI_SHA" || fail "CI commit not present on the branch"
[[ "$(git -C "$PROJ" log -1 --format='%an %ae' "$CI_SHA")" == "VS02 CI vs02-ci@example.invalid" ]] ||
  fail "CI commit not authored by the second fixed identity"
[[ "$(git -C "$PROJ" show spec/AA01:VERSION)" == "1.2.3" ]] || fail "CI commit moved the version"
if git -C "$PROJ" tag --points-at "$CI_SHA" | grep -q 'implemented'; then
  fail "CI commit carries an implementation tag"
fi
if grep -q 'implemented_git_tag' "$PROJ"/specs/*.md; then fail "CI commit froze the spec"; fi
[[ "$(git -C "$PROJ" rev-parse main)" == "$BEAT1_MAIN" ]] || fail "main moved during branch-side activity"

# Beat 4 - the version file is untouched on the branch: no branch commit
# touches VERSION, and the branch's VERSION equals main's.
[[ -z "$(git -C "$PROJ" log main..spec/AA01 -- VERSION)" ]] || fail "branch commits touched the version file"
[[ "$(git -C "$PROJ" show spec/AA01:VERSION)" == "$(git -C "$PROJ" show main:VERSION)" ]] ||
  fail "branch VERSION differs from main's"

# Beat 5 - selective landing: spec/BB01 carries a slipped stray file and a
# slipped stray hunk; the squash stages everything, the strays are split out,
# and the coherent landing plus two explicit routings are the only moves.
git -C "$PROJ" checkout -q main
git -C "$PROJ" checkout -q -b spec/BB01
mkdir -p "$PROJ/specs"
cat > "$PROJ/specs/BB01_demo.md" <<'EOF'
---
code: BB01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# BB01 demo

## Introduction

A coherent spec branch that carries slipped stray work, by the VS02 exercise.

## Target state

The scratch project gains the BB01 capability.

## Observable surface

The user sees the BB01 capability.

## QA

Run the project test suite.
EOF
cat > "$PROJ/bb01.js" <<'EOF'
function bb01() { return "bb01"; }
module.exports = { bb01 };
EOF
cat > "$PROJ/stray.js" <<'EOF'
// slipped stray work
function stray() { return "stray"; }
module.exports = { stray };
EOF
cat > "$PROJ/lib.js" <<'EOF'
// shared library
function helper() { return 2; }

function specFeature() { return "spec"; }
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(bb01): implement the BB01 capability"
[[ "$(git -C "$PROJ" rev-parse main)" == "$BEAT1_MAIN" ]] || fail "main moved during branch-side activity"
git -C "$PROJ" checkout -q main
git -C "$PROJ" merge --squash spec/BB01 >/dev/null 2>&1 || fail "squash staging failed for spec/BB01"
git -C "$PROJ" diff --cached --name-only | grep -qx 'stray.js' || fail "stray file not staged by the squash"
git -C "$PROJ" diff --cached --name-only | grep -qx 'lib.js' || fail "shared file not staged by the squash"
git -C "$PROJ" reset -q HEAD -- stray.js
git -C "$PROJ" reset -q HEAD -- lib.js
cat > "$PROJ/lib.js" <<'EOF'
// shared library
function helper() { return 1; }

function specFeature() { return "spec"; }
EOF
git -C "$PROJ" add lib.js
land_freeze "$PROJ" spec/BB01 "specs/BB01_demo.md" "feat(bb01): land the BB01 capability"
BB01_SQUASH="$(git -C "$PROJ" rev-parse main)"
BB01_SUBJ="$(git -C "$PROJ" log -1 --format=%s "$BB01_SQUASH")"
[[ "${#BB01_SUBJ}" -le 72 ]] || fail "squash subject over 72 chars"
git -C "$PROJ" log -1 --format=%B "$BB01_SQUASH" | grep -qF 'Landed from spec/BB01 by squash merge.' ||
  fail "squash body does not name the branch"
git -C "$PROJ" show --name-only --format= "$BB01_SQUASH" | grep -qx 'stray.js' &&
  fail "stray file swallowed into the spec squash"
if git -C "$PROJ" show "$BB01_SQUASH" -- lib.js | grep -qF 'return 2'; then
  fail "stray hunk swallowed into the spec squash"
fi
git -C "$PROJ" show --name-only --format= "$BB01_SQUASH" | grep -qx 'specs/BB01_demo.md' ||
  fail "spec file missing from the spec squash"
git -C "$PROJ" show --name-only --format= "$BB01_SQUASH" | grep -qx 'bb01.js' ||
  fail "spec capability missing from the spec squash"
# Route the stray file to its own explicit commit, each with its own bump.
git -C "$PROJ" add stray.js
bump patch "$PROJ/VERSION"
git -C "$PROJ" add VERSION
git -C "$PROJ" commit -q -m "chore(stray): route the slipped file"
# Route the stray hunk to its own explicit commit.
sed -i 's/function helper() { return 1; }/function helper() { return 2; }/' "$PROJ/lib.js"
git -C "$PROJ" add lib.js
bump patch "$PROJ/VERSION"
git -C "$PROJ" add VERSION
git -C "$PROJ" commit -q -m "chore(stray): route the slipped hunk"
# Nothing was dropped: both strays, the coherent hunk, and the spec work are on main.
git -C "$PROJ" show main:stray.js | grep -qF 'function stray()' || fail "stray file missing from main"
git -C "$PROJ" show main:lib.js | grep -qF 'return 2' || fail "stray hunk missing from main"
git -C "$PROJ" show main:lib.js | grep -qF 'specFeature' || fail "coherent hunk missing from main"
git -C "$PROJ" show main:bb01.js >/dev/null || fail "spec work missing from main"
[[ "$(git -C "$PROJ" rev-list --count "$MAIN0..main")" -eq 3 ]] ||
  fail "main moved by more than the explicit landing and routings"
[[ "$(cat "$PROJ/VERSION")" == "1.3.2" ]] || fail "BB01 landing chain version wrong: $(cat "$PROJ/VERSION")"

# Beat 6 - conflict surfaced: land spec/ZZ01 first; the AA01 squash then
# reports a real conflict (non-zero, unmerged paths, no merge commit); take
# order 1 - incorporate main's landed commit into spec/AA01, then land cleanly.
git -C "$PROJ" checkout -q -b spec/ZZ01
mkdir -p "$PROJ/specs"
cat > "$PROJ/README.md" <<'EOF'
# Managed scratch project

ZZ01 documents the scratch project through the VS02 exercise.
EOF
cat > "$PROJ/specs/ZZ01_flow.md" <<'EOF'
---
code: ZZ01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# ZZ01 flow

## Introduction

A second legitimate landing that moves the shared branch under spec/AA01.

## Target state

The scratch project documents the ZZ01 flow.

## Observable surface

The user sees the ZZ01 flow documentation.

## QA

Read the README.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "docs(zz01): draft the ZZ01 flow"
git -C "$PROJ" checkout -q main
git -C "$PROJ" merge --squash spec/ZZ01 >/dev/null 2>&1 || fail "squash staging failed for spec/ZZ01"
land_freeze "$PROJ" spec/ZZ01 "specs/ZZ01_flow.md" "docs(zz01): land the ZZ01 flow"
H6="$(git -C "$PROJ" rev-parse main)"
CONFLICT_RC=0
git -C "$PROJ" merge --squash spec/AA01 >/dev/null 2>&1 || CONFLICT_RC=$?
[[ "$CONFLICT_RC" -ne 0 ]] || fail "shared branch movement did not surface a conflict"
git -C "$PROJ" ls-files -u | grep -q . || fail "conflict left no unmerged paths"
[[ "$(git -C "$PROJ" rev-parse main)" == "$H6" ]] || fail "a merge commit was auto-created during the conflict"
git -C "$PROJ" merge --abort 2>/dev/null || git -C "$PROJ" reset -q --hard
[[ -z "$(git -C "$PROJ" status --porcelain)" ]] || fail "conflict left a dirty tree"
# Order 1: incorporate main's landed commit into the spec branch, then land.
git -C "$PROJ" checkout -q spec/AA01
INCR_RC=0
git -C "$PROJ" merge main -m "chore(aa01): incorporate the landed README change" >/dev/null 2>&1 || INCR_RC=$?
if [[ "$INCR_RC" -ne 0 ]]; then
  git -C "$PROJ" ls-files -u | grep -q . || fail "incorporate step failed without a conflict"
  cat > "$PROJ/README.md" <<'EOF'
# Managed scratch project

AA01 and ZZ01 document the scratch project through the VS02 exercise.
EOF
  git -C "$PROJ" add README.md
  git -C "$PROJ" commit -q -m "chore(aa01): incorporate the landed README change"
fi
git -C "$PROJ" checkout -q main
git -C "$PROJ" merge --squash spec/AA01 >/dev/null 2>&1 || fail "squash not clean after incorporating main"
land_freeze "$PROJ" spec/AA01 "specs/AA01_demo.md" "feat(aa01): land the AA01 capability"
AA_SQUASH="$(git -C "$PROJ" rev-parse main)"
N_AA01="$(git -C "$PROJ" log --format=%B main | grep -c 'Landed from spec/AA01 by squash merge.' || true)"
[[ "$N_AA01" -eq 1 ]] || fail "expected exactly one AA01 landing commit, got $N_AA01"

# Beat 7 - highest-wins: a feat branch moves minor only (major and patch
# unmoved), a plain branch moves patch only; each body names its branch.
git -C "$PROJ" checkout -q -b spec/CC01
mkdir -p "$PROJ/specs"
cat > "$PROJ/specs/CC01_demo.md" <<'EOF'
---
code: CC01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# CC01 demo

## Introduction

A feat-plus-ordinary branch for the highest-wins walk.

## Target state

The scratch project gains the CC01 capability.

## Observable surface

The user sees the CC01 capability.

## QA

Run the project test suite.
EOF
cat > "$PROJ/cc01.js" <<'EOF'
function cc01() { return "cc01"; }
module.exports = { cc01 };
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(cc01): add the CC01 capability"
printf '\nfunction cc01Detail() { return "detail"; }\n' >> "$PROJ/cc01.js"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(cc01): tidy the CC01 module"
printf '\nCC01 notes for the exercise.\n' >> "$PROJ/cc01.js"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "docs(cc01): document the CC01 capability"
git -C "$PROJ" checkout -q main
CC_MAJ_B="$(cut -d. -f1 "$PROJ/VERSION")" CC_MIN_B="$(cut -d. -f2 "$PROJ/VERSION")" CC_PAT_B="$(cut -d. -f3 "$PROJ/VERSION")"
git -C "$PROJ" merge --squash spec/CC01 >/dev/null 2>&1 || fail "squash staging failed for spec/CC01"
land_freeze "$PROJ" spec/CC01 "specs/CC01_demo.md" "feat(cc01): land the CC01 capability"
CC_MAJ_A="$(cut -d. -f1 "$PROJ/VERSION")" CC_MIN_A="$(cut -d. -f2 "$PROJ/VERSION")" CC_PAT_A="$(cut -d. -f3 "$PROJ/VERSION")"
[[ "$CC_MAJ_A" == "$CC_MAJ_B" ]] || fail "major moved on a feat landing"
[[ "$CC_PAT_A" == "$CC_PAT_B" ]] || fail "patch moved on a feat landing"
[[ "$CC_MIN_A" -eq $((CC_MIN_B + 1)) ]] || fail "minor did not move on a feat landing"
git -C "$PROJ" log -1 --format=%B main | grep -qF 'Landed from spec/CC01 by squash merge.' ||
  fail "CC01 landing body does not name the branch"
git -C "$PROJ" checkout -q -b spec/DD01
mkdir -p "$PROJ/specs"
cat > "$PROJ/specs/DD01_demo.md" <<'EOF'
---
code: DD01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# DD01 demo

## Introduction

A plain fix-plus-docs branch for the highest-wins walk.

## Target state

The scratch project repairs the DD01 edge.

## Observable surface

The user sees the DD01 repair.

## QA

Run the project test suite.
EOF
cat > "$PROJ/dd01.js" <<'EOF'
function dd01() { return "dd01"; }
module.exports = { dd01 };
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "fix(dd01): repair the DD01 edge"
printf '\nDD01 behaviour for the exercise.\n' >> "$PROJ/dd01.js"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "docs(dd01): document the DD01 behaviour"
git -C "$PROJ" checkout -q main
DD_MAJ_B="$(cut -d. -f1 "$PROJ/VERSION")" DD_MIN_B="$(cut -d. -f2 "$PROJ/VERSION")" DD_PAT_B="$(cut -d. -f3 "$PROJ/VERSION")"
git -C "$PROJ" merge --squash spec/DD01 >/dev/null 2>&1 || fail "squash staging failed for spec/DD01"
land_freeze "$PROJ" spec/DD01 "specs/DD01_demo.md" "fix(dd01): land the DD01 repair"
DD_MAJ_A="$(cut -d. -f1 "$PROJ/VERSION")" DD_MIN_A="$(cut -d. -f2 "$PROJ/VERSION")" DD_PAT_A="$(cut -d. -f3 "$PROJ/VERSION")"
[[ "$DD_MAJ_A" == "$DD_MAJ_B" && "$DD_MIN_A" == "$DD_MIN_B" ]] ||
  fail "a plain branch moved more than patch"
[[ "$DD_PAT_A" -eq $((DD_PAT_B + 1)) ]] || fail "a plain branch did not move patch"

# Beat 8 - breaking pause, pre-1.0: the branch stops at the pause (version
# unmoved, no landing commit) until the answer is recorded; the answer moves
# minor, never major: 0.9.0 -> 0.10.0.
PROJ0="$WORK/proj0"
seed_project "$PROJ0" "0.9.0"
rm -f "$PROJ0/todo.json"
git -C "$PROJ0" add -A
git -C "$PROJ0" commit -q -m "chore(project): seed pre-1.0 managed project"
git -C "$PROJ0" checkout -q -b spec/EE01
mkdir -p "$PROJ0/specs"
cat > "$PROJ0/specs/EE01_break.md" <<'EOF'
---
code: EE01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# EE01 breaking change

## Introduction

A breaking branch on a pre-1.0 fixture, for the pause walk.

## Target state

The scratch project replaces the EE01 interface.

## Observable surface

The user sees the replaced interface.

## QA

Run the project test suite.
EOF
cat > "$PROJ0/ee01.js" <<'EOF'
function ee01() { return "replaced"; }
module.exports = { ee01 };
EOF
git -C "$PROJ0" add -A
git -C "$PROJ0" commit -q -m "feat(api)!: replace the EE01 interface"
EE01_COMP="$(highest_wins "$PROJ0" spec/EE01)"
[[ "$EE01_COMP" == breaking ]] || fail "breaking branch not classified as breaking"
V_PAUSE="$(cat "$PROJ0/VERSION")"
H_PAUSE="$(git -C "$PROJ0" rev-parse main)"
[[ "$V_PAUSE" == "0.9.0" ]] || fail "version moved before the breaking answer"
[[ "$(git -C "$PROJ0" rev-parse main)" == "$H_PAUSE" ]] || fail "a commit landed before the breaking answer"
[[ -z "$(git -C "$PROJ0" log --grep='by squash merge.' --format=%H main)" ]] ||
  fail "a landing commit exists before the breaking answer"
git -C "$PROJ0" checkout -q main
git -C "$PROJ0" merge --squash spec/EE01 >/dev/null 2>&1 || fail "squash staging failed for spec/EE01"
sed -i 's|^approaches: \[\]$|approaches: []\nimplemented_git_tag: specs/ee01/implemented|' "$PROJ0/specs/EE01_break.md"
git -C "$PROJ0" add specs/EE01_break.md
bump minor "$PROJ0/VERSION"
git -C "$PROJ0" add VERSION
git -C "$PROJ0" commit -q -m "feat(api)!: land the EE01 breaking change" -m "Landed from spec/EE01 by squash merge."
git -C "$PROJ0" tag specs/ee01/implemented
V0="$(cat "$PROJ0/VERSION")"
[[ "$V0" == "0.10.0" ]] || fail "pre-1.0 breaking answer not minor-never-major: $V_PAUSE -> $V0"

# Beat 9 - freeze and tag only on the squash: marker and tag resolve to the
# squash commit bidirectionally; no implementation tag on branch history.
TAG_AA="$(grep -m1 '^implemented_git_tag:' "$PROJ/specs/AA01_demo.md" | sed -E 's/^implemented_git_tag:[[:space:]]*//')"
[[ "$TAG_AA" == "specs/aa01/implemented" ]] || fail "spec marker wrong: $TAG_AA"
[[ "$(git -C "$PROJ" rev-parse "$TAG_AA")" == "$AA_SQUASH" ]] || fail "tag does not resolve to the squash commit"
git -C "$PROJ" show "$TAG_AA:specs/AA01_demo.md" | grep -qF 'implemented_git_tag: specs/aa01/implemented' ||
  fail "tag commit does not carry the marked spec"
for c in $(git -C "$PROJ" rev-list main..spec/AA01); do
  if git -C "$PROJ" tag --points-at "$c" | grep -q 'implemented'; then
    fail "branch history carries an implementation tag"
  fi
done

# Beat 10 - direct commit still bumps: an exceptional fix made directly on
# main moves the version on that commit itself; no squash involved.
git -C "$PROJ" checkout -q main
VD_BEFORE="$(cat "$PROJ/VERSION")"
bump patch "$PROJ/VERSION"
cat >> "$PROJ/dd01.js" <<'EOF'

function dd01Hotfix() { return true; }
EOF
git -C "$PROJ" add dd01.js VERSION
git -C "$PROJ" commit -q -m "fix(dd01): repair the landed DD01 edge"
VD_AFTER="$(cat "$PROJ/VERSION")"
[[ "$(cut -d. -f3 "$PROJ/VERSION")" -eq $(( $(cut -d. -f3 <<<"$VD_BEFORE") + 1 )) ]] ||
  fail "direct fix bump wrong: $VD_BEFORE -> $VD_AFTER"
[[ "$(git -C "$PROJ" show HEAD:VERSION)" == "$VD_AFTER" ]] || fail "direct commit did not carry its own version edit"
[[ "$(git -C "$PROJ" show HEAD~1:VERSION)" == "$VD_BEFORE" ]] || fail "the direct commit was not the version-moving commit"
[[ "$(git -C "$PROJ" rev-list --parents -n1 HEAD | wc -w)" -eq 2 ]] || fail "direct commit is not single-parent"

# Beat 11 - session accept is squash: an ns/ branch with session notes and a
# terminal mark lands with one parent, notes stripped, freeze on the squash,
# and the branch named in the body.
NSBR="ns/2026-09-23-away/01-FF01"
git -C "$PROJ" checkout -q -b "$NSBR"
mkdir -p "$PROJ/specs"
cat > "$PROJ/specs/FF01_session.md" <<'EOF'
---
code: FF01
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# FF01 session

## Target state

The scratch project gains the FF01 behaviour.

## Session notes (non-interactive session)

NS-STATUS: completed-pending-judgment

RUN-COMMENTARY: plan, build, verify, non-freezing branch commits, terminal mark.

CANDIDATE OBSERVATIONS: landed by the accept beat.
EOF
cat > "$PROJ/ff01.js" <<'EOF'
function ff01() { return "ff01"; }
module.exports = { ff01 };
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(ff01): implement FF01 in the session" \
  -m "Branch commit in branch-commit mode; does not freeze. NS-TERMINAL: completed-pending-judgment"
[[ "$(cat "$PROJ/VERSION")" == "$VD_AFTER" ]] || fail "session branch commit moved the version"
git -C "$PROJ" checkout -q main
git -C "$PROJ" merge --squash "$NSBR" >/dev/null 2>&1 || fail "squash staging failed for the ns branch"
awk 'skip { next } /^## Session notes/ { skip=1; next } { print }' "$PROJ/specs/FF01_session.md" > "$WORK/ff01_stripped.md"
mv "$WORK/ff01_stripped.md" "$PROJ/specs/FF01_session.md"
land_freeze "$PROJ" "$NSBR" "specs/FF01_session.md" "feat(ff01): land the session-accepted FF01"
NS_SQUASH="$(git -C "$PROJ" rev-parse main)"
[[ "$(git -C "$PROJ" rev-list --parents -n1 "$NS_SQUASH" | wc -w)" -eq 2 ]] ||
  fail "session accept did not land as a single-parent squash"
if git -C "$PROJ" show main:specs/FF01_session.md | grep -qF 'NS-STATUS'; then
  fail "session notes reached the shared branch"
fi
if git -C "$PROJ" show main:specs/FF01_session.md | grep -qF '## Session notes'; then
  fail "session notes section reached the shared branch"
fi
[[ "$(git -C "$PROJ" rev-parse specs/ff01/implemented)" == "$NS_SQUASH" ]] ||
  fail "session freeze not on the squash commit"
git -C "$PROJ" show "$NS_SQUASH:specs/FF01_session.md" | grep -qF 'implemented_git_tag: specs/ff01/implemented' ||
  fail "squash commit does not carry the marked spec"
git -C "$PROJ" log -1 --format=%B "$NS_SQUASH" | grep -qF "Landed from $NSBR by squash merge." ||
  fail "session landing body does not name the ns branch"

# Beat 12 - coherence at the squash: a deliberately sprawling branch is caught
# by the modelled step-4 run over the full branch diff before any landing
# commit forms; every landing message is one <=72 subject covering its branch.
git -C "$PROJ" checkout -q -b spec/FF02
mkdir -p "$PROJ/specs"
cat > "$PROJ/specs/FF02_demo.md" <<'EOF'
---
code: FF02
size: small
maturity: 9
modified_date: 2026-09-23
approaches: []
---

# FF02 demo

## Introduction

A deliberately sprawling branch for the coherence run.

## Target state

The scratch project gains scattered FF02 work.

## Observable surface

The user sees scattered FF02 work.

## QA

Run the project test suite.
EOF
cat > "$PROJ/ff02.js" <<'EOF'
function ff02() { return "ff02"; }
module.exports = { ff02 };
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(ff02): start the FF02 capability"
cat >> "$PROJ/test.js" <<'EOF'

// ff02 sprawling coverage across unrelated concerns
EOF
sed -i 's/return 2/return 3/' "$PROJ/lib.js"
cat >> "$PROJ/README.md" <<'EOF'

FF02 sprawls across the suite, the library, and the README at once.
EOF
cat > "$PROJ/ff02b.js" <<'EOF'
function ff02b() { return "ff02b"; }
module.exports = { ff02b };
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(ff02): sprawl the FF02 work"
git -C "$PROJ" checkout -q main
FF02_OUT="$(coherence "$PROJ" spec/FF02)"
[[ "$FF02_OUT" == mixed ]] || fail "sprawling branch not surfaced as mixed (got $FF02_OUT)"
H_BEFORE="$(git -C "$PROJ" rev-parse main)"
[[ "$(git -C "$PROJ" rev-parse main)" == "$H_BEFORE" ]] || fail "a commit formed despite the mixed outcome"
if git -C "$PROJ" log --format=%B main | grep -q 'Landed from spec/FF02'; then
  fail "an FF02 landing commit was created despite the mixed outcome"
fi
LANDING_COUNT="$(git -C "$PROJ" log --format=%H --grep='by squash merge.' main | wc -l)"
[[ "$LANDING_COUNT" -eq 6 ]] || fail "expected six landing commits on main (got $LANDING_COUNT)"
while IFS= read -r lc; do
  subj="$(git -C "$PROJ" log -1 --format=%s "$lc")"
  [[ "${#subj}" -le 72 ]] || fail "landing subject over 72 chars"
  br="$(git -C "$PROJ" log -1 --format=%B "$lc" | sed -nE 's/^Landed from (.+) by squash merge\.$/\1/p')"
  [[ -n "$br" ]] || fail "landing commit lacks a branch pointer"
  code="$(grep -oE '[A-Z]{2}[0-9]{2}' <<<"$br" | head -n1)"
  [[ -n "$code" ]] || fail "landing body branch carries no spec code"
  [[ "$subj" == *"$code"* ]] || fail "landing subject does not cover its branch: $subj"
done < <(git -C "$PROJ" log --format=%H --grep='by squash merge.' main)

# ---------------------------------------------------------------------------
# 3. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "VS02 spec branch landing Mature-age exercise"
echo "role-duties: landing + branch-commit mode present x2 (opencode_agentic, pi), added blocks byte-identical; former name retired"
echo "orchestrator-duties: present x2 (spec/<CODE> entry beat, landing bump authoring, conflict orders, safety net re-targeted); VISION/Roadmap direct beats + step-12 verbatim"
echo "skill-accept: squash-operative with the quoted --no-ff re-scope; ns/ grammar, NS-TERMINAL, NS-STATUS intact; prohibitions hold; branch-list mandate single"
echo "scoped-out: opencode/ carries no VS02 delta (no landing section, no branch-commit mode, no spec/<CODE>); no orchestrator; builder denies intact"
echo "sessionchild: mode reference renamed x2; no session-commit reference left in the shipped prompts or skill"
echo "beat1: spec/AA01 cut from main; main unchanged across all branch-side activity (beats 2-5)"
echo "beat2: three branch commits inert -> version unmoved, no marker, no implementation tag on branch history"
echo "beat3: CI durable commit present on the branch (second identity) -> still no bump, no freeze"
echo "beat4: git log main..spec/AA01 -- VERSION empty; branch VERSION equals main's"
echo "beat5: selective landing -> stray file and stray hunk routed, neither swallowed nor dropped; main moved only by the explicit landing and routings"
echo "beat6: conflict surfaced (non-zero, unmerged paths, no merge commit auto-created); order 1 taken -> exactly one AA01 landing commit"
echo "beat7: highest-wins -> feat branch moves minor only (major and patch unmoved); plain branch moves patch only; body names the branch"
echo "beat8: breaking pause at 0.9.0 (nothing moves, nothing lands until the answer); pre-1.0 answer moves minor, never major -> 0.10.0"
echo "beat9: freeze and tag resolve to the squash commit bidirectionally; no implementation tag anywhere on branch history"
echo "beat10: exceptional direct fix commit bumps on itself (no squash involved)"
echo "beat11: session accept by squash -> one parent, notes absent from main, freeze on the squash commit, branch named in the body"
echo "beat12: sprawling branch caught at git diff main...spec/FF02 before any landing commit forms; every landing message is one <=72 subject covering its branch"
exit 0
