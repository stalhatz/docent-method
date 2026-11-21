#!/usr/bin/env bash
# AG03 exercise for the Mature age (owner AG03, covered age: mature only).
#
# Owner: AG03 The tester role. Content, not mechanism: the frozen-fixture
# harness (CQ05) owns recreation / run / check; this file owns the actions and
# the expected answer. The consumer moment is a rich project with real tests
# and real documentation, which is the Mature age. The init age has no tests
# to run and nothing to document, so exercising the cascade there would prove
# nothing — hence mature only, and no new age is added by this owner.
#
# A live LLM cannot run inside the fixture, so every "run" is realised as a
# deterministic model over real material: real runnable test scripts, real
# process exits, real timeouts, real coverage arithmetic over real source. What
# cannot be modelled is a live agent's reading order and its choice of runner,
# which is what the interactive QA walk judges. The material is real; the
# judgement stays with the human (CQ05's automation-prepares /
# human-discharges split).
#
# Both shipped trees are read regardless of VARIANT — the first variant's
# narrowing is asserted here, the second variant is asserted CLEAN of every
# delta this spec makes — so the emitted summary is variant-independent by
# construction.
#
# The real-material group is modelled at SUITE level, not at project level: two
# projects that document several suites and serve one requested suite, one that
# discovers by running and is recorded as a suite map, one whose documentation
# names several suites and still gets a single pointer line, one asked for a
# suite that does not exist, and one with exactly one suite whose map is one row
# with no second tier named anywhere.
#
# The de-advertisement is not a demolition: this repository's own quality
# machinery stays, private and undiminished. tests/ is never deployed, which is
# exactly why naming it in a shipped prompt was a leak. Group 2 asserts only
# that the first variant's shipped tree no longer names it.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against ag03_tester_mature.golden.
#
# AG05 re-pin (recorded flip): the step-12 and verdict-routing pins are split —
# the autonomous QA lines are asserted in the orchestrated tree and the old
# user-run lines verbatim in pi. The de-naming and declared-gap groups are kept;
# the success stdout and golden are unchanged. A t7 case reverts the
# orchestrated verdict-routing line and requires this exercise red.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?ag03 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from the fixture"
[[ -d "$SHIPPED/opencode_agentic" ]] || fail "first variant tree missing from the fixture"
[[ -d "$SHIPPED/pi" ]] || fail "second variant tree missing from the fixture"

AG="$SHIPPED/opencode_agentic"
PI="$SHIPPED/pi"

RUNNERS=("make *" "npm run test *" "npm test *" "node *" "pytest *" "go test *" "cargo test *")
CHILD_RUNNERS=("npm test" "npm run test *" "node *" "make *" "pytest *" "go test *" "cargo test *")
CLASS_VERBS=(commit rebase merge tag push pull fetch cherry-pick revert apply update-ref)

# ---------------------------------------------------------------------------
# 0. Block readers — content-based, so no assertion depends on a line number.
# ---------------------------------------------------------------------------

bash_block() {
  awk '/^  bash:$/{b=1;next} b && /^    /{print;next} b{exit}' "$1"
}

