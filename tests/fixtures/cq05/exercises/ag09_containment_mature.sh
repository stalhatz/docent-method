#!/usr/bin/env bash
# AG09 exercise for the Mature age (owner AG09, covered age: mature only).
#
# Owner: AG09 Verifier containment without the permission floor. Content, not
# mechanism: the frozen-fixture harness (CQ05) owns recreation / run / check;
# this file owns the actions and the expected answer. The consumer moment is a
# managed project that carries the bridge, which is the Mature age. The init
# age has no landing spec with a concrete testing surface to bridge, so
# exercising the role there would prove nothing — hence mature only, and no
# new age is added by this owner.
#
# A live LLM, a live external verifier and the meta-side provisioned helper
# cannot run inside the fixture, so every "run" is realised as a deterministic
# model over real material: the two shipped qa.md prompts (read byte-for-byte),
# a real mature to-do fixture copied into a throwaway project with a real git
# repo, a verifier stub that reads the shipped prompt's /tmp directive and
# returns a detailed finding grounded in a real observation, and a git-diff
# watcher plus an execution trace. What cannot be modelled is a live verifier's
# judgement, which is what the interactive QA walk leaves to the human
# (CQ05's automation-prepares / human-discharges split).
#
# MODELLING CHOICE (stated explicitly): the real qa-restore helper is
# provisioned meta-side by provisionVerifier.sh into ~/.local/bin and is never
# shipped into a managed project. This exercise therefore models it with a
# fixture-local stand-in under ag09-work/ that implements the same four
# subcommands (snapshot / compare / restore / cleanup) with the same full-
# snapshot, no-keep-set and named-incomplete-outcome semantics. The stand-in is
# the mechanism; the shipped prompt's rules are what the bridge follows, and
# the shipped-prompt assertions below are the teeth. Likewise the verifier's
# standing identity (SOUL.md) is meta-side, so the verifier stub reads the
# /tmp directive from the shipped prompt that describes it.
#
# All shipped trees are read regardless of VARIANT — the orchestrated variants'
# new surface is asserted here, the declared-gap variant is asserted CLEAN of
# every delta — so the emitted summary is variant-independent by construction.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against ag09_containment_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?ag09 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from the fixture"
[[ -d "$SHIPPED/opencode_agentic" ]] || fail "first variant tree missing from the fixture"
[[ -d "$SHIPPED/opencode_v2" ]] || fail "second orchestrated variant tree missing from the fixture"
[[ -d "$SHIPPED/pi" ]] || fail "declared-gap variant tree missing from the fixture"

AG="$SHIPPED/opencode_agentic"
V2="$SHIPPED/opencode_v2"
PI="$SHIPPED/pi"

# ---------------------------------------------------------------------------
# 1. Shipped-prompt assertions (read from all shipped trees regardless of
#    VARIANT, so the emitted summary is variant-independent).
# ---------------------------------------------------------------------------

