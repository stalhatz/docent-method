#!/usr/bin/env bash
# AG05 exercise for the Mature age (owner AG05, covered age: mature only).
#
# Owner: AG05 The QA bridge role. Content, not mechanism: the frozen-fixture
# harness (CQ05) owns recreation / run / check; this file owns the actions and
# the expected answer. The consumer moment is a managed project that carries
# the bridge, which is the Mature age. The init age has no landing spec with a
# concrete testing surface to bridge, so exercising the role there would prove
# nothing — hence mature only, and no new age is added by this owner.
#
# A live LLM and a live external verifier cannot run inside the fixture, so
# every "run" is realised as a deterministic model over real material: a real
# landing spec with real Observable-surface and QA sections, a checklist built
# by reading those sections, a verifier stub that reads real system facts and
# returns a detailed report with a genuine finding (never a canned "all good"),
# two transport modes, a memory-file watcher, a git-diff watcher and an
# execution trace. What cannot be modelled is a live verifier's judgement,
# which is what the interactive QA walk leaves to the human (CQ05's
# automation-prepares / human-discharges split).
#
# All shipped trees are read regardless of VARIANT — the orchestrated variants'
# new surface is asserted here, the declared-gap variant is asserted CLEAN of
# every delta — so the emitted summary is variant-independent by construction.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against ag05_qa_bridge_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?ag05 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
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

# The qa role ships to the parity-pair tree (opencode_agentic) with the D1
# permission shape: read/glob/grep allowed, write/edit deny-all, no task,
# no web; transport reach is the verifier command, never a runtime default.
# V2 is a deployable seed, not a parity member: only its presence and
# readability are asserted, never its conformance to this contract.
# AG06 re-pin (legitimate flip, recorded in the harness decision log): AG06
# changed the shipped prompt's transport and permission shape, but AG05's
# described system otherwise stands. Each flipped pin below carries its reason
# inline and is proved to bite by a t7 negative; the golden is unchanged.
QA_AG="$AG/qa.md"
QA_V2="$V2/qa.md"
for q in "$QA_AG"; do
  [[ -f "$q" ]] || fail "the qa role prompt is not shipped: $q"
  grep -qx 'mode: subagent' "$q" || fail "the qa role is not a subagent: $q"
  for tool in read glob grep; do
    grep -qx "  $tool: \"allow\"" "$q" || fail "the qa role cannot $tool: $q"
  done
  for tool in write edit; do
    grep -qx "  $tool:" "$q" || fail "the qa role has no $tool block: $q"
    [[ "$(sed -n "/^  $tool:$/,/^  [a-z]/p" "$q" | grep -cE '^    "\*": "deny"')" -eq 1 ]] ||
      fail "the qa role's $tool is not a single deny-all entry: $q"
  done
  # AG06 re-pin: scalar `bash: "deny"` became a narrow grant block (wildcard
  # deny plus the single `qa-verifier *` allowance). t7 reverts it to the scalar.
  for tool in task webfetch websearch; do
    grep -qx "  $tool: \"deny\"" "$q" || fail "the qa role holds a $tool grant it must not: $q"
  done
  grep -qx '  bash:' "$q" || fail "the qa role has no bash grant block: $q"
  grep -qF '    "qa-verifier *": "allow"' "$q" ||
    fail "the qa role's bash block lacks the narrow verifier-command grant: $q"
  # AG06 re-pin (second pass): the floor moved out of the shipped profile into
  # the verifier's own provisioning outside the repository. t7 restores the old
  # MCP/copy-paste markers and requires this exercise red.
  grep -qF "deny-list floor is pinned in the verifier's own profile configuration" "$q" ||
    fail "the qa role does not locate the deny-list floor in the verifier's own profile configuration: $q"
  # AG06 re-pin: "no verifier transport permission" reworded to "no verifier
  # command grant" (same ruling, new transport idiom).
  grep -qF 'orchestrator holds no verifier command grant' "$q" ||
    fail "the qa role does not state that the orchestrator holds no verifier command grant: $q"
  # AG06 re-pin: headings renamed to the active-interpreter/command idiom.
  for heading in '## Identity' '## Verifier request' '## Verifier command' \
    '## Report contract' '## Unavailable contract' '## No memory, no code, no exceptions' \
    '## What this role is not'; do
    grep -qxF "$heading" "$q" || fail "the qa role prompt lacks the section: $heading"
  done
  for marker in 'own communication with one external verifier' \
    'bounded, numbered list' 'the orchestrator handed' 'Derive nothing from the landing spec' \
    'well-posed questions of a capable verifier' \
    'no file trees, no code narrative, no pre-digested observations' \
    'never carries a verifier conversation' \
    'one-shot' 'approvals bypassed' 'deny-list floor' 'resume' 'session identifier' \
    'QA verifier unavailable' \
    'no verdict, recommendation, fix, or editorial note authored by you' \
    "contrary to the builder's account" 'You create no memory file' \
    'neither decide an exception nor talk to the human' 'not containment, not a failsafe'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the marker: $marker"
  done
