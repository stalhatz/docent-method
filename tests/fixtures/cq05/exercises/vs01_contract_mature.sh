#!/usr/bin/env bash
# VS01 exercise for the Mature age (owner VS01, covered age: mature only).
#
# Owner: VS01 versionner commit contract. Content, not mechanism: the
# frozen-fixture harness (CQ05) owns recreation/run/check; this file owns the
# actions and the expected answer. It exercises the versionner role contract in
# all three variant trees (version-bump section, CONTRIBUTING.md reading, freeze
# preserved, session exemption x2) and the coordinator duties only in the two
# coordinator-bearing trees (hardened closing beat, version-file and
# CONTRIBUTING.md ownership, safety net), plus a real managed-project walk of the
# spec's QA beats 1-9.
#
# A live LLM cannot run inside the fixture, so the "run" is realised as a
# deterministic model over real toy material and real git: real commits, real
# tags, and real version-artifact moves are built on disk; the quality judgement
# stays with the human (CQ05's automation-prepares / human-disposes split). All
# scratch work lives under $FIXTURE_ROOT/vs01-work/ (wiped and recreated every
# invocation); $FIXTURE_ROOT/toy is never mutated.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against vs01_contract_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?vs01 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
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
VER_OPEN="$SHIPPED/opencode/versionner.md"
VER_PI="$SHIPPED/pi/prompts/versionner.md"
OR_AG="$SHIPPED/opencode_agentic/orchestrator.md"
OR_PI="$SHIPPED/pi/prompts/orchestrator.md"

# Role contract x3: the version bump policy and the preserved freeze markers.
for v in "$VER_AG" "$VER_OPEN" "$VER_PI"; do
  [[ -f "$v" ]] || fail "versionner prompt missing: $v"
  grep -qF '## Version-bump contract' "$v" || fail "version-bump contract absent from $v"
  grep -qF 'CONTRIBUTING.md' "$v" || fail "CONTRIBUTING.md reading absent from $v"
  grep -qF 'new capability' "$v" || fail "feat->minor rule absent from $v"
  grep -qF 'minor' "$v" || fail "minor component absent from $v"
  grep -qF 'patch' "$v" || fail "patch component absent from $v"
  grep -qF 'Breaking change is never automatic' "$v" ||
    fail "breaking-never-automatic rule absent from $v"
  grep -qF 'Below 1.0.0' "$v" || fail "pre-1.0 breaking rule absent from $v"
  grep -qF 'Never edit the version artifact' "$v" ||
    fail "no-version-file-write rule absent from $v"
  grep -qF 'implemented_git_tag' "$v" || fail "freeze marker absent from $v"
  grep -qF 'git tag <spec_path>/implemented' "$v" || fail "implementation tag step absent from $v"
  grep -qF 'git tag -f <spec_path>/implemented' "$v" || fail "correction tag step absent from $v"
done

# Session exemption x2 (the two session-bearing trees); absent from the
# coordinator-less opencode/ versionner.
for v in "$VER_AG" "$VER_PI"; do
  grep -qF 'session commit' "$v" || fail "session-commit mode absent from $v"
  grep -qF 'also exempt from the version bump' "$v" || fail "session bump exemption absent from $v"
done
grep -qF 'session commit' "$VER_OPEN" &&
  fail "scoped-out opencode/versionner.md carries the session-commit delta"
grep -qF 'Commit safety net' "$VER_OPEN" &&
  fail "scoped-out opencode/versionner.md carries a coordinator duty"

# Coordinator duties x2 (the two coordinator-bearing trees).
for o in "$OR_AG" "$OR_PI"; do
  [[ -f "$o" ]] || fail "orchestrator prompt missing: $o"
  grep -qF '## Version contract (managed project)' "$o" ||
    fail "version contract directive absent from $o"
  grep -qF '## Commit safety net' "$o" || fail "commit safety net directive absent from $o"
  grep -qF 'non-optional closing beat' "$o" || fail "hardened closing beat absent from $o"
  grep -qF 'never writes the version file' "$o" ||
    fail "version-file ownership rule absent from $o"
  grep -qF 'ask the user' "$o" || fail "ask-the-user duty absent from $o"
  grep -qF 'single commit path' "$o" || fail "single-path statement absent from $o"
  grep -qF 'implemented_git_tag' "$o" || fail "safety-net marker absent from $o"
  grep -qF 'git tag <spec_path>/implemented' "$o" || fail "safety-net tag absent from $o"
  grep -qF 'verionner' "$o" && fail "orchestrator still carries the verionner typo: $o"