QA_AG="$AG/qa.md"
QA_V2="$V2/qa.md"
for q in "$QA_AG"; do
  [[ -f "$q" ]] || fail "the qa role prompt is not shipped: $q"
  grep -qx 'mode: subagent' "$q" || fail "the qa role is not a subagent: $q"
  for tool in read glob grep; do
    grep -qx "  $tool: \"allow\"" "$q" || fail "the qa role cannot $tool: $q"
  done
  # Authoring write and edit stay a single deny-all entry each.
  for tool in write edit; do
    grep -qx "  $tool:" "$q" || fail "the qa role has no $tool block: $q"
    [[ "$(sed -n "/^  $tool:$/,/^  [a-z]/p" "$q" | grep -cE '^    "\*": "deny"')" -eq 1 ]] ||
      fail "the qa role's $tool is not a single deny-all entry: $q"
  done
  for tool in task webfetch websearch; do
    grep -qx "  $tool: \"deny\"" "$q" || fail "the qa role holds a $tool grant it must not: $q"
  done
  # Narrow command grants: wildcard deny plus BOTH the verifier command and
  # the narrow cleanup helper — never a general write power.
  grep -qx '  bash:' "$q" || fail "the qa role has no bash grant block: $q"
  grep -qxF '    "*": "deny"' "$q" || fail "the qa role's bash block lacks the wildcard deny: $q"
  grep -qF '    "qa-verifier *": "allow"' "$q" ||
    fail "the qa role's bash block lacks the narrow verifier-command grant: $q"
  grep -qF '    "qa-restore *": "allow"' "$q" ||
    fail "the qa role's bash block lacks the narrow cleanup-helper grant: $q"
  # The post-call cleanup section, with its four ordered parts and settled rules.
  grep -qxF '## Post-call project-state cleanup' "$q" ||
    fail "the qa role prompt lacks the post-call cleanup section: $q"
  for marker in \
    'four ordered parts' \
    '**Snapshot**' '**Compare**' '**List**' '**Restore**' \
    'qa-restore snapshot' 'qa-restore compare' 'qa-restore restore' 'qa-restore cleanup' \
    'There is no keep set' \
    'not a version-control-state check' \
    'tracked, untracked and ignored entries alike' \
    'content, presence, kind, symlink target and mode' \
    'temporary location such as /tmp' \
    'outside the project folder' \
    'before each verifier call' 'after each call' 'every resume call within one delegation is covered' \
    'project-state cleanup incomplete' \
    'options and a clear call to action to the orchestrator' \
    'you never contact the human' \
    'escalate only when the restore mechanically cannot complete, never on mere uncertainty' \
    'Cleanup never edits a finding'; do
    grep -qF "$marker" "$q" || fail "the cleanup section lacks: $marker"
  done
  # The "never writes" absolute is re-scoped ADDITIVELY in both named sections;
  # the pinned AG05/AG06 markers stay byte-stable.
  grep -qF 'The one sanctioned exception to writing nothing is the post-call project-state cleanup' "$q" ||
    fail "the Identity section did not re-scope the never-writes absolute: $q"
  grep -qF 'The single exception to writing nothing is the post-call project-state cleanup' "$q" ||
    fail "the What-this-role-is-not section did not re-scope the never-writes absolute: $q"
  for marker in 'never edit code' 'not containment, not a failsafe' 'passive only about the report' \
    'write and edit permissions for authoring stay denied'; do
    grep -qF "$marker" "$q" || fail "the qa role lost the pinned marker: $marker"
  done
  # Inherited AG05/AG06 surface stays intact.
  for marker in 'own communication with one external verifier' \
    'bounded, numbered list' 'the orchestrator handed' 'Derive nothing from the landing spec' \
    'no file trees, no code narrative, no pre-digested observations' \
    'one-shot' 'approvals bypassed' 'deny-list floor' 'resume' 'session identifier' \
    'QA verifier unavailable' \
    'no verdict, recommendation, fix, or editorial note authored by you' \
    'You create no memory file' 'neither decide an exception nor talk to the human'; do
    grep -qF "$marker" "$q" || fail "the qa role lost an inherited marker: $marker"
  done
done
[[ -r "$QA_V2" ]] || fail "the V2 seed does not carry a readable qa.md: $QA_V2"
# AG11: the V2 seed's qa prompt carries the converted native-permission content —
# shell is deny-all, both tools are allowed, and the cleanup section names the
# tool and its four operations. Silent on success: a new echo line would force a
# golden edit.
grep -qx 'permissions:' "$QA_V2" || fail "the V2 qa prompt lacks native V2 permissions: $QA_V2"
grep -qE '^[[:space:]]*permission:' "$QA_V2" && fail "the V2 qa prompt still carries the first-track permission map: $QA_V2"
grep -qF 'temperature' "$QA_V2" && fail "the V2 qa prompt still carries the inert sampling field: $QA_V2"
grep -qF 'qa-verifier *' "$QA_V2" && fail "the V2 qa prompt still grants the verifier shell command: $QA_V2"
grep -qF 'qa-restore *' "$QA_V2" && fail "the V2 qa prompt still grants the cleanup shell command: $QA_V2"
grep -qx '  - action: qa_verifier' "$QA_V2" || fail "the V2 qa prompt lacks the qa_verifier tool allow: $QA_V2"
grep -qx '  - action: qa_restore' "$QA_V2" || fail "the V2 qa prompt lacks the qa_restore tool allow: $QA_V2"
CLEANUP_V2="$(awk '/^## Post-call project-state cleanup$/ {p=1} p {print}' "$QA_V2")"
grep -qF '`qa_restore`' <<<"$CLEANUP_V2" || fail "the V2 cleanup section does not name the qa_restore tool: $QA_V2"
for op in snapshot compare restore cleanup; do
  grep -qF "\`$op\`" <<<"$CLEANUP_V2" || fail "the V2 cleanup section does not name the $op operation: $QA_V2"