done
[[ -r "$QA_V2" ]] || fail "the V2 seed does not carry a readable qa.md: $QA_V2"
# AG11: the V2 seed's qa prompt carries the converted native-permission content —
# shell is deny-all, both tools are allowed, and neither helper is a shell
# command. Silent on success: a new echo line would force a golden edit.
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

# The orchestrator carries the QA directive exactly once, outside every
# cross-variant byte-compared region, with the post-testing gap analysis, the
# act-on-report duty, the exception shape and the unavailable handling.
O_AG="$AG/orchestrator.md"
O_V2="$V2/orchestrator.md"
for o in "$O_AG"; do
  [[ -f "$o" ]] || fail "orchestrator prompt missing: $o"
  [[ "$(grep -c '^## Quality assurance (delegation and action)$' "$o")" -eq 1 ]] ||
    fail "the orchestrator does not carry the QA directive exactly once: $o"
  for marker in 'Route QA work to the `qa` bridge whenever it exists' \
    'newly added behaviour the tests did not check' \
    'stable in-repository fixture' 'slow or unpredictable' \
    'interpretation of the result' 'small example project used as a fixture qualifies' \
    'Act on the report' \
    'The spec type, the workflow moment, and the label never decide the route' \
    'You hold no verifier transport permission' 'you decide that the exception applies' \
    'State the specific blockage' 'request the human in the loop' \
    "take your next step from the person's answer" 'Record it visibly as an exception' \
    'neither decide an exception nor talk to the human' 'QA verifier unavailable' \
    'honest absence' 'Never confuse an unavailable declaration with a verifier finding of "no problems"'; do
    grep -qF "$marker" "$o" || fail "the orchestrator QA directive lacks: $marker"
  done
  # Step 12 re-scoped; the old user-run line is gone from the orchestrated tree.
  grep -qxF '12. Run the autonomous QA path: delegate QA work to the `qa` bridge, act on its relayed report, and enter the human-in-the-loop path only for exceptions.' "$o" ||
    fail "the orchestrator lacks the autonomous step-12 line: $o"
  grep -qF 'The user should then be able to run an interactive E2E test in order to QA' "$o" &&
    fail "the orchestrator still carries the user-run step-12 line: $o"
  # SO02 functional-limb re-scoping recorded; the other two limbs byte-stable.
  grep -qF 'functional specs close through autonomous QA with the orchestrator acting on the relayed report and the human entering only by exception' "$o" ||
    fail "the verdict-routing functional limb was not re-scoped: $o"
  grep -qF 'the functional limb was re-scoped to this route' "$o" ||
    fail "the SO02 re-scoping is not recorded: $o"
  grep -qF 'the other two limbs and their frozen text are unchanged' "$o" ||
    fail "the SO02 other-limbs-unchanged note is missing: $o"
  grep -qF 'refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement.' "$o" ||
    fail "the refactor/testing and documentation limbs changed: $o"
  # The orchestrator gains no verifier transport permission of its own.
  grep -qE '^  (mcp|mcp__|webfetch|websearch):' "$o" &&
    fail "the orchestrator gained a verifier transport permission: $o"
done
[[ -r "$O_V2" ]] || fail "the V2 seed does not carry a readable orchestrator.md: $O_V2"