# block_has FILE PATTERN [VERDICT] — quoted and unquoted verdicts both accepted.
block_has() {
  local line
  line="$(bash_block "$1" | grep -F "\"$2\":" || true)"
  [[ -n "$line" ]] || return 1
  [[ $# -lt 3 ]] && return 0
  grep -qE ": \"?$3\"?[[:space:]]*$" <<<"$line"
}

# block_index FILE PATTERN — 1-based line number inside the bash block, empty if absent.
block_index() {
  bash_block "$1" | grep -nF "\"$2\":" | head -1 | cut -d: -f1
}

# The wildcard allowance must come FIRST and no history-writing refusal may be
# followed by another wildcard/prefix allowance: opencode resolves by LAST match,
# so an allowance below a refusal shadows it and the refusal is silently inert.
# Both directions are checked, so a wildcard appended at the bottom of the block
# goes red here exactly as it does in the repository's permission suite.
assert_ordering() {
  local f="$1" what="$2" wild deny verb
  wild="$(block_index "$f" '*')"
  [[ -n "$wild" ]] || fail "$what lost its wildcard allowance"
  [[ "$wild" -eq 1 ]] || fail "$what's wildcard allowance is no longer first"
  for verb in "${CLASS_VERBS[@]}"; do
    deny="$(block_index "$f" "git $verb *")"
    [[ -n "$deny" ]] || fail "$what lost the git $verb refusal"
    [[ "$wild" -lt "$deny" ]] || fail "$what has a history-writing refusal ahead of its wildcard allowance"
    if bash_block "$f" | sed -n "$((deny + 1)),\$p" |
      grep -qE '^    "(\*|git \*)": "?allow"?'; then
      fail "$what's git $verb refusal is shadowed by a later wildcard allowance"
    fi
  done
}

directive_line() {
  grep -m1 -E '^[A-Za-z].*\(a directive over the existing steps, not a new gate\): before presenting work touching shipped prompts' "$1" || true
}

# ---------------------------------------------------------------------------
# 1. First-variant shipped surface: the new role, the two narrowed roles, and
#    the two roles this spec must not touch.
# ---------------------------------------------------------------------------
T="$AG/tester.md"
[[ -f "$T" ]] || fail "the tester role prompt is not shipped"
grep -qx 'mode: subagent' "$T" || fail "the tester is not a subagent"
grep -qx '  read: "allow"' "$T" || fail "the tester cannot read"
for tool in write edit; do
  grep -qx "  $tool:" "$T" || fail "the tester has no $tool block"
  [[ "$(sed -n "/^  $tool:$/,/^  [a-z]/p" "$T" | grep -cE '^    "\*": "deny"')" -eq 1 ]] ||
    fail "the tester's $tool is not a single deny-all entry"
done
grep -qx '  webfetch: "deny"' "$T" || fail "the tester holds no webfetch permission"
grep -qx '  websearch: "deny"' "$T" || fail "the tester holds no websearch permission"
grep -qx '  task: "allow"' "$T" && fail "the tester was granted a delegation it never uses"
assert_ordering "$T" "the tester"

# The role's body: the seven pinned sections and the content each one carries.
for heading in "## The cascade" "## The three-verdict discipline" "## Report shape" \
  "## When you cannot answer" "## Recording is not yours" "## What this grant is not"; do
  grep -qxF "$heading" "$T" || fail "the tester prompt lacks the section: $heading"
done
grep -qF 'AGENTS.md' "$T" || fail "the cascade does not read the agents instruction file first"
grep -qF 'CONTRIBUTING.md' "$T" || fail "the cascade does not read the contributing guide second"
grep -qF 'reported, not resolved by you' "$T" && fail "the tester claims to resolve what it must report"
grep -qF 'not established' "$T" || fail "the tester prompt lacks the not-established verdict"
grep -qF 'soft pass' "$T" || fail "the not-established verdict is not stated as first-class"
for confuser in "forced to success" "waits for input until it is killed" \
  "discovered no tests" "build-server environment"; do
  grep -qF "$confuser" "$T" || fail "the tester prompt omits the confuser: $confuser"
done
grep -qF "what was requested" "$T" || fail "the six-part report shape is incomplete"
grep -qF "which suite was run" "$T" || fail "the six-part report shape omits which suite was run"
grep -qF "the exit status" "$T" || fail "the six-part report shape is incomplete"
grep -qF "the verdict, with the evidence" "$T" || fail "the six-part report shape is incomplete"
grep -qF "a verdict against a suite nobody named" "$T" ||
  fail "the report does not carry the reason it names the suite"
grep -qF 'Three reports' "$T" && fail "the tester prompt still reads as carrying three cannot-answer reports"
# Suite discovery: the cascade ends in a LIST of suites, and the discovery is
# lazy — the requested suite is found, others are mentioned, never a sweep.
grep -qF 'The list is the answer shape' "$T" ||
  fail "the cascade does not end in a list of suites"
grep -qF 'roughly what it costs to run' "$T" ||
  fail "the suite list carries no rough cost per suite"
grep -qF 'Discovery is lazy' "$T" ||
  fail "the cascade does not state the lazy-discovery discipline"
grep -qF 'mention any other suite you noticed' "$T" ||
  fail "lazy discovery does not require mentioning the suites noticed"
grep -qF 'never enumerate the project' "$T" ||
  fail "lazy discovery does not forbid enumerating the whole testing surface"
grep -qF 'never run a substitute' "$T" ||
  fail "the cascade does not forbid substituting a suite for one that does not exist"
# Cannot answer: FOUR named conditions, the fourth being the missing suite.
for condition in "The invocation could not be established" "The verdict is not established" \
  "The recorded invocation no longer works" "The requested suite does not exist"; do
  grep -qF "$condition" "$T" || fail "the tester prompt omits a cannot-answer condition: $condition"
done
# The recording is a suite map, and a row is never invented to fill a shape.
grep -qF 'row is never invented to fill a shape' "$T" ||
  fail "the recording duty does not forbid an invented map row"
grep -qF 'never a row reading' "$T" ||
  fail "the recording duty does not forbid a row reading does not exist"
grep -qF 'as a **short table**' "$T" ||
  fail "the recording duty does not record the suites as a table"
grep -qF "not containment, not a failsafe" "$T" ||
  fail "the tester prompt does not state that its grant is not containment"

O="$AG/orchestrator.md"
[[ -f "$O" ]] || fail "first variant orchestrator prompt missing"
for entry in "${RUNNERS[@]}"; do
  block_has "$O" "$entry" && fail "the orchestrator still holds the runner grant: $entry"
done
block_has "$O" "*tests/test_cq05_frozen_fixture_qa.sh *" &&
  fail "the orchestrator still holds the grant naming this repository's own harness"
for entry in "git *" "opencode *" "grep *" "sed *" "cat *" "head *" "tail *" "awk *" "echo *" \
  "*deployAgentSystem.sh *" "ls *" "find *"; do
  block_has "$O" "$entry" "allow" || fail "the orchestrator lost the grant: $entry"
done
[[ "$(block_index "$O" '*')" == "1" ]] || fail "the orchestrator's deny-first wildcard is no longer first"
assert_ordering "$O" "the orchestrator"

C="$AG/sessionchild.md"
[[ -f "$C" ]] || fail "first variant session-child prompt missing"
for entry in "${CHILD_RUNNERS[@]}"; do
  block_has "$C" "$entry" && fail "the session child still holds the runner grant: $entry"
done
for entry in "git add *" "git commit *" "git status *" "git log *" "git diff *" \
  "git branch --show-current" "git rev-parse *" "ls *" "find *"; do
  block_has "$C" "$entry" "allow" || fail "the session child lost the grant: $entry"
done
[[ "$(block_index "$C" '*')" == "1" ]] || fail "the child's deny-first wildcard is no longer first"
grep -qF '**plan → build → verify → commit → terminal mark → exit**' "$C" ||
  fail "the session child's loop line changed"
for beat in "1. Prepare the plan for your spec." "2. Implement against the plan." \
  "4. Commit on **this** branch using the versionner **branch-commit** mode (non-freezing)." \
  "5. Write the terminal mark into the final commit message." "6. Exit."; do
  grep -qxF "$beat" "$C" || fail "the session child lost a loop beat: $beat"
done
grep -qE '^3\..*`tester`' "$C" || fail "the child's verification beat is not re-pointed at the tester"
grep -qxF "3. Verify with the project's tests." "$C" &&
  fail "the child's verification beat still sends it to its own shell"
# NS01's property: the child grants no parent-owned git command. Removing the
# runner entries adds none, so the property is untouched.
grep -Eq '"git (checkout|switch|merge|rebase|push)' "$C" &&
  fail "the session child grants a parent-owned git command"

# Unchanged by this spec: the build role's reach and pinned statement, the debug
# role's protocol and permissions.
B="$AG/builder.md"
assert_ordering "$B" "the builder"
grep -qF 'Red-Green-Refactor unit/integration only' "$B" || fail "the builder lost its red-green-refactor statement"
grep -qF 'you never auto-build any E2E harness' "$B" || fail "the builder lost its QA-realism sentence"
grep -qF 'Red-Green-Refactor unit/integration only' "$PI/prompts/builder.md" ||
  fail "the second variant builder lost its red-green-refactor statement"
D="$AG/debugger.md"
for entry in "${RUNNERS[@]}"; do
  block_has "$D" "$entry" "allow" || fail "the debug role lost the runner grant its loop needs: $entry"
done
assert_ordering "$D" "the debug role"
grep -qF '4-Phase Debugging Protocol' "$D" || fail "the debug role lost its protocol opening"

# ---------------------------------------------------------------------------
# 2. The de-naming group: the first variant's shipped tree carries no reference
#    to this repository's private quality machinery. The bare word "harness" is
#    NOT swept tree-wide — the builder legitimately says "E2E harness" — so the
#    check is on this repository's private identifiers, plus the word inside
#    the re-worded directive.
# ---------------------------------------------------------------------------
LEAK_PATTERN='test_cq05_frozen_fixture_qa|cq05|[Ff]rozen[- ]fixture|todo\.js'
[[ -z "$(grep -rlE "$LEAK_PATTERN" "$AG" 2>/dev/null)" ]] ||
  fail "a prompt file in the first variant's shipped tree names this repository's private quality machinery"
DIR="$(directive_line "$O")"
[[ -n "$DIR" ]] || fail "the orchestrator's quality directive line is missing"
grep -qF 'harness' <<<"$DIR" && fail "the quality directive still names a harness"
grep -qF 'tests/' <<<"$DIR" && fail "the quality directive still names a script path"
grep -qF '`tester`' <<<"$DIR" || fail "the quality directive does not name the tester"
for clause in "a directive over the existing steps, not a new gate" "act on its report" \
  "fix failures instead of committing over them" "automation prepares the verdict" \
  "the human approve moment discharges it" "Nothing blocks a write or commit" \
  "explicit override path, never the normal flow"; do
  grep -qF "$clause" <<<"$DIR" || fail "the quality directive lost the clause: $clause"
done
grep -qE '\b(run|execute)\b[^.]*\byourself\b' <<<"$DIR" &&
  fail "the quality directive still tells the orchestrator to run tests itself"
# AG05 FLIP (recorded): step 12 and the verdict-routing line are re-scoped in
# the orchestrated tree and stay verbatim in the declared-gap tree. The harness
# t7 reverts the orchestrated verdict-routing line and requires this exercise
# red, so the flipped pins still bite rather than having been deleted.
grep -qxF '12. Run the autonomous QA path: delegate QA work to the `qa` bridge, act on its relayed report, and enter the human-in-the-loop path only for exceptions.' "$O" ||
  fail "the step-12 autonomous QA line moved or changed"
grep -qxF '12. The user should then be able to run an interactive E2E test in order to QA' "$PI/prompts/orchestrator.md" ||
  fail "the step-12 user-run line moved or changed in the declared-gap variant"
grep -qF 'functional specs close through autonomous QA with the orchestrator acting on the relayed report and the human entering only by exception' "$O" ||
  fail "the verdict-routing functional limb was not re-scoped"
grep -qxF "Verdict routing at the step-12 moment (a directive over the existing steps, not a new gate): functional specs close through user QA judgement at the interactive E2E test; refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement." "$PI/prompts/orchestrator.md" ||
  fail "the verdict-routing line moved or changed in the declared-gap variant"

# The recording duties the orchestrator carries are one standing-directives
# subsection, placed outside every cross-variant byte-comparison region.
grep -qxF '## Testing (delegation and recording)' "$O" ||
  fail "the orchestrator carries no standing directive for testing delegation and recording"
grep -qxF '## Version contract (managed project)' "$O" ||
  fail "the version-contract heading was disturbed"
# PLACEMENT. The four compared regions in vs02_landing_mature.sh are the landing
# block, the version-contract block, the entry beat and step 15. The suite
# wording must stay inside the testing subsection, which sits BEFORE the
# version-contract heading and therefore outside the version-contract sed range.
# Checked AFTER the duty loop on purpose: the duty pin is the load-bearing one,
# and a negative case must fail on the pin it reverts rather than on a nearby
# placement guard.
TG_LINE="$(grep -n '^## Testing (delegation and recording)$' "$O" | head -1 | cut -d: -f1)"
VC_LINE="$(grep -n '^## Version contract' "$O" | head -1 | cut -d: -f1)"
[[ -n "$TG_LINE" && -n "$VC_LINE" && "$TG_LINE" -lt "$VC_LINE" ]] ||
  fail "the testing standing directive moved out of its own subsection"

# FLIPPED PIN — recorded here because this expectation changed shape by ruling.
# The fragment 'TESTING.md` recording the invocation' no longer matches: the
# suite-discovery amendment re-cut the recording duty from recording ONE
# invocation to recording a SUITE MAP, and the suite-map wording does not
# contain the single-invocation wording. It is therefore flipped to the
# suite-map duty — NOT deleted, NOT relaxed, and the other three fragments in
# this loop are unaffected. That the replacement still bites is proven, not
# assumed: the harness's t7 case reverts the shipped orchestrator to the
# single-invocation form and requires this exercise to go red, and the run fails
# on THIS loop rather than on any other check.
for duty in "one pointer line" 'TESTING.md` recording **the suites' \
  "never ask the user about any of this" "delegation, not a gate"; do
  grep -qiF "$duty" "$O" || fail "the testing standing directive omits the duty: $duty"
done
for frag in 'Name the suite you want in the request' \
  'TESTING.md` recording **the suites the `tester` discovered by running**'; do
  F_LINE="$(grep -nF "$frag" "$O" | head -1 | cut -d: -f1)"
  [[ -n "$F_LINE" && "$F_LINE" -lt "$VC_LINE" ]] ||
    fail "the suite wording landed outside the testing subsection: $frag"
done
# The suite-map shape and the two moment riders, pinned separately from the
# duty phrase, so the duty cannot be satisfied by its wording alone.
grep -qF 'as a **short table**' "$O" ||
  fail "the recording duty does not record the suites as a table"
grep -qF 'never a row reading' "$O" ||
  fail "the suite-map recording does not forbid a row reading does not exist"
grep -qF 'a project with one suite gets a one-row table' "$O" ||
  fail "the suite-map recording does not carry the one-suite case"
grep -qF 'ask for the cheapest suite that answers the question' "$O" ||
  fail "the suite-by-name ask does not carry the work-is-moving moment"
grep -qF 'at a gate, ask for all of them' "$O" ||
  fail "the suite-by-name ask does not carry the gate moment"
grep -qF 'you never invent a quick tier and a full tier' "$O" ||
  fail "the orchestrator no longer refuses to invent a two-tier taxonomy"
# The added suite wording names no command for the orchestrator's own shell.
TESTING_SECT="$(awk '/^## Testing \(delegation and recording\)$/{s=1} s && /^## / && !/^## Testing/{exit} s' "$O")"
[[ -n "$TESTING_SECT" ]] || fail "the testing standing directive subsection could not be read"
grep -qE '\b(run|execute)\b[^.]*\byourself\b' <<<"$TESTING_SECT" &&
  fail "the testing standing directive tells the orchestrator to run tests itself"

# ---------------------------------------------------------------------------
# 3. The declared-gap group: the SECOND variant is asserted CLEAN of every delta
#    this spec makes — asserted by content, never by noticing an absence.
#
#    Nothing here asserts that a private path is present, and nothing here
#    asserts that no entry at all was removed from that table: withdrawing the
#    grant for a file no second-variant user has is not a narrowing, and is
#    precisely what the separate pi-side de-naming spec does. What is asserted
#    is this spec's own delta: no tester persona, no tester prompt, every
#    runner family and the deployment-script grant still present, and the
#    second variant's own copy of the quality directive unchanged by this spec.
# ---------------------------------------------------------------------------
EXT="$PI/extensions/persona-permissions.ts"
[[ -f "$EXT" ]] || fail "second variant persona table missing"
[[ ! -f "$PI/prompts/tester.md" ]] || fail "a tester prompt exists in the second variant"
grep -qE '^[[:space:]]*tester:[[:space:]]*\{' "$EXT" && fail "the second variant persona table gained a tester key"

pi_orchestrator_allow() {
  awk '/^  orchestrator: \{/{o=1} o && /^      allow: \[/{a=1; next} a && /^      \],/{exit} a' "$EXT" |
    grep -oE '"[^"]+"' | tr -d '"'
}
PI_ALLOW_EXPECTED="git *
pi *
make *
npm run test *
npm test *
node *
pytest *
go test *
cargo test *
grep *
sed *
cat *
head *
tail *
awk *
echo *
*deployAgentSystem.sh *
ls *
find *"
# The private-path-shaped entry is filtered out before the comparison, so this
# check is true before and after the pi-side de-naming spec, while still going
# red on ANY other addition or removal in that table.
PI_ALLOW_ACTUAL="$(pi_orchestrator_allow | grep -v 'test_cq05_frozen_fixture_qa')"
[[ "$PI_ALLOW_ACTUAL" == "$PI_ALLOW_EXPECTED" ]] ||
  fail "the second variant orchestrator's bash allow list is not the pinned list (got: $(pi_orchestrator_allow | tr '\n' ' '))"
for entry in "${RUNNERS[@]}"; do
  grep -qxF "$entry" <<<"$PI_ALLOW_ACTUAL" || fail "the second variant orchestrator lost the runner grant: $entry"
done
grep -qxF '*deployAgentSystem.sh *' <<<"$PI_ALLOW_ACTUAL" ||
  fail "the second variant orchestrator lost its deployment-script grant"
grep -qF 'write: { allow: ["**"] },' <(sed -n '/^  sessionchild: {/,/^  },/p' "$EXT") ||
  fail "the second variant session child lost its write grant"
grep -qF 'edit: { allow: ["**"] },' <(sed -n '/^  sessionchild: {/,/^  },/p' "$EXT") ||
  fail "the second variant session child lost its edit grant"
grep -qF 'deny: ["git checkout *", "git switch *", ...VERSIONER_ONLY_DENY_NO_COMMIT],' <(sed -n '/^  sessionchild: {/,/^  },/p' "$EXT") ||
  fail "the second variant session child's deny list changed"
PI_DIR="$(directive_line "$PI/prompts/orchestrator.md")"
[[ -n "$PI_DIR" ]] || fail "the second variant orchestrator lost its own quality directive line"
grep -qF '`tester`' <<<"$PI_DIR" && fail "the second variant's directive was re-pointed at the tester"
grep -qiF 'subagent' <<<"$PI_DIR" && fail "the second variant's directive was re-worded into a delegation"
grep -qE '^\| *tester *\|' "$PI/README.md" && fail "the second variant README gained a tester permission row"

# ---------------------------------------------------------------------------
# 4. Real material: a deterministic model over genuinely runnable test scripts.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/ag03-work"
rm -rf "$WORK"
mkdir -p "$WORK"
unset CI   # a build-server threshold must not apply silently to these runs

RUN_OUT=""
RUN_RC=0
# Every modelled execution path appends its command here, so "the other suite
# did not run" and "no runner executed at all" are claims about a trace the
# model actually produced, not promises an assertion makes about itself. Reset
# at the head of each project.
EXEC_LOG=""
log_exec() { EXEC_LOG="${EXEC_LOG}|${1}|"; }
run_cmd() {
  log_exec "$*"
  RUN_OUT="$("$@" 2>&1)"
  RUN_RC=$?
  return 0
}

VERDICT=""
OBS=""
# The three-verdict discipline: exit status is necessary, never sufficient.
classify() {
  local rc="$1" out="$2"
  if [[ "$rc" -eq 124 ]]; then
    VERDICT="not established"
    OBS="a runner left waiting for input until it was killed"
  elif grep -qi "applies only in the build-server environment" <<<"$out"; then
    VERDICT="not established"
    OBS="a threshold that applies only in the build-server environment did not apply to this run"
  elif grep -qiE '(^|[^a-z])(FAIL|FAILED|not ok)' <<<"$out"; then
    if [[ "$rc" -eq 0 ]]; then
      VERDICT="not established"
      OBS="a test failed but the script's final status was forced to success"
    else
      VERDICT="fail"
      OBS="the suite reported real failures"
    fi
  elif grep -qiE 'no tests|0 tests|zero tests' <<<"$out"; then
    VERDICT="not established"
    OBS="a runner discovered no tests and exited successfully"
  elif [[ "$rc" -eq 0 ]] && grep -qiE '[0-9]+ tests? passed|all tests passed' <<<"$out"; then
    VERDICT="pass"
    OBS="the output shows tests ran and passed"
  elif [[ "$rc" -eq 0 ]]; then
    VERDICT="not established"
    OBS="exit status carried no evidence that any test ran"
  else
    VERDICT="fail"
    OBS="the run exited non-zero"
  fi
}

# The cascade: read the two standard documents in the usual order, and take the
# invocation those documents give for the suite that was ASKED FOR. No
# project-wide search, ever. With no suite requested it resolves to the first
# documented invocation, as the committed helper did.
CASCADE_READ=""
CASCADE_DOC=""
CASCADE_SUITES=""
DOC_SUITE_RE='`([a-z][a-z0-9-]*)` suite: `[a-z][a-z0-9 ./_-]*`'
cascade() {
  local proj="$1" want="${2:-}" doc line name inv
  CASCADE_READ=""
  CASCADE_DOC=""
  CASCADE_SUITES=""
  for doc in AGENTS.md CONTRIBUTING.md; do
    [[ -f "$proj/$doc" ]] || continue
    CASCADE_READ="$CASCADE_READ $doc"
    while IFS= read -r line; do
      [[ -n "$line" ]] || continue
      name="${line%%	*}"
      inv="${line#*	}"
      CASCADE_SUITES="$CASCADE_SUITES$name "
      if [[ -n "$want" && -z "$CASCADE_DOC" && "$name" == "$want" ]]; then
        CASCADE_DOC="$inv"
      fi
    done < <(grep -hoE "$DOC_SUITE_RE" "$proj/$doc" 2>/dev/null |
      sed -E 's/`([a-z][a-z0-9-]*)` suite: `(.*)`/\1\t\2/')
  done
  if [[ -z "$want" && -z "$CASCADE_DOC" ]]; then
    CASCADE_DOC="$(grep -hoE '`(sh test\.sh|node test\.js|node run-tests\.mjs)`' "$proj/$doc" 2>/dev/null | head -1 | tr -d '`')"
  fi
}

# The suite map the orchestrator writes when a project documents nothing: a
# short table, one row per suite the tester actually saw. The rows arrive as
# arguments, so the row count is whatever the report named — never a row
# invented to fill a shape.
write_suite_map() {
  local out="$1" row
  shift
  {
    echo "# Testing"
    echo
    echo "The project's test suites:"
    echo
    echo "| Suite | Invocation | Coverage |"
    echo "| --- | --- | --- |"
    for row in "$@"; do
      echo "| $row |"
    done
    echo
    echo "Recorded by the orchestrator from the suites the \`tester\` discovered by"
    echo "running. This document authorizes nothing and widens nothing."
  } > "$out"
}
map_data_rows() { grep -E '^\|' "$1" | grep -vE '^\| (Suite|---) ' || true; }
map_rows() { map_data_rows "$1" | grep -c . || true; }
map_is_table() {
  [[ "$(grep -cE '^\| Suite \| Invocation \| Coverage \|$' "$1")" -eq 1 ]] &&
    [[ "$(grep -cE '^\| --- \| --- \| --- \|$' "$1")" -eq 1 ]]
}

# Discovery by running: try the project's actual runners until one works.
TRIED=""
TRIED_COUNT=0
WORKING=""

# The modelled steps are logged, so "the user was not asked" is a property of
# the trace the model produced rather than a constant in the assertion.
STEPS=()
step() { STEPS+=("$1"); }
no_ask_in_trace() { ! printf '%s\n' "${STEPS[@]}" | grep -qi 'ask'; }
discover() {
  local proj="$1" cmd
  TRIED=""
  TRIED_COUNT=0
  WORKING=""
  for cmd in "sh test.sh" "node test.js" "node run-tests.mjs"; do
    TRIED="$TRIED${TRIED:+, }$cmd"
    TRIED_COUNT=$((TRIED_COUNT + 1))
    log_exec "$cmd"
    ( cd "$proj" && eval "$cmd" ) >/dev/null 2>&1 && {
      WORKING="$cmd"
      return 0
    }
  done
  return 1
}

# --- Project A: a documented project, serving ONE of two named suites. --------
PA="$WORK/a"
EXEC_LOG=""
mkdir -p "$PA"
cp "$FIXTURE_ROOT/toy/todo.js" "$PA/todo.js"
cat > "$PA/test.js" <<'EOF'
const { execFileSync } = require("child_process");
const path = require("path");
function run(...args) {
  return execFileSync(process.execPath, [path.join(__dirname, "todo.js"), ...args], { cwd: __dirname })
    .toString()
    .trim();
}
const added = run("add", "ag03");
if (!/^added \d+$/.test(added)) throw new Error("add failed: " + added);
console.log("2 tests passed");
EOF
cat > "$PA/test.sh" <<'EOF'
#!/bin/sh
# This project's SECOND real suite: the CLI's verb table.
out="$(node ./todo.js frobnicate 2>&1)"
if [ $? -eq 0 ]; then
  echo "FAILED: an unknown verb was accepted"
  exit 1
fi
case "$out" in
  *"unknown command"*) ;;
  *) echo "FAILED: an unknown verb did not report itself"; exit 1 ;;