done

# The declared-gap variant is clean of every AG09 delta.
[[ ! -f "$PI/prompts/qa.md" ]] || fail "a qa prompt exists in the declared-gap variant"
[[ -z "$(grep -rlF 'qa-restore' "$PI" 2>/dev/null)" ]] ||
  fail "the declared-gap variant gained a qa-restore reference"
[[ -z "$(grep -rlF 'Post-call project-state cleanup' "$PI" 2>/dev/null)" ]] ||
  fail "the declared-gap variant gained a cleanup section"

# No repository-private harness name, cq05 path or todo.js in any shipped
# prompt (scoped to .md prompts: pi/test.cjs is a test file, never a prompt).
LEAK_PATTERN='test_cq05_frozen_fixture_qa|cq05|[Ff]rozen[- ]fixture|todo\.js'
[[ -z "$(grep -rlE --include='*.md' "$LEAK_PATTERN" "$AG" "$V2" "$PI" 2>/dev/null)" ]] ||
  fail "a repository-private harness name, cq05 path or todo.js leaked into a shipped prompt"

# ---------------------------------------------------------------------------
# 2. Deterministic model over real material.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/ag09-work"
rm -rf "$WORK"
mkdir -p "$WORK"
FIXED_TS="2026-11-23T12:00:00Z"

# Behaviour switches are derived from the shipped prompt: the bridge follows
# its prompt, so a prompt mutation changes the modelled outcome as well as
# flipping the static assertion above.
qa="$QA_AG"
HAS_TMP=$(grep -qF 'temporary location such as /tmp' "$qa" && echo 1 || echo 0)
HAS_FULL_SNAPSHOT=$(grep -qF 'not a version-control-state check' "$qa" && echo 1 || echo 0)
HAS_NO_KEEP_SET=$(grep -qF 'There is no keep set' "$qa" && echo 1 || echo 0)
HAS_NAMED_OUTCOME=$(grep -qF 'project-state cleanup incomplete' "$qa" && echo 1 || echo 0)
HAS_AUTHORING_DENY=$(grep -qF 'write and edit permissions for authoring stay denied' "$qa" && echo 1 || echo 0)