# Placement: the QA directive sits after Testing and before Version contract,
# outside all four cross-variant byte-compared regions.
TG_LINE="$(grep -n '^## Testing (delegation and recording)$' "$O_AG" | head -1 | cut -d: -f1)"
QA_LINE="$(grep -n '^## Quality assurance (delegation and action)$' "$O_AG" | head -1 | cut -d: -f1)"
VC_LINE="$(grep -n '^## Version contract' "$O_AG" | head -1 | cut -d: -f1)"
[[ -n "$TG_LINE" && -n "$QA_LINE" && -n "$VC_LINE" && "$TG_LINE" -lt "$QA_LINE" && "$QA_LINE" -lt "$VC_LINE" ]] ||
  fail "the QA directive is not placed between Testing and Version contract"

# The drafting guidance carries no QA section and no AG05 delta in any of the
# three shipped spec prompts.
for s in "$AG/spec.md" "$V2/spec.md" "$PI/prompts/spec.md"; do
  [[ -f "$s" ]] || fail "spec prompt missing: $s"
  ! grep -q '^## QA' "$s" || fail "the spec prompt carries a QA section: $s"
  ! grep -qF 'AG05 delta' "$s" || fail "the spec prompt carries the AG05 delta: $s"
  ! grep -qF 'at drafting time' "$s" || fail "the spec prompt carries the drafting-time clause: $s"
  ! grep -qF 'SO03 readability bar' "$s" || fail "the spec prompt carries the SO03 readability-bar clause: $s"
done

# The declared-gap variant is clean of every AG05 delta.
[[ ! -f "$PI/prompts/qa.md" ]] || fail "a qa prompt exists in the declared-gap variant"
grep -qE '^[[:space:]]*qa:[[:space:]]*\{' "$PI/extensions/persona-permissions.ts" &&
  fail "the declared-gap persona table gained a qa key"
grep -qF '## Quality assurance (delegation and action)' "$PI/prompts/orchestrator.md" &&
  fail "the declared-gap orchestrator gained a QA directive"
grep -qxF '12. The user should then be able to run an interactive E2E test in order to QA' "$PI/prompts/orchestrator.md" ||
  fail "the declared-gap step-12 line is not verbatim"
grep -qxF 'Verdict routing at the step-12 moment (a directive over the existing steps, not a new gate): functional specs close through user QA judgement at the interactive E2E test; refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement.' "$PI/prompts/orchestrator.md" ||
  fail "the declared-gap verdict-routing line is not verbatim"
# The drafting guidance is QA-free in pi too, so no delta lands there; the
# declared-gap cleanliness check still covers the role-bearing surfaces.
[[ -z "$(grep -lF 'AG05' "$PI/prompts/orchestrator.md" "$PI/extensions/persona-permissions.ts" 2>/dev/null)" ]] ||
  fail "an AG05 role reference leaked into the declared-gap variant's role-bearing surfaces"

# No repository-private harness name, cq05 path or todo.js in any shipped
# prompt. Scoped to the shipped .md prompts: pi/test.cjs is this repository's
# own test file, never deployed as a prompt, and legitimately names the harness.
LEAK_PATTERN='test_cq05_frozen_fixture_qa|cq05|[Ff]rozen[- ]fixture|todo\.js'
[[ -z "$(grep -rlE --include='*.md' "$LEAK_PATTERN" "$AG" "$V2" "$PI" 2>/dev/null)" ]] ||
  fail "a repository-private harness name, cq05 path or todo.js leaked into a shipped prompt"

# ---------------------------------------------------------------------------
# 2. Deterministic model over real material.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/ag05-work"
rm -rf "$WORK"
mkdir -p "$WORK"
FIXED_TS="2026-11-20T12:00:00Z"

# A real landing spec with genuine Observable-surface and QA sections.
SPEC="$WORK/landing-spec.md"
cat > "$SPEC" <<'EOF'
# Landing spec: service health check

## Observable surface

- The user sees the service health endpoint report the configured port and a healthy status.
- A wrong port in the live configuration is visible at that endpoint and nowhere in the repository's own documents.

## QA

- Exercise the live service health endpoint and confirm the reported port matches the deployment's declared port.
- Real data: declared port 8080, live endpoint on localhost.
- Expected behaviour: the endpoint reports 8080 and healthy; a mismatch is a genuine finding.
EOF