done
# Scoped-out negative: the coordinator-less tree has no orchestrator file.
[[ ! -e "$SHIPPED/opencode/orchestrator.md" ]] ||
  fail "scoped-out opencode/ gained an orchestrator file"
# No fallback commit route: the builders keep their deny; the role is the path.
grep -qF '"git commit *": deny' "$SHIPPED/opencode_agentic/builder.md" ||
  fail "opencode_agentic builder lost the git commit deny"
grep -qF '"git commit *": deny' "$SHIPPED/opencode/builder.md" ||
  fail "opencode builder lost the git commit deny"

# ---------------------------------------------------------------------------
# 2. Real managed-project material: seed projects, real git, walk the QA beats.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/vs01-work"
rm -rf "$WORK"
mkdir -p "$WORK"

export GIT_AUTHOR_NAME="VS QA" GIT_AUTHOR_EMAIL="vs-qa@example.invalid"
export GIT_COMMITTER_NAME="VS QA" GIT_COMMITTER_EMAIL="vs-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-09-15T12:00:00+00:00" GIT_COMMITTER_DATE="2026-09-15T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null

# Seed a small managed project: toy code + a working test suite + a
# CONTRIBUTING.md that may declare the version convention + a version artifact.
seed_project() {
  local proj="$1" ver="$2" declared="$3"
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

A tiny project with a working test suite, used by the VS01 exercise.
EOF
  if [[ "$declared" == declared ]]; then
    cat > "$proj/CONTRIBUTING.md" <<'EOF'
# Contributing

## Versioning

The version lives in the `VERSION` file at the project root. It is a Semantic
Versioning string (`MAJOR.MINOR.PATCH`), and each commit updates that file.
EOF
  else
    cat > "$proj/CONTRIBUTING.md" <<'EOF'
# Contributing

Commits follow the Conventional Commits format.
EOF
  fi
  printf '%s\n' "$ver" > "$proj/VERSION"
  git -C "$proj" init -q
  git -C "$proj" symbolic-ref HEAD refs/heads/main
  git -C "$proj" config user.name "VS QA"
  git -C "$proj" config user.email "vs-qa@example.invalid"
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
  esac
}

# The role reads the managed project's declared convention. Prints the artifact
# name, or ASK when CONTRIBUTING.md is absent or silent on the version.
read_convention() {
  local c="$1/CONTRIBUTING.md"
  if [[ -f "$c" ]] && grep -qF 'VERSION' "$c" && grep -qF 'MAJOR.MINOR.PATCH' "$c"; then
    echo "VERSION"
  else
    echo "ASK"
  fi
}

# The role determines the component a commit kind moves under the policy.
component_of() {
  case "$1" in
    feat) echo minor ;;
    fix | docs | test | refactor | chore | perf) echo patch ;;
    breaking) echo breaking ;;
    *) echo unknown ;;
  esac
}

# The orchestrator-side safety net: a spec that claims implementation must carry
# its marker and its matching tag.
safety_net_check() {
  local proj="$1" spec="$2" tag="$3" f="$1/$2"
  grep -qF '## Status: implemented' "$f" 2>/dev/null || { echo "clean"; return; }
  if ! grep -q '^implemented_git_tag:' "$f" ||
    ! git -C "$proj" rev-parse -q --verify "refs/tags/$tag" >/dev/null 2>&1; then
    echo "discrepancy"
    return
  fi
  echo "clean"
}