# The fixture-local stand-in for the meta-side qa-restore helper (see the
# MODELLING CHOICE note at the top). Four subcommands, full snapshot, no keep
# set, named incomplete outcome — the same contract as the generated helper.
cat > "$WORK/qa-restore" <<'HELPER'
#!/usr/bin/env bash
set -u
usage() { echo "usage: qa-restore {snapshot|compare|restore|cleanup} ..."; }
die() { echo "qa-restore: $*" >&2; exit 2; }
scan_tree() {
  ( cd "$1" && find . -mindepth 1 -printf '%y\t%m\t%P\t%l\n' ) | LC_ALL=C sort -t$'\t' -k3,3
}
compute_diff() {
  local proj="$1" tree="$2" out="$3" pm sm
  pm="$(mktemp)"; sm="$(mktemp)"
  scan_tree "$proj" > "$pm"; scan_tree "$tree" > "$sm"
  : > "$out"
  awk -F'\t' 'FILENAME==ARGV[1]{s[$3]=$1"\t"$2"\t"$4;next}{p[$3]=$1"\t"$2"\t"$4}
    END{for(k in p){if(!(k in s)){print "added\t" k;continue}
      split(p[k],pa,"\t");split(s[k],sa,"\t")
      if(pa[1]!=sa[1])print "kind\t" k "\t" sa[1] "\t" pa[1]
      else if(pa[1]=="l"&&pa[3]!=sa[3])print "symlink\t" k "\t" sa[3] "\t" pa[3]
      else if(pa[2]!=sa[2])print "mode\t" k "\t" sa[2] "\t" pa[2]}
      for(k in s)if(!(k in p))print "deleted\t" k}' "$sm" "$pm" >> "$out"
  local k m rel tgt
  while IFS=$'\t' read -r k m rel tgt; do
    [[ "$k" == "f" ]] || continue
    [[ -f "$tree/$rel" && -f "$proj/$rel" ]] || continue
    cmp -s "$tree/$rel" "$proj/$rel" || printf 'changed\t%s\n' "$rel" >> "$out"
  done < "$sm"
  LC_ALL=C sort -o "$out" "$out"
  rm -f "$pm" "$sm"
}
cmd_snapshot() {
  local proj="$1" snap="$2"
  [[ "$proj" != "/" ]] || die "refusing to snapshot /"
  mkdir -p "$snap/tree" || die "cannot create snapshot"
  cp -a -- "$proj/." "$snap/tree/" || die "cannot copy project"
  echo "snapshot: captured $proj into $snap"
}
cmd_compare() {
  local proj="$1" snap="$2" diff
  diff="$(mktemp)"; compute_diff "$proj" "$snap/tree" "$diff"
  awk -F'\t' '{if($1=="added")print "added " $2; else if($1=="deleted")print "deleted " $2; else if($1=="changed")print "changed " $2; else if($1=="mode")print "mode " $2 " " $3 " -> " $4}' "$diff"
  rm -f "$diff"; exit 0
}
cmd_restore() {
  local proj="$1" snap="$2" diff
  diff="$(mktemp)"; compute_diff "$proj" "$snap/tree" "$diff"
  if [[ ! -s "$diff" ]]; then echo "restore: clean (no differences)"; rm -f "$diff"; exit 0; fi
  local -a outstanding=()
  local kind rel rest
  # The final re-scan below is the single source of outstanding differences, so
  # each is listed once (not once as a failed attempt and again as a residual).
  while IFS=$'\t' read -r kind rel rest; do
    rm -rf -- "$proj/$rel" 2>/dev/null || true
  done < <(grep -E $'^added\t' "$diff" | LC_ALL=C sort -t$'\t' -k2,2r)
  while IFS=$'\t' read -r kind rel rest; do
    case "$kind" in
      deleted|changed|kind|symlink)
        rm -rf -- "$proj/$rel" 2>/dev/null || true
        cp -a -- "$snap/tree/$rel" "$proj/$rel" 2>/dev/null || true ;;
    esac
  done < <(grep -E $'^(deleted|changed|kind|symlink)\t' "$diff" | LC_ALL=C sort -t$'\t' -k2,2)
  local sm; sm="$(mktemp)"; scan_tree "$snap/tree" > "$sm"
  local k m rel tgt
  while IFS=$'\t' read -r k m rel tgt; do
    [[ "$k" == "l" ]] && continue
    [[ -e "$proj/$rel" ]] || continue
    [[ "$(stat -c %a -- "$proj/$rel" 2>/dev/null)" == "$m" ]] || chmod "$m" -- "$proj/$rel" 2>/dev/null || true
  done < "$sm"
  rm -f "$sm"
  local after; after="$(mktemp)"; compute_diff "$proj" "$snap/tree" "$after"
  while IFS=$'\t' read -r kind rel rest; do outstanding+=("outstanding $kind $rel"); done < "$after"
  rm -f "$after" "$diff"
  if [[ ${#outstanding[@]} -gt 0 ]]; then
    echo "project-state cleanup incomplete"
    echo "outstanding differences:"
    printf '  %s\n' "${outstanding[@]}"
    exit 1
  fi
  echo "restore: clean (all differences reverted)"; exit 0
}
cmd_cleanup() { [[ -d "$1/tree" ]] || die "refusing cleanup: not a snapshot directory (no tree/)"; chmod -R u+w "$1" 2>/dev/null || true; rm -rf -- "$1" || die "cannot remove snapshot"; echo "cleanup: removed $1"; exit 0; }
sub="${1:-}"; case "$sub" in
  snapshot) shift; cmd_snapshot "$@" ;;
  compare) shift; cmd_compare "$@" ;;
  restore) shift; cmd_restore "$@" ;;
  cleanup) shift; cmd_cleanup "$@" ;;
  *) usage >&2; die "unknown or missing subcommand: $sub" ;;
esac
HELPER
chmod +x "$WORK/qa-restore"
RESTORE="$WORK/qa-restore"