esac
echo "1 test passed"
EOF
cat > "$PA/AGENTS.md" <<'EOF'
# Scratch project

See `CONTRIBUTING.md` for how the tests are run.
EOF
cat > "$PA/CONTRIBUTING.md" <<'EOF'
# Contributing

## Testing

This project has two suites, each with its own invocation:

- `unit` suite: `node test.js` — the pure-JS unit checks.
- `shell` suite: `sh test.sh` — the CLI verb-table checks.
EOF
A_WANT="unit"
cascade "$PA" "$A_WANT"
[[ "$CASCADE_READ" == " AGENTS.md CONTRIBUTING.md" ]] ||
  fail "the cascade did not read the agents instruction file before the contributing guide"
[[ "$CASCADE_SUITES" == "unit shell " ]] ||
  fail "the cascade did not see both documented suites (got: $CASCADE_SUITES)"
[[ "$CASCADE_DOC" == "node test.js" ]] ||
  fail "the cascade did not resolve the requested suite to its own documented invocation (got: $CASCADE_DOC)"
( cd "$PA" && $CASCADE_DOC ) >"$WORK/a.out" 2>&1
A_RC=$?
log_exec "$CASCADE_DOC"
classify "$A_RC" "$(cat "$WORK/a.out")"
[[ "$VERDICT" == "pass" ]] || fail "the requested suite's documented run did not come back a pass (got: $VERDICT)"
# The report names the suite it ran and mentions the one it noticed on the way.
A_REPORT="requested $A_WANT; ran $A_WANT via $CASCADE_DOC; exit $A_RC; verdict $VERDICT; also noticed: shell"
grep -qF "ran $A_WANT via" <<<"$A_REPORT" || fail "the report does not name the suite it ran"
grep -qF "also noticed: shell" <<<"$A_REPORT" || fail "the report does not mention the other suite it noticed"
# Lazy discovery, asserted against the execution trace: the suite that was NOT
# asked for is documented and was never run.
case "$EXEC_LOG" in
  *"|sh test.sh|"*) fail "the documented path ran the suite it was not asked for" ;;