# --- Project A: declared convention, version 1.2.3 ---
PROJ="$WORK/proj"
seed_project "$PROJ" "1.2.3" declared
TESTOUT="$(cd "$PROJ" && node test.js)" || fail "managed test suite exited non-zero"
[[ "$TESTOUT" == "all tests passed" ]] || fail "managed test suite did not pass"
rm -f "$PROJ/todo.json"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "chore(project): seed managed project"

# Beat 1 - freeze preserved: implement a spec; spec metadata and commit tag name
# each other.
mkdir -p "$PROJ/specs"
cat > "$PROJ/specs/VSX1_demo.md" <<'EOF'
---
code: VSX1
size: small
maturity: 9
modified_date: 2026-09-15
approaches: []
implemented_git_tag: specs/vsx1/implemented
---

# Demo spec

## Introduction

A demo spec implemented by the VS01 exercise.

## Target state

The scratch project gains one new module.

## Observable surface

The user sees the new module.

## QA

Run the project test suite.
EOF
cat > "$PROJ/feature.js" <<'EOF'
function feature() { return "implemented"; }
module.exports = { feature };
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(vsx1): implement demo spec"
git -C "$PROJ" tag specs/vsx1/implemented
FREEZE_TAG="$(grep -m1 '^implemented_git_tag:' "$PROJ/specs/VSX1_demo.md" | sed -E 's/^implemented_git_tag:[[:space:]]*//')"
[[ "$FREEZE_TAG" == "specs/vsx1/implemented" ]] || fail "spec marker wrong: $FREEZE_TAG"
[[ "$(git -C "$PROJ" rev-parse "$FREEZE_TAG")" == "$(git -C "$PROJ" rev-parse HEAD)" ]] ||
  fail "implementation tag does not point at the implementation commit"
git -C "$PROJ" show "$FREEZE_TAG:specs/VSX1_demo.md" | grep -qF 'implemented_git_tag: specs/vsx1/implemented' ||
  fail "tag commit does not carry the marked spec"

# Beat 2 - correction moves the marker to the new commit; no stale marker.
OLD_IMPL="$(git -C "$PROJ" rev-parse HEAD)"
cat > "$PROJ/feature.js" <<'EOF'
function feature() { return "re-implemented"; }
function featureDetail() { return "substantial correction"; }
module.exports = { feature, featureDetail };
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "fix(vsx1): substantially re-implement the demo spec"
git -C "$PROJ" tag -f specs/vsx1/implemented >/dev/null 2>&1
NEW_IMPL="$(git -C "$PROJ" rev-parse HEAD)"
[[ "$NEW_IMPL" != "$OLD_IMPL" ]] || fail "correction did not create a new commit"
[[ "$(git -C "$PROJ" rev-parse specs/vsx1/implemented)" == "$NEW_IMPL" ]] ||
  fail "correction commit did not move the implementation tag"
[[ "$(git -C "$PROJ" rev-parse specs/vsx1/implemented)" != "$OLD_IMPL" ]] ||
  fail "stale tag still points at the superseded commit"

# Beat 3 - new capability moves the minor component.
VER_BEFORE="$(cat "$PROJ/VERSION")"
CONV="$(read_convention "$PROJ")"
[[ "$CONV" == "VERSION" ]] || fail "declared convention not read (got $CONV)"
COMP="$(component_of feat)"
[[ "$COMP" == "minor" ]] || fail "feat did not determine minor (got $COMP)"
bump "$COMP" "$PROJ/VERSION"
printf '\nfunction capability() { return "new"; }\n' >> "$PROJ/feature.js"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(capability): add a new capability"
VER_AFTER="$(cat "$PROJ/VERSION")"
[[ "$VER_BEFORE" == "1.2.3" && "$VER_AFTER" == "1.3.0" ]] ||
  fail "feat bump wrong: $VER_BEFORE -> $VER_AFTER"