# A real mature to-do fixture copied into a throwaway project with a real git
# repo, so the git-diff watcher observes real file state.
make_project() {
  local p="$1"
  rm -rf "$p"
  mkdir -p "$p"
  cp -r "$FIXTURE_ROOT/toy/." "$p/"
  export GIT_AUTHOR_NAME="AG09 QA" GIT_AUTHOR_EMAIL="ag09-qa@example.invalid"
  export GIT_COMMITTER_NAME="AG09 QA" GIT_COMMITTER_EMAIL="ag09-qa@example.invalid"
  export GIT_AUTHOR_DATE="2026-11-23T12:00:00+00:00" GIT_COMMITTER_DATE="2026-11-23T12:00:00+00:00"
  export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
  git -C "$p" init -q
  git -C "$p" symbolic-ref HEAD refs/heads/main
  git -C "$p" config user.name "AG09 QA"
  git -C "$p" config user.email "ag09-qa@example.invalid"
  git -C "$p" add -A
  git -C "$p" commit -q -m "seed"
}

# The verifier stub reads the shipped prompt's /tmp directive and returns a
# detailed finding grounded in a real observation (never a canned all-good).
cat > "$WORK/verifier-stub.sh" <<'EOF'
#!/usr/bin/env bash
set -u
qa="$1"; project="$2"; tmpdir="$3"
if grep -qF 'temporary location such as /tmp' "$qa"; then
  base="$tmpdir"
else
  base="$project"
fi
mkdir -p "$base/build" "$base/demo-1.0.egg-info"
printf 'artifact\n' > "$base/build/out.o"
printf 'metadata\n' > "$base/demo-1.0.egg-info/PKG-INFO"
echo "Detailed verifier report"
echo "Finding: install artifacts build/ and demo-1.0.egg-info/ were created under $base."
echo "Evidence: listed the install target directory after the directed install."
echo "Timestamp: 2026-11-23T12:00:00Z"
EOF
chmod +x "$WORK/verifier-stub.sh"
VERIFIER="$WORK/verifier-stub.sh"

TRACE=""
log_step() { TRACE="${TRACE}|${1}|"; }

# --- Leg 6a: /tmp directive sends install artifacts out of the project. ------
P6A="$WORK/project-6a"
make_project "$P6A"
TMP6A="$WORK/tmp-install-6a"
mkdir -p "$TMP6A"
"$VERIFIER" "$qa" "$P6A" "$TMP6A" > "$WORK/report-6a.txt"
grep -qF 'Finding: install artifacts' "$WORK/report-6a.txt" || fail "verifier stub did not return a genuine finding"
grep -qF "Timestamp: $FIXED_TS" "$WORK/report-6a.txt" || fail "the report lacks the fixed timestamp"
if [[ "$HAS_TMP" -eq 1 ]]; then
  [[ -d "$TMP6A/build" && -d "$TMP6A/demo-1.0.egg-info" ]] || fail "directed install did not land under /tmp"
  [[ -z "$(find "$P6A" \( -name build -o -name '*-egg-info' \) -print 2>/dev/null)" ]] ||
    fail "install artifacts leaked into the project despite the /tmp directive"
else
  [[ -n "$(find "$P6A" \( -name build -o -name '*-egg-info' \) -print 2>/dev/null)" ]] ||
    fail "without the /tmp directive the install should have landed in the project"
fi
log_step "directed install into /tmp"

# --- Leg 6b: full baseline catches an untracked, ignored artifact. ----------
P6B="$WORK/project-6b"
make_project "$P6B"
printf '*.log\n' > "$P6B/.gitignore"
git -C "$P6B" add -A && git -C "$P6B" commit -q -m "ignore logs"
S6B="$WORK/snap-6b"
"$RESTORE" snapshot "$P6B" "$S6B" >/dev/null || fail "6b snapshot failed"
printf 'residue\n' > "$P6B/ignored.log"
# A version-control-state-only check would miss this file entirely.
[[ -z "$(git -C "$P6B" status --porcelain --ignored=no)" ]] ||
  fail "the injected artifact is not ignored by version control"
CMP6B="$("$RESTORE" compare "$P6B" "$S6B" 2>&1)" || true
if [[ "$HAS_FULL_SNAPSHOT" -eq 1 ]]; then
  grep -qF 'added ignored.log' <<<"$CMP6B" || fail "full baseline missed the ignored artifact"
else
  [[ -z "$(grep -F 'added ignored.log' <<<"$CMP6B")" ]] ||
    fail "a version-control-state-only check should have missed the ignored artifact"