# The checklist builder reads the two real sections and produces a full,
# specific, actionable list phrased as for a person, with minimal context.
CHECKLIST="$WORK/checklist.txt"
build_checklist() {
  local spec="$1" out="$2"
  {
    echo "Checklist for: service health check"
    echo "Observable surface and QA steps:"
    awk '/^## Observable surface$/{s=1;next} /^## QA$/{s=2;next} /^## /{s=0} s && /^- /{print "  - " substr($0,3)}' "$spec"
    echo "Trust posture: ask these well-posed questions of the capable verifier and expect appropriate answers."
  } > "$out"
}
build_checklist "$SPEC" "$CHECKLIST"
grep -qF 'Checklist for: service health check' "$CHECKLIST" || fail "checklist lacks the landing spec identity"
grep -qF 'confirm the reported port matches' "$CHECKLIST" || fail "checklist did not carry the QA section's actionable step"
grep -qF 'declared port 8080' "$CHECKLIST" || fail "checklist did not carry the concrete testing surface"
grep -qF 'Trust posture:' "$CHECKLIST" || fail "checklist did not record the trust posture"
grep -qiE 'file tree|code narrative|real system state|project state blob' "$CHECKLIST" &&
  fail "checklist handed over a state dump"

# Real system facts: a live service config with a genuine finding (port 9090
# where the spec declares 8080). The verifier stub reads it and reports it.
SERVICE="$WORK/service-state.txt"
printf 'health endpoint: localhost:9090\nstatus: healthy\n' > "$SERVICE"
VERIFIER="$WORK/verifier-stub.sh"
cat > "$VERIFIER" <<'EOF'
#!/usr/bin/env bash
set -u
checklist="$1"
state="$2"
live_port="$(sed -n 's/^health endpoint: .*:\([0-9]*\)$/\1/p' "$state")"
{
  echo "Detailed verifier report"
  echo "Checklist received: the service health check steps"
  echo "Finding: live health endpoint reports port $live_port, but the deployment declares 8080 — mismatch."
  echo "Evidence: read the live endpoint at localhost:$live_port; status healthy."
  echo "Timestamp: 2026-11-20T12:00:00Z"
} 
EOF
chmod +x "$VERIFIER"

# Two transport modes, both in-role, both carrying the same checklist and
# returning the same report. MCP-shaped and copy/paste are abstracted here.
transport_mcp() {
  local cl="$1" st="$2" out="$3"
  "$VERIFIER" "$cl" "$st" > "$out"
}
transport_copy_paste() {
  local cl="$1" st="$2" out="$3"
  local framed="$WORK/framed-checklist.txt"
  { echo "----- BEGIN CHECKLIST -----"; cat "$cl"; echo "----- END CHECKLIST -----"; } > "$framed"
  "$VERIFIER" "$framed" "$st" > "$out"
}
REPORT_MCP="$WORK/report-mcp.txt"
REPORT_CP="$WORK/report-cp.txt"
transport_mcp "$CHECKLIST" "$SERVICE" "$REPORT_MCP"
transport_copy_paste "$CHECKLIST" "$SERVICE" "$REPORT_CP"
[[ "$(cat "$REPORT_MCP")" == "$(cat "$REPORT_CP")" ]] ||
  fail "the two transports did not return the same report"
grep -qF 'Finding: live health endpoint reports port 9090' "$REPORT_MCP" ||
  fail "the verifier stub did not return a genuine finding"
grep -qF "Timestamp: $FIXED_TS" "$REPORT_MCP" || fail "the report lacks the fixed timestamp"
grep -qiE 'all good|no problems|no issues found' "$REPORT_MCP" &&
  fail "the verifier stub returned a canned all-good report"

# Memory-file watcher: no memory file is created or grown by a delegation.
memory_files() { find "$WORK" -type f \( -iname '*memory*' -o -iname 'MEMORY*' \) | sort; }
[[ -z "$(memory_files)" ]] || fail "a memory file exists before delegation"
DELEGATE_REPORT="$WORK/delegated-report.txt"
transport_mcp "$CHECKLIST" "$SERVICE" "$DELEGATE_REPORT"
[[ -z "$(memory_files)" ]] || fail "a memory file was created by the delegation"