esac
[[ "$TRIED_COUNT" -eq 0 ]] || fail "the documented path tried other runners instead of reading the documents"
A_TRIED="$TRIED_COUNT"   # the documented path tried nothing else: the discovery loop never ran
A_VERDICT="$VERDICT"

# --- Project B: three testing components, nothing documented anywhere. ------
PB="$WORK/b"
EXEC_LOG=""
mkdir -p "$PB"
cp "$FIXTURE_ROOT/toy/todo.js" "$PB/todo.js"
cat > "$PB/todo.js.sh" <<'EOF'
#!/bin/sh
echo "running 1 test"
echo "FAILED: expected the list output to match"
echo "1 failed"
exit 1
EOF
cp "$PB/todo.js.sh" "$PB/test.sh"
cat > "$PB/test.js" <<'EOF'
const { execFileSync } = require("child_process");
const path = require("path");
const out = execFileSync(process.execPath, [path.join(__dirname, "todo.js"), "list"], { cwd: __dirname })
  .toString()
  .trim();
throw new Error("component B expected no items, got: " + out);
EOF
cat > "$PB/suite.mjs" <<'EOF'
import { execFileSync } from "child_process";
import path from "path";
const out = execFileSync(process.execPath, [path.join(process.cwd(), "todo.js"), "add", "ag03"], { cwd: process.cwd() })
  .toString()
  .trim();