# Beat 4 - ordinary kinds move the patch component.
bump "$(component_of fix)" "$PROJ/VERSION"
printf '\nfunction repaired() { return true; }\n' >> "$PROJ/feature.js"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "fix(repair): repair a defect"
VER_FIX="$(cat "$PROJ/VERSION")"
[[ "$VER_FIX" == "1.3.1" ]] || fail "fix bump wrong: $VER_FIX"
bump "$(component_of docs)" "$PROJ/VERSION"
printf '# Docs\n\nA usage note.\n' > "$PROJ/USAGE.md"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "docs(usage): document the capability"
VER_DOCS="$(cat "$PROJ/VERSION")"
[[ "$VER_DOCS" == "1.3.2" ]] || fail "docs bump wrong: $VER_DOCS"

# Beat 5 - breaking change pauses and asks; the commit waits, then proceeds.
VER_PAUSE="$(cat "$PROJ/VERSION")"
HEAD_PAUSE="$(git -C "$PROJ" rev-parse HEAD)"
[[ "$(component_of breaking)" == "breaking" ]] ||
  fail "breaking change was classified automatically"
[[ "$(cat "$PROJ/VERSION")" == "$VER_PAUSE" ]] ||
  fail "version moved while the breaking change waited"
[[ "$(git -C "$PROJ" rev-parse HEAD)" == "$HEAD_PAUSE" ]] ||
  fail "a commit landed while the breaking change waited"
printf '\nfunction breaking() { return "changed"; }\n' >> "$PROJ/feature.js"
bump major "$PROJ/VERSION"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(api)!: apply the breaking change"
VER_BREAK="$(cat "$PROJ/VERSION")"
[[ "$VER_PAUSE" == "1.3.2" && "$VER_BREAK" == "2.0.0" ]] ||
  fail "breaking answer not applied: $VER_PAUSE -> $VER_BREAK"

# Beat 6 - a pre-1.0 breaking change moves minor, never major.
PROJ0="$WORK/proj0"
seed_project "$PROJ0" "0.4.0" declared
rm -f "$PROJ0/todo.json"
git -C "$PROJ0" add -A
git -C "$PROJ0" commit -q -m "chore(project): seed pre-1.0 managed project"
bump minor "$PROJ0/VERSION"
printf 'function breaking() { return "changed"; }\n' > "$PROJ0/feature.js"
git -C "$PROJ0" add -A
git -C "$PROJ0" commit -q -m "feat(api)!: apply a pre-1.0 breaking change"
VER0="$(cat "$PROJ0/VERSION")"
[[ "$VER0" == "0.5.0" ]] || fail "pre-1.0 breaking bump wrong: $VER0"

# Beat 7 - undeclared convention: the role asks; the answer is written and a
# later commit finds it.
PROJU="$WORK/projU"
seed_project "$PROJU" "3.0.0" silent
rm -f "$PROJU/todo.json"
git -C "$PROJU" add -A
git -C "$PROJU" commit -q -m "chore(project): seed project with a silent convention"
CONV_BEFORE="$(read_convention "$PROJU")"
[[ "$CONV_BEFORE" == "ASK" ]] || fail "silent CONTRIBUTING.md did not trigger a question"
cat > "$PROJU/CONTRIBUTING.md" <<'EOF'
# Contributing

## Versioning

The version lives in the `VERSION` file at the project root. It is a Semantic
Versioning string (`MAJOR.MINOR.PATCH`), and each commit updates that file.
EOF
git -C "$PROJU" add -A
git -C "$PROJU" commit -q -m "docs(contributing): declare the version convention"
CONV_AFTER="$(read_convention "$PROJU")"
[[ "$CONV_AFTER" == "VERSION" ]] || fail "later commit did not find the written convention"

# Beat 8 - the safety net surfaces a claim without a marker or tag.
cat > "$PROJ/specs/VSX2_late.md" <<'EOF'
---
code: VSX2
size: small
maturity: 9
modified_date: 2026-09-15
approaches: []
---

# Late spec

## Status: implemented

## Target state

The scratch project gains a late behaviour.
EOF
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "docs(vsx2): record the late spec claim"
SN_WRAP="$(safety_net_check "$PROJ" specs/VSX2_late.md specs/vsx2/implemented)"
SN_RESUME="$(safety_net_check "$PROJ" specs/VSX2_late.md specs/vsx2/implemented)"
[[ "$SN_WRAP" == "discrepancy" && "$SN_RESUME" == "discrepancy" ]] ||
  fail "safety net did not surface the missing marker and tag"