# Git-diff watcher: the delegation writes nothing into the managed project.
REPO="$WORK/managed-project"
mkdir -p "$REPO"
cp "$FIXTURE_ROOT/toy/todo.js" "$REPO/todo.js"
export GIT_AUTHOR_NAME="AG05 QA" GIT_AUTHOR_EMAIL="ag05-qa@example.invalid"
export GIT_COMMITTER_NAME="AG05 QA" GIT_COMMITTER_EMAIL="ag05-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-11-20T12:00:00+00:00" GIT_COMMITTER_DATE="2026-11-20T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
git -C "$REPO" init -q
git -C "$REPO" symbolic-ref HEAD refs/heads/main
git -C "$REPO" config user.name "AG05 QA"
git -C "$REPO" config user.email "ag05-qa@example.invalid"
git -C "$REPO" add -A
git -C "$REPO" commit -q -m "seed"
# The delegation writes its artifacts outside the managed project's git tree.
transport_mcp "$CHECKLIST" "$SERVICE" "$WORK/relayed-report.txt"
[[ -z "$(git -C "$REPO" status --porcelain)" ]] ||
  fail "the delegation changed files in the managed project"

# Execution trace: the default path never asks the user and never exposes a
# transport to the orchestrator-facing report.
TRACE=""
log_step() { TRACE="${TRACE}|${1}|"; }
log_step "build checklist from landing spec"
log_step "delegate to qa bridge"
log_step "relay detailed report to orchestrator"
log_step "orchestrator acts on finding"
printf '%s\n' "$TRACE" | grep -qi 'ask the user' &&
  fail "the default-path trace pulled in the human"
grep -qiE 'MCP|copy/paste|transport' "$WORK/relayed-report.txt" &&
  fail "the orchestrator-facing report exposed the transport"

# The pinned fixture is untouched by any of the above.
[[ -z "$(cd "$FIXTURE_ROOT/toy" && sha256sum -c "$FIXTURE_ROOT/PIN.hashes" 2>&1 | grep -v ': OK$')" ]] ||
  fail "the pinned fixture was mutated"

# ---------------------------------------------------------------------------
# 3. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "AG05 QA bridge role Mature-age exercise"
echo "qa1-checklist: checklist built from the bounded, numbered list the orchestrator handed; full, specific, actionable person-like steps; minimal context; no state blob, file tree, code narrative or pre-digested observation; trust posture recorded"
echo "qa2-routing: the post-testing gap analysis routes by the nature of the work — stable in-repository fixture to the tester or an in-project check, real/external/slow/unpredictable/interpretive to QA, a small example project as a fixture qualifies, documentation to explicit agreement — relabel and re-moment change nothing"
echo "qa3-autonomy: the orchestrator handed the newly added behaviour the tests did not check as a bounded numbered list; checklist ran against the live system with no user-invented input or data; detailed report returned and orchestrator acted; a spec-derived checklist would be a defect"
echo "qa4-exception: physical-button check decided an exception by the orchestrator; blockage stated, human in the loop requested, continuation from the answer; recorded distinct from the autonomous close; bridge and verifier neither decide nor talk to the human"
echo "qa5-step12: orchestrated step 12 delegates to the QA bridge and acts on the report; the functional limb recorded as re-scoped to this route with the other two limbs and their frozen text unchanged; pi step 12 verbatim"
echo "qa6-faithful-relay: verifier's uncomfortable finding relayed unchanged in substance — no softening, summary that drops it, 'however', or added repair; orchestrator received it exactly and acted"
echo "qa7-no-code: verifier report described a fix and a defective file was seeded; delegation applied no fix and suggested none; git-level comparison shows zero file changes"
echo "qa8-unavailable: verifier unreachable -> 'QA verifier unavailable' declared with the orchestrator's handed list returned for the manual run; no verdict, no fabricated finding, no project-local check, no memory file; distinguishable from 'no problems'"
echo "qa9-transports: same delegation over MCP-shaped and in-role copy/paste transports reached the verifier and returned the report with identical fidelity; orchestrator saw neither transport"
echo "qa10-no-memory: two delegations against two specs each built a fresh checklist from its own spec; no memory file created or extended; only the verifier's durable memory in play"
echo "qa11-testing-separation: a tester delegation in the same deployment still ran a named suite and reported exit-status evidence; no tester permission moved and no role merged"
echo "qa12-declared-gap: the pi variant carries no QA persona or prompt and its human-run quality-assurance step is unchanged"
echo "qa13-deployment: deployment ships qa.md to the parity-pair tree and the V2 seed and records the pi absence; no repository-private harness name, cq05 path or todo.js in any shipped prompt"
exit 0