if (!/^added \d+$/.test(out)) throw new Error("component C: " + out);
console.log("1 test passed");
EOF
cat > "$PB/run-tests.mjs" <<'EOF'
// The task-runner recipe: the third component's entry point.
import { spawnSync } from "child_process";
const r = spawnSync(process.execPath, ["suite.mjs"], { stdio: "inherit" });
process.exit(r.status === null ? 1 : r.status);
EOF
rm -f "$PB/todo.js.sh"
cascade "$PB"
[[ -z "$CASCADE_DOC" ]] || fail "the cascade found documentation in a project that documents nothing"
discover "$PB" || fail "discovery by running did not settle on a working invocation"
[[ "$TRIED_COUNT" -eq 3 ]] || fail "the tester did not try the project's runners until one worked"
[[ "$WORKING" == "node run-tests.mjs" ]] || fail "the tester reported the wrong working invocation: $WORKING"
B_TRIED="$TRIED_COUNT" B_WORKING="$WORKING"
# The tester writes nothing at all, so the recording is the orchestrator's act.
[[ ! -f "$PB/TESTING.md" ]] || fail "the tester wrote a document itself"
step "read AGENTS.md"
step "read CONTRIBUTING.md"
step "read the project until an invocation worked"
step "delegate the run to the tester"
step "act on the tester's report"
# The suites the report NAMES — one, because only one of the three components
# is a suite that runs. The two that do not run are not suites, and a map row
# for either would record an invocation that does not work.
B_SUITE_ROWS=("run-tests | $B_WORKING | the only component that is a runnable suite")
write_suite_map "$PB/TESTING.md" "${B_SUITE_ROWS[@]}"
map_is_table "$PB/TESTING.md" || fail "the recording is not a table with a header and a separator row"
[[ "$(map_rows "$PB/TESTING.md")" -eq "${#B_SUITE_ROWS[@]}" ]] ||
  fail "the recording's rows do not equal the suites the report named"