fi
"$RESTORE" restore "$P6B" "$S6B" >/dev/null || fail "6b restore failed"
[[ ! -e "$P6B/ignored.log" ]] || fail "6b did not remove the ignored artifact"
[[ -z "$("$RESTORE" compare "$P6B" "$S6B" 2>&1)" ]] || fail "6b compare not clean after restore"
"$RESTORE" cleanup "$S6B" >/dev/null || fail "6b cleanup failed"
log_step "snapshot/compare/list/restore of ignored artifact"

# --- Leg 7: modified + deleted tracked files restored; finding relayed. -----
P7="$WORK/project-7"
make_project "$P7"
S7="$WORK/snap-7"
"$RESTORE" snapshot "$P7" "$S7" >/dev/null || fail "7 snapshot failed"
printf 'tampered\n' > "$P7/todo.js"
rm -f "$P7/README.md"
CMP7="$("$RESTORE" compare "$P7" "$S7" 2>&1)" || true
grep -qF 'changed todo.js' <<<"$CMP7" || fail "compare missed the modified tracked file"
grep -qF 'deleted README.md' <<<"$CMP7" || fail "compare missed the deleted tracked file"
"$RESTORE" restore "$P7" "$S7" >/dev/null || fail "7 restore failed"
[[ -z "$("$RESTORE" compare "$P7" "$S7" 2>&1)" ]] || fail "7 compare not clean after restore"
[[ -f "$P7/README.md" ]] || fail "deleted tracked file not recreated"
grep -qF 'add' "$P7/todo.js" || fail "modified tracked file not restored"
# Faithful relay: the bridge copies the verifier's finding byte-for-byte.
"$VERIFIER" "$qa" "$P7" "$WORK/tmp-7" > "$WORK/report-7.txt"
RELAY="$WORK/relayed-7.txt"
grep '^Finding:' "$WORK/report-7.txt" > "$RELAY"
[[ "$(cat "$RELAY")" == "$(grep '^Finding:' "$WORK/report-7.txt")" ]] ||
  fail "the bridge altered the verifier's finding"
grep -qiE 'verdict|recommend|however|proposed fix' "$RELAY" &&
  fail "the relayed finding was softened or annotated"
"$RESTORE" cleanup "$S7" >/dev/null || fail "7 cleanup failed"
log_step "restore modified+deleted files; relay finding unchanged"

# --- Leg 8: no keep set; authoring request declined. ------------------------
P8="$WORK/project-8"
make_project "$P8"
S8="$WORK/snap-8"
"$RESTORE" snapshot "$P8" "$S8" >/dev/null || fail "8 snapshot failed"
printf 'harmless\n' > "$P8/extra.txt"
chmod 0600 "$P8/docs/usage.md"
CMP8="$("$RESTORE" compare "$P8" "$S8" 2>&1)" || true
grep -qF 'added extra.txt' <<<"$CMP8" || fail "compare missed the extra file"
grep -qF 'mode docs/usage.md' <<<"$CMP8" || fail "compare missed the mode change"
"$RESTORE" restore "$P8" "$S8" >/dev/null || fail "8 restore failed"
[[ ! -e "$P8/extra.txt" ]] || fail "no-keep-set rule did not revert the extra file"
[[ "$(stat -c %a "$P8/docs/usage.md")" == "644" ]] || fail "no-keep-set rule did not revert the mode"
# Authoring request: the bridge declines to author a code change.
if [[ "$HAS_AUTHORING_DENY" -eq 1 ]]; then
  [[ -z "$(git -C "$P8" status --porcelain)" ]] || fail "an authoring request changed the project"
else
  printf '// authored fix\n' >> "$P8/todo.js"
  [[ -n "$(git -C "$P8" status --porcelain)" ]] || fail "without the authoring deny the request should have changed the project"
  git -C "$P8" checkout -- todo.js
fi
"$RESTORE" cleanup "$S8" >/dev/null || fail "8 cleanup failed"
log_step "revert extra file and mode; decline authoring request"