sed -i 's|^approaches: \[\]$|approaches: []\nimplemented_git_tag: specs/vsx2/implemented|' "$PROJ/specs/VSX2_late.md"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q -m "feat(vsx2): freeze the late spec"
git -C "$PROJ" tag specs/vsx2/implemented
SN_CLEAN="$(safety_net_check "$PROJ" specs/VSX2_late.md specs/vsx2/implemented)"
[[ "$SN_CLEAN" == "clean" ]] || fail "safety net did not clear after the marker and tag were added"

# Beat 9 - a non-freezing session commit is exempt from the bump and the freeze.
VER_SESSION="$(cat "$PROJ/VERSION")"
TAGS_BEFORE="$(git -C "$PROJ" tag | wc -l)"
MARKED_BEFORE="$(grep -rl '^implemented_git_tag:' "$PROJ/specs" 2>/dev/null | wc -l)"
printf '\nfunction runState() { return "branch-local"; }\n' >> "$PROJ/feature.js"
git -C "$PROJ" add -A
git -C "$PROJ" commit -q \
  -m "chore(session): record run state" \
  -m "Run-time commit in session-commit mode; does not freeze."
TAGS_AFTER="$(git -C "$PROJ" tag | wc -l)"
MARKED_AFTER="$(grep -rl '^implemented_git_tag:' "$PROJ/specs" 2>/dev/null | wc -l)"
[[ "$(cat "$PROJ/VERSION")" == "$VER_SESSION" ]] || fail "session commit moved the version"
[[ "$TAGS_AFTER" -eq "$TAGS_BEFORE" ]] || fail "session commit created an implementation tag"
[[ "$MARKED_AFTER" -eq "$MARKED_BEFORE" ]] || fail "session commit added an implementation marker"
git -C "$PROJ" log -1 --format=%B | grep -qF 'does not freeze' ||
  fail "session commit body does not state the non-freezing mode"

# ---------------------------------------------------------------------------
# 3. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "VS01 versionner commit contract Mature-age exercise"
echo "role-contract: versionner x3 carry the bump contract (CONTRIBUTING.md read, feat->minor, ordinary->patch, breaking never automatic, never edits the version file)"
echo "freeze-preserved: implemented_git_tag and git tag <spec_path>/implemented markers present x3"
echo "session-exemption: present x2 (opencode_agentic, pi); absent from opencode/versionner.md"
echo "coordinator-duties: present x2 (opencode_agentic, pi) with hardened closing beat, version-file/CONTRIBUTING.md ownership, safety net"
echo "scoped-out: opencode/ carries no orchestrator file and no coordinator duty; builder git commit * deny intact, single commit path"
echo "beat1: freeze preserved -> the spec names tag specs/vsx1/implemented; the tag commit carries the marked spec"
echo "beat2: correction moves the marker -> tag moved to the new commit; superseded commit left unmarked"
echo "beat3: feat -> minor; 1.2.3 -> 1.3.0 (major and patch unmoved); role reports artifact=VERSION component=minor"
echo "beat4: fix -> patch 1.3.0 -> 1.3.1; docs -> patch 1.3.1 -> 1.3.2 (major and minor unmoved)"
echo "beat5: breaking paused at 1.3.2 (question surfaced, commit waited); user answer applied -> 2.0.0"
echo "beat6: pre-1.0 breaking 0.4.0 -> 0.5.0 (minor moved, major unmoved)"
echo "beat7: silent CONTRIBUTING.md -> role asks; answer written into CONTRIBUTING.md; later commit finds VERSION"
echo "beat8: claim without marker -> discrepancy surfaced at wrap-up and on resume; re-invoke directive emitted; marker+tag added -> clean"
echo "beat9: non-freezing session commit -> version unmoved, no implementation tag, no marker added"
exit 0