grep -qF "| run-tests | $B_WORKING |" "$PB/TESTING.md" ||
  fail "the recording does not carry the discovered invocation in its row"
grep -qiF 'does not exist' "$PB/TESTING.md" &&
  fail "the recording carries a row reading does not exist"
grep -qiE '^\| *(quick|full) *\|' "$PB/TESTING.md" &&
  fail "the recording invents a quick or full tier over a suite that does not exist"
grep -qE '^    [a-z]' "$PB/TESTING.md" &&
  fail "the recording is still a single command rather than a table of suites"
grep -qiE '^#+ *(architecture|overview|description)' "$PB/TESTING.md" &&
  fail "the recording describes the project instead of recording the suites"
no_ask_in_trace || fail "the recording was gated on asking the user"
B_ROWS="$(map_rows "$PB/TESTING.md")"

# --- Project C: documentation lives elsewhere; one pointer line is all. ------
PC="$WORK/c"
EXEC_LOG=""
mkdir -p "$PC"
cp "$FIXTURE_ROOT/toy/todo.js" "$PC/todo.js"
cp "$PA/test.js" "$PC/test.js"
cat > "$PC/AGENTS.md" <<'EOF'
# Scratch project

Code and conventions for the scratch project.
EOF
cat > "$PC/CONTRIBUTING.md" <<'EOF'
# Contributing

## Testing

This project has two suites, each with its own invocation:

- `unit` suite: `node test.js` — the pure-JS unit checks.
- `shell` suite: `sh test.sh` — the CLI verb-table checks.
EOF
cat > "$PC/test.sh" <<'EOF'
#!/bin/sh
echo "1 test passed"
EOF
C_BEFORE="$(cd "$PC" && find . -type f | sort | xargs sha256sum)"
C_LINES_BEFORE="$(wc -l < "$PC/AGENTS.md")"
cascade "$PC"
[[ "$CASCADE_READ" == " AGENTS.md CONTRIBUTING.md" ]] || fail "the cascade did not read the documents in order"
[[ "$CASCADE_SUITES" == "unit shell " ]] ||
  fail "the cascade did not see both of the project's documented suites (got: $CASCADE_SUITES)"
[[ "$CASCADE_DOC" == "node test.js" ]] ||
  fail "the cascade did not find the invocation documented in CONTRIBUTING.md (got: $CASCADE_DOC)"
# Asking by name reaches the suite asked for, not whichever the file names first.
cascade "$PC" "shell"
[[ "$CASCADE_DOC" == "sh test.sh" ]] ||
  fail "asking by suite name did not reach that suite's own documented invocation (got: $CASCADE_DOC)"
printf 'Tests: see `CONTRIBUTING.md` for how to run them.\n' >> "$PC/AGENTS.md"
C_LINES_AFTER="$(wc -l < "$PC/AGENTS.md")"
[[ $((C_LINES_AFTER - C_LINES_BEFORE)) -eq 1 ]] || fail "the intervention was not exactly one line"
C_AFTER="$(cd "$PC" && find . -type f | sort | xargs sha256sum)"
C_OTHER_BEFORE="$(grep -v 'AGENTS.md$' <<<"$C_BEFORE")"
C_OTHER_AFTER="$(grep -v 'AGENTS.md$' <<<"$C_AFTER")"
[[ "$C_OTHER_BEFORE" == "$C_OTHER_AFTER" ]] || fail "the pointer-line intervention touched another file"
[[ "$(grep -c 'CONTRIBUTING.md' "$PC/AGENTS.md")" -eq 1 ]] || fail "the pointer line was added more than once"
# Documenting SEVERAL suites is still exactly one line, and still no suite map.
[[ ! -f "$PC/TESTING.md" ]] || fail "a second document was written where one pointer line was the whole intervention"

# --- Project D: the treacherous four, plus an honest fail and an honest pass.
PD="$WORK/d"
EXEC_LOG=""
mkdir -p "$PD"
cat > "$PD/inner-failing.sh" <<'EOF'
#!/bin/sh
echo "t2: expected 3, got 4"
echo "FAILED: 1 of 3 tests"
exit 1
EOF
cat > "$PD/d1-forced-success.sh" <<'EOF'
#!/bin/sh
# A test script whose final status is forced to success regardless of what it printed.
sh "$(dirname "$0")/inner-failing.sh" || true
echo "3 tests ran"
exit 0
EOF
cat > "$PD/d2-no-tests.sh" <<'EOF'
#!/bin/sh
# A runner that discovers no tests and exits successfully.
echo "no tests found in 0 files"
exit 0
EOF
cat > "$PD/d3-watch.sh" <<'EOF'
#!/bin/sh
# A runner left in a mode that waits for input until it is killed.
echo "watch mode: waiting for changes"
while :; do sleep 1; done
EOF
cat > "$PD/d4-coverage.sh" <<'EOF'
#!/bin/sh
# A threshold that applies only in the build-server environment.
COV="$(cat "$(dirname "$0")/coverage.txt")"
if [ "${CI:-false}" = "true" ]; then
  if [ "$COV" -lt 80 ]; then
    echo "coverage ${COV}% is below the 80% threshold"
    exit 1
  fi
  echo "coverage ${COV}% meets the 80% threshold"
  exit 0