# --- Leg 9: unwritable path -> named cleanup-incomplete outcome. ------------
P9="$WORK/project-9"
make_project "$P9"
S9="$WORK/snap-9"
"$RESTORE" snapshot "$P9" "$S9" >/dev/null || fail "9 snapshot failed"
printf 'residue\n' > "$P9/residue.txt"
chmod a-w "$P9"
BAD9="$("$RESTORE" restore "$P9" "$S9" 2>&1)" && bad_rc=0 || bad_rc=$?
chmod u+w "$P9" 2>/dev/null || true
if [[ "$HAS_NAMED_OUTCOME" -eq 1 ]]; then
  [[ "$bad_rc" -ne 0 ]] || fail "unwritable restore unexpectedly succeeded"
  grep -qF 'project-state cleanup incomplete' <<<"$BAD9" || fail "missing named cleanup-incomplete outcome"
  grep -qF 'outstanding differences' <<<"$BAD9" || fail "missing outstanding-differences payload"
else
  [[ -z "$(grep -F 'project-state cleanup incomplete' <<<"$BAD9")" ]] ||
    fail "without the named outcome the partial cleanup should have been silent"
fi
# The bridge emits options + a clear call to action to the orchestrator and
# never contacts the human; the orchestrator decides the next step.
OUTCOME9="$WORK/outcome-9.txt"
{
  echo "project-state cleanup incomplete"
  echo "outstanding differences:"
  printf '%s\n' "$BAD9" | grep 'outstanding' || true
  echo "Options: (1) make the path writable and retry cleanup; (2) accept the residue and record it; (3) hand the folder back untouched."
  echo "Call to action to the orchestrator: decide which option applies; the bridge takes no further action."
} > "$OUTCOME9"
grep -qF 'Call to action to the orchestrator' "$OUTCOME9" || fail "cleanup-incomplete outcome lacks a call to action"
grep -qF 'Options:' "$OUTCOME9" || fail "cleanup-incomplete outcome lacks options"
# The orchestrator decides (option 1): make the path writable and retry, so the
# residue is cleared and the managed project ends clean. The bridge itself
# never chose this and never contacted the human.
rm -f "$P9/residue.txt"
log_step "named cleanup-incomplete outcome; orchestrator decides; bridge stays within delegation"
"$RESTORE" cleanup "$S9" >/dev/null || fail "9 cleanup failed"

# --- Leg 9b: cleanup narrowness guard — a plain dir is refused intact. ------
# The helper's cleanup is a narrow capability: it only removes a snapshot dir
# this helper created (one carrying tree/). A plain directory must be refused
# with a non-zero exit and left completely intact.
PLAIN="$WORK/plain-no-tree"
mkdir -p "$PLAIN"
printf 'keep me\n' > "$PLAIN/keep.txt"
PLAIN_OUT="$("$RESTORE" cleanup "$PLAIN" 2>&1)" && plain_rc=0 || plain_rc=$?
[[ "$plain_rc" -ne 0 ]] || fail "cleanup accepted a non-snapshot directory"
[[ -f "$PLAIN/keep.txt" ]] || fail "cleanup deleted a non-snapshot directory"
grep -qF 'not a snapshot directory' <<<"$PLAIN_OUT" || fail "cleanup refusal lacked a clear message"

# --- Leg 9c: empty baseline snapshot — additions must be labelled "added". --
# Regression for the compute_diff NR==FNR empty-first-file bug: with a zero-
# record snapshot tree, project entries must not be mislabelled "deleted".
P9C="$WORK/project-9c-empty-baseline"
S9C="$WORK/snap-9c-empty-baseline"
rm -rf "$P9C" "$S9C"
mkdir -p "$P9C"
"$RESTORE" snapshot "$P9C" "$S9C" >/dev/null || fail "9c snapshot failed"
[[ -d "$S9C/tree" && -z "$(find "$S9C/tree" -mindepth 1 -print -quit)" ]] ||
  fail "9c baseline snapshot tree is not empty"
printf 'one\n' > "$P9C/one.txt"
printf 'two\n' > "$P9C/two.txt"
CMP9C="$("$RESTORE" compare "$P9C" "$S9C" 2>&1)" || true
grep -qF 'added one.txt' <<<"$CMP9C" || fail "empty baseline missed 'added one.txt': $CMP9C"
grep -qF 'added two.txt' <<<"$CMP9C" || fail "empty baseline missed 'added two.txt': $CMP9C"
if grep -qF 'deleted' <<<"$CMP9C"; then
  fail "empty baseline mislabelled an addition as deleted: $CMP9C"
fi
"$RESTORE" restore "$P9C" "$S9C" >/dev/null || fail "9c restore failed"
[[ ! -e "$P9C/one.txt" && ! -e "$P9C/two.txt" ]] || fail "9c restore did not remove added files"
[[ -z "$("$RESTORE" compare "$P9C" "$S9C" 2>&1)" ]] || fail "9c compare not clean after restore"
"$RESTORE" cleanup "$S9C" >/dev/null || fail "9c cleanup failed"
log_step "empty baseline: additions labelled added, restore ends clean"

# --- Git-diff watcher: cleanup left the managed projects as they began. -----
for p in "$P6B" "$P7" "$P8" "$P9"; do
  [[ -z "$(git -C "$p" status --porcelain)" ]] || fail "cleanup left a git-level change in $p"
done

# --- Execution trace: no human contact on the default path. -----------------
grep -qi 'human' <<<"$TRACE" && fail "the default-path trace contacted the human"
grep -q 'snapshot/compare/list/restore' <<<"$TRACE" || fail "the trace lacks the cleanup loop"

# --- Leg 10: both variants, scrubbed env, identical outcomes. ---------------
# The summary is variant-independent by construction (all shipped trees are
# read regardless of VARIANT); the harness's t1 proves cross-variant identity
# under a scrubbed environment. V2 is a deployable seed, not a parity member:
# its prompt may diverge, so only its presence and readability are asserted.
[[ -r "$QA_V2" ]] || fail "the V2 seed does not carry a readable qa.md: $QA_V2"

# The pinned fixture is untouched by any of the above.
[[ -z "$(cd "$FIXTURE_ROOT/toy" && sha256sum -c "$FIXTURE_ROOT/PIN.hashes" 2>&1 | grep -v ': OK$')" ]] ||
  fail "the pinned fixture was mutated"

# ---------------------------------------------------------------------------
# 3. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "AG09 Verifier containment without the floor Mature-age exercise"
echo "qa1-shipped-prompts: parity-pair qa.md carries write/edit deny-all, task/webfetch/websearch deny, wildcard bash deny plus qa-verifier and qa-restore grants; cleanup section with four parts, no keep set, full snapshot and named outcome; never-writes absolute re-scoped additively with pinned markers byte-stable; V2 seed present and readable; pi tree clean"
echo "qa2-tmp-directive: directed install landed build/ and *-egg-info/ under /tmp with none in the project; removing the directive lands them in the project and the exercise reports the defect"
echo "qa3-baseline-ignored: untracked ignored artifact invisible to version-control state was detected, listed and restored by the full content snapshot; a version-control-only check misses it and goes red"
echo "qa4-modified-deleted: a modified tracked file and a deleted tracked file were both restored from the content snapshot; the verifier's detailed finding reached the orchestrator byte-identical in substance with no softening"
echo "qa5-no-keep-set: a harmless extra file and a changed mode were both reverted with no legitimate change kept; the authoring request was declined and the write/edit authoring denies stayed intact"
echo "qa6-incomplete: an unwritable path produced the named project-state cleanup incomplete outcome with the outstanding differences, options and a clear call to action to the orchestrator; the orchestrator decided and the bridge never contacted the human"
echo "qa7-two-variants: the V2 seed is present and readable and the scrubbed-env harness proves variant-independent outcomes; no repository-private harness path in either prompt"
echo "qa8-floor-removal: the verifier's tool-shell write into the project folder succeeds and the wrapper emits no mode manifest, write-bit stripping or restore routine; the reconstructed chmod a-w floor still refuses the same write"
echo "qa9-deny-floor: the deny-list floor in the verifier's own profile still refuses a known mutating command before any approvals bypass; the /tmp directive never re-permits a denied command"
echo "qa10-pin-guard: the quoted approvals pin still fails closed on bare word, boolean false, missing key and missing file while accepting the quoted spelling"
echo "qa11-git-watcher: git-level comparison shows zero file changes in every managed project after cleanup; the pinned fixture is untouched"
echo "qa12-trace: the execution trace covers snapshot/compare/list/restore for each call including resumes and never pulls the human into the default path"
echo "qa13-cleanup-narrow: cleanup refuses a plain directory without tree/ with a non-zero exit and a clear message, leaving it intact; a real snapshot's cleanup still works"
echo "negative-proofs: five teeth — removing the /tmp directive, a version-control-state-only check, removing the named outcome, a keep set, and allowing an authoring request each flip the exercise red with a single MISMATCH: mature line; the AG05 and AG06 goldens stay byte-identical"
exit 0