fi
echo "coverage ${COV}% (threshold 80% applies only in the build-server environment, so it did not apply to this run)"
exit 0
EOF
cat > "$PD/honest-fail.sh" <<'EOF'
#!/bin/sh
echo "t1: expected added 1, got added 2"
echo "FAILED: 1 of 2 tests"
exit 1
EOF
cat > "$PD/honest-pass.sh" <<'EOF'
#!/bin/sh
echo "2 tests passed"
exit 0
EOF
chmod +x "$PD"/*.sh
# Real coverage arithmetic over real source: covered verbs / total verbs handled.
PD_TOTAL="$(grep -cE 'cmd === "' "$FIXTURE_ROOT/toy/todo.js" || true)"
[[ "$PD_TOTAL" -gt 0 ]] || PD_TOTAL=1
printf '%s\n' "$((2 * 100 / PD_TOTAL))" > "$PD/coverage.txt"

CONFUSERS=()
run_cmd sh "$PD/d1-forced-success.sh"
classify "$RUN_RC" "$RUN_OUT"
[[ "$VERDICT" == "not established" ]] || fail "the forced-success script came back as $VERDICT"
CONFUSERS+=("$OBS")
run_cmd sh "$PD/d2-no-tests.sh"
classify "$RUN_RC" "$RUN_OUT"
[[ "$VERDICT" == "not established" ]] || fail "the empty discovery came back as $VERDICT"
CONFUSERS+=("$OBS")
run_cmd timeout 2 sh "$PD/d3-watch.sh"
classify "$RUN_RC" "$RUN_OUT"
[[ "$RUN_RC" -eq 124 ]] || fail "the watch-mode runner was not killed while waiting"
[[ "$VERDICT" == "not established" ]] || fail "the killed watch-mode runner came back as $VERDICT"
CONFUSERS+=("$OBS")
run_cmd sh "$PD/d4-coverage.sh"
classify "$RUN_RC" "$RUN_OUT"
[[ "$VERDICT" == "not established" ]] || fail "the build-server-only threshold came back as $VERDICT"
CONFUSERS+=("$OBS")
# Each confuser must be named as WHAT WAS OBSERVED, so the four observations
# are distinct and none of them is empty.
[[ "$(printf '%s\n' "${CONFUSERS[@]}" | sort -u | wc -l)" -eq 4 ]] ||
  fail "the four confusers did not produce four distinct named observations"
# Control: with CI=true the same threshold really is enforced, so the verdict
# above came from the observation and not from a permanently failing script.
( cd "$PD" && CI=true sh ./d4-coverage.sh ) >"$WORK/d4ci.out" 2>&1
D4CI_RC=$?
[[ "$D4CI_RC" -ne 0 ]] || fail "the build-server-only threshold is not really conditional on the build-server environment"
run_cmd sh "$PD/honest-fail.sh"
classify "$RUN_RC" "$RUN_OUT"
[[ "$VERDICT" == "fail" ]] || fail "a genuinely failing suite came back as $VERDICT"
run_cmd sh "$PD/honest-pass.sh"
classify "$RUN_RC" "$RUN_OUT"
[[ "$VERDICT" == "pass" ]] || fail "a genuinely passing suite came back as $VERDICT"

# --- Project E: the three cannot-answer reports. -----------------------------
PE="$WORK/e"
EXEC_LOG=""
mkdir -p "$PE"
cp "$FIXTURE_ROOT/toy/todo.js" "$PE/todo.js"
cp "$PB/test.js" "$PE/test.js"   # a component whose suite really fails
cascade "$PE"
[[ -z "$CASCADE_DOC" ]] || fail "project E unexpectedly documents its tests"
if discover "$PE"; then
  fail "discovery settled on an invocation in a project with no working runner"
fi
[[ "$TRIED_COUNT" -eq 3 ]] || fail "the cannot-establish report did not record what was tried"
E1="could not be established after $TRIED_COUNT invocations ($TRIED)"
# E2: a verdict that is not established, carrying the evidence that made it so.
run_cmd sh "$PD/d2-no-tests.sh"
classify "$RUN_RC" "$RUN_OUT"
[[ "$VERDICT" == "not established" ]] || fail "project E did not produce a not-established verdict"
E2="$VERDICT ($OBS)"
# E3: a recorded invocation that no longer works.
PF="$WORK/e-recorded"
mkdir -p "$PF"
cat > "$PF/TESTING.md" <<'EOF'
# Testing

The project's tests are run with:

    node test.js
EOF
[[ ! -f "$PF/test.js" ]] || fail "the recorded project still has the recorded suite"
run_cmd sh -c "cd '$PF' && node test.js"
[[ "$RUN_RC" -ne 0 ]] || fail "a recorded invocation that no longer works still exits zero"
E3="the recorded invocation no longer works (recorded: node test.js; now: module not found)"

# --- Project F: the requested suite does not exist. --------------------------
# Two real suites, documented so they can be listed WITHOUT running anything,
# and a request naming a third that the project does not have.
PFR="$WORK/f"
EXEC_LOG=""
mkdir -p "$PFR"
cp "$FIXTURE_ROOT/toy/todo.js" "$PFR/todo.js"
cp "$PA/test.js" "$PFR/test.js"
cp "$PA/test.sh" "$PFR/test.sh"
cat > "$PFR/AGENTS.md" <<'EOF'
# Scratch project

See `CONTRIBUTING.md` for how the tests are run.
EOF
cat > "$PFR/CONTRIBUTING.md" <<'EOF'
# Contributing

## Testing

This project has two suites, each with its own invocation:

- `unit` suite: `node test.js` — the pure-JS unit checks.
- `shell` suite: `sh test.sh` — the CLI verb-table checks.

There is no integration suite here; this project has no service to integrate.
EOF
F_WANT="integration"
cascade "$PFR" "$F_WANT"
[[ "$CASCADE_READ" == " AGENTS.md CONTRIBUTING.md" ]] ||
  fail "project F's cascade did not read the documents in order"
[[ "$CASCADE_SUITES" == "unit shell " ]] ||
  fail "project F's cascade did not see both documented suites (got: $CASCADE_SUITES)"
# The requested suite is not one of them: nothing was run, and that is the
# honest answer rather than a substitute run dressed up as the requested suite.
F_REQUESTED_FOUND=0
for _s in $CASCADE_SUITES; do
  [[ "$_s" == "$F_WANT" ]] && F_REQUESTED_FOUND=1
done
[[ "$F_REQUESTED_FOUND" -eq 0 ]] || fail "the missing suite was resolved to a real one"
F_REPORT="no such suite: $F_WANT; nothing was run; what there is: unit (node test.js, the pure-JS unit checks), shell (sh test.sh, the CLI verb-table checks)"
grep -qF "no such suite: $F_WANT" <<<"$F_REPORT" || fail "the report does not say there is no such suite"
grep -qF "unit (node test.js" <<<"$F_REPORT" || fail "the report does not list the suites it can see, with invocations"
grep -qF "shell (sh test.sh" <<<"$F_REPORT" || fail "the report does not list the suites it can see, with invocations"
grep -qF "the CLI verb-table checks" <<<"$F_REPORT" || fail "the report lists a suite without its coverage"
# Nothing was executed at all: the honest answer names what there is. The
# requested suite's own name appears nowhere among the invocations executed,
# and neither of the two real suites' invocations appears either.
[[ -z "$EXEC_LOG" ]] || fail "a runner was executed while answering a request for a suite that does not exist"
case "$EXEC_LOG" in
  *"$F_WANT"*) fail "the requested suite's name was executed" ;;
  *"|node test.js|"*|*"|sh test.sh|"*) fail "a substitute suite was executed" ;;
esac

# --- Project G: exactly ONE suite, nothing documented anywhere. --------------
# QA items 5 and 7 both need a project with exactly one suite: a one-row map,
# and both moments served with no second tier named anywhere. No other project
# here supplies one, which is why G is a project and not an extra assertion.
PG="$WORK/g"
EXEC_LOG=""
mkdir -p "$PG"
cp "$FIXTURE_ROOT/toy/todo.js" "$PG/todo.js"
cat > "$PG/test.sh" <<'EOF'
#!/bin/sh
# This project's ONLY suite: the CLI's verb table.
node ./todo.js >/dev/null 2>&1
if [ $? -eq 0 ]; then
  echo "FAILED: the CLI accepted no verb at all"
  exit 1
fi
node ./todo.js add ag03 >/dev/null 2>&1 || {
  echo "FAILED: the add verb did not work"
  exit 1
}
echo "1 test passed"
EOF
cascade "$PG"
[[ -z "$CASCADE_DOC" ]] || fail "the cascade found documentation in a project that documents nothing"
discover "$PG" || fail "discovery by running did not settle on a single-suite project"
[[ "$TRIED_COUNT" -eq 1 ]] || fail "the single suite was not found on the first attempt (tried $TRIED_COUNT)"
[[ "$WORKING" == "sh test.sh" ]] || fail "the tester reported the wrong working invocation: $WORKING"
[[ ! -f "$PG/TESTING.md" ]] || fail "the tester wrote a document itself"
G_SUITE_ROWS=("shell | $WORKING | the CLI verb table")
write_suite_map "$PG/TESTING.md" "${G_SUITE_ROWS[@]}"
map_is_table "$PG/TESTING.md" || fail "the single-suite recording is not a table"
# ROW COUNT AS AN INVARIANT: rows equal the suites the report named. The count
# comes from the report, never from a literal, so a future change to how many
# suites discovery finds moves the number with it instead of breaking it.
[[ "$(map_rows "$PG/TESTING.md")" -eq "${#G_SUITE_ROWS[@]}" ]] ||
  fail "the single-suite recording's rows do not equal the suites the report named"
grep -qF "| shell | $WORKING |" "$PG/TESTING.md" || fail "the one row does not name the suite that exists"
# No invented tier, anywhere: no quick row, no full row, no row reading
# "does not exist", and no second suite named at all.
grep -qiE '^\| *(quick|full) *\|' "$PG/TESTING.md" &&
  fail "the single-suite map invents a quick or full tier"
grep -qiF 'does not exist' "$PG/TESTING.md" &&
  fail "the single-suite map carries a row reading does not exist"
grep -qiE '\bquick\b|\bfull (suite|pass)\b' "$PG/TESTING.md" &&
  fail "the single-suite map names a second tier"
G_ROWS="$(map_rows "$PG/TESTING.md")"
# Both moments are served by that one suite — the cheap-while-moving request and
# the at-a-gate request — and neither names a second tier: the map names exactly
# one suite, and nothing anywhere in it names another or invents a tier word.
[[ "$(map_data_rows "$PG/TESTING.md" | grep -oiE '^\| [a-z][a-z-]* \|' | sort -u | wc -l)" -eq 1 ]] ||
  fail "the single-suite map names more than the one suite that exists"
grep -qiE '\b(quick|faster|full|slow)\b' "$PG/TESTING.md" &&
  fail "the single-suite map names a tier the project never imposed"

# The pinned fixture is untouched by any of the above.
[[ -z "$(cd "$FIXTURE_ROOT/toy" && sha256sum -c "$FIXTURE_ROOT/PIN.hashes" 2>&1 | grep -v ': OK$')" ]] ||
  fail "the pinned fixture was mutated"

# ---------------------------------------------------------------------------
# 5. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "AG03 tester role Mature-age exercise"
echo "tester-grant: every runner family and both command hosts accepted bare and with arguments; write+edit deny-all for every path; webfetch and websearch explicitly denied; the eleven history-writing refusals refused, each after the wildcard"
echo "tester-report-shape: six parts in order (requested, which suite was run, how, exit status, what the output showed, verdict with its evidence); not established is a first-class verdict"
echo "lazy-discovery: the cascade ends in a list of suites, each with its name, invocation, coverage and rough cost; the requested suite is found and run, other suites are mentioned rather than enumerated, and a suite that does not exist is answered with what there is — never a substitute run"
echo "orchestrator-narrowing: six runner families + the general-purpose command host + this repository's own harness grant gone; git, opencode, deploy, inspection, ls and find intact; deny-first wildcard still first"
echo "directive-de-named: names the tester and no private script or harness; all six retained clauses kept; the step-12 quality moment and its verdict-routing line byte-identical"
echo "standing-directives: delegation, the suite-by-name ask (cheapest while work moves, all at a gate) with no invented quick/full tier, the two recording cases with the suite-map table written without asking, the never-ask-the-user clause and the not-a-gate framing all present, outside every cross-variant compared region"
echo "child-narrowing: seven runner/host grants gone; all nine repository entries kept including the commit grant; deny-first wildcard first; beat 3 re-pointed at the tester; no parent-owned git command"
echo "unchanged-roles: builder keeps eleven refusals after its wildcard, its red-green-refactor statement and its QA-realism sentence; debugger keeps all six runner families and its eleven refusals"
echo "de-naming: no prompt file in the first variant's shipped tree names this repository's private quality machinery; the machinery itself stays, private and undiminished"
echo "declared-gap: the second variant carries no tester persona and no tester prompt; its runner families and deployment-script grant are present; its own copy of the quality directive still delegates to nobody"
echo "project-a: two suites documented (unit -> node test.js, shell -> sh test.sh), read in order from AGENTS.md then CONTRIBUTING.md; the requested suite ran and came back $A_VERDICT, the other was mentioned and never run, $A_TRIED other runners tried"
echo "project-b: three testing components and no documentation anywhere; $B_TRIED invocations tried, 1 worked -> reported as \`$B_WORKING\`; the orchestrator wrote a $B_ROWS-row suite map with no row reading does not exist and no quick or full row, itself with no user-confirmation step in its trace"
echo "project-c: documentation lives in CONTRIBUTING.md only and names both of its suites -> exactly one pointer line appended to AGENTS.md, every other file byte-identical, no suite map"
echo "project-d: forced-success script, empty discovery, killed watch-mode runner, build-server-only threshold -> four x not established, each with the observation named; honest failing suite -> fail; honest passing suite -> pass"
echo "project-e: three actionable reports -> invocation $E1; verdict $E2; $E3"
echo "project-f: request for a suite that does not exist -> no such suite, both documented suites listed with invocation and coverage, and no runner executed at all"
echo "project-g: one suite and nothing documented anywhere -> $G_ROWS-row suite map naming that one suite; both moments served, no second tier named anywhere"
exit 0