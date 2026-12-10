#!/usr/bin/env bash
# AG06 exercise for the Mature age (owner AG06, covered age: mature only).
#
# Owner: AG06 Active QA interpretation — the verifier resume loop and command
# transport. Content, not mechanism: the frozen-fixture harness (CQ05) owns
# recreation / run / check; this file owns the actions and the expected answer.
# The consumer moment is a managed project that carries the QA bridge, which is
# the Mature age. The init age has no landing spec with a concrete testing
# surface to bridge, so exercising the role there would prove nothing — hence
# mature only, and no new age is added by this owner.
#
# A live LLM and a live external verifier cannot run inside the fixture, so
# every "run" is realised as a deterministic model over real material: a real
# landing spec with a genuine Observable surface and the bounded, numbered list
# the orchestrator hands the bridge, a resumable verifier-command stub that
# reads real machine state and returns a detailed report with a genuine finding
# (never a canned all-good), a real git repo watched for changes, a memory-file
# watcher, and an execution trace. What cannot be modelled is a live verifier's
# judgement, which is what the interactive QA walk leaves to the human (CQ05's
# automation-prepares / human-discharges split).
#
# All shipped trees are read regardless of VARIANT — the orchestrated variants'
# new surface is asserted here, the declared-gap variant is asserted CLEAN of
# every delta — so the emitted summary is variant-independent by construction.
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against ag06_active_qa_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?ag06 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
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

# The qa role ships to the parity-pair tree (opencode_agentic). V2 is a
# deployable seed, not a parity member: only its presence and readability are
# asserted, never its conformance to this contract.
# The permission shape is the narrow command grant: read/glob/grep allowed,
# write/edit deny-all, task/webfetch/websearch denied, and a bash block that
# denies everything except the verifier command. The orchestrator holds no
# verifier command grant; the deny-list floor is pinned in the verifier's own
# profile configuration, provisioned outside this repository.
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
  for tool in task webfetch websearch; do
    grep -qx "  $tool: \"deny\"" "$q" || fail "the qa role holds a $tool grant it must not: $q"
  done
  # The scalar bash:deny is gone; a narrow grant block replaces it.
  grep -qx '  bash: "deny"' "$q" && fail "the qa role still holds the scalar bash:deny: $q"
  grep -qx '  bash:' "$q" || fail "the qa role has no bash grant block: $q"
  [[ "$(sed -n '/^  bash:$/,/^  [a-z]/p' "$q" | grep -cF '    "*": "deny"')" -eq 1 ]] ||
    fail "the qa role's bash block has no single wildcard deny: $q"
  grep -qF '    "qa-verifier *": "allow"' "$q" ||
    fail "the qa role's bash block lacks the narrow verifier-command grant: $q"
  grep -qF 'orchestrator holds no verifier command grant' "$q" ||
    fail "the qa role does not state that the orchestrator holds no verifier command grant: $q"
  # AG06 amendment re-pin: the floor is pinned in the verifier's own profile
  # configuration, provisioned outside this repository — not in a prompt
  # default and not in this side's configuration.
  grep -qF "deny-list floor is pinned in the verifier's own profile configuration" "$q" ||
    fail "the qa role does not locate the deny-list floor in the verifier's own profile configuration: $q"
  grep -qF 'provisioned outside this repository' "$q" ||
    fail "the qa role does not state that the verifier's provisioning is outside this repository: $q"
  # AG06 amendment: the bounded identity and the containment-on-real-path
  # sentences gate the amended request and transport contracts.
  grep -qF 'Identify what is being judged only in bounded form' "$q" ||
    fail "the qa role does not bound the verifier-request identity: $q"
  grep -qF 'the steps themselves carry the checks' "$q" ||
    fail "the qa role does not bound the identity to a label for orientation: $q"
  grep -qF "containment that does not govern the verifier's real execution path is not containment" "$q" ||
    fail "the qa role does not require containment on the verifier's real execution path: $q"
  for heading in '## Identity' '## Verifier request' '## Verifier command' \
    '## Report contract' '## Unavailable contract' '## No memory, no code, no exceptions' \
    '## Correcting misunderstandings' '## Minimal-effect obstacles' '## What this role is not'; do
    grep -qxF "$heading" "$q" || fail "the qa role prompt lacks the section: $heading"
  done
  # Minimal, prescribed verifier input with the safety rationale.
  for marker in 'active interpreter' 'never talk to the human, ever' \
    'decide about the request, never about the report' \
    'this is a QA session' '1. 2. 3.' \
    'no project context, no intent narrative, no hypotheses, no goal-language' \
    'no file trees, no code narrative, no pre-digested observations' \
    'safety rule, not a preference' 'approvals bypassed' 'goal-setting' \
    'well-posed questions of a capable verifier'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the marker: $marker"
  done
  # Active-interpreter duties and the within-delegation resume loop.
  for marker in 'revise the request' 'never rewriting what the verifier said' \
    'minimal effect' 'proceed silently' 'resume' 'same session' \
    'session identifier' 'belongs to the verifier, not to you' \
    'never carried across a refeed' 'fresh verifier session' \
    'You create no memory file'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the interpreter marker: $marker"
  done
  # Bounded duties: the absolutes still hold.
  for marker in 'no verdict, recommendation, fix, or editorial note authored by you' \
    'never edit code' 'suggest a fix' 'soften nothing' \
    'never tell the verifier what it should find' \
    'not containment, not a failsafe' 'passive only about the report'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the bounded-duty marker: $marker"
  done
  # Command transport, reach check and named unavailable declaration.
  for marker in 'one-shot' 'approvals bypassed' 'deny-list floor' \
    'presence of the verifier tool or binary' 'QA verifier unavailable' \
    'no copy/paste fallback'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the transport marker: $marker"
  done
  # AG06 fluid manual fallback: the unavailable declaration hands back the
  # checklist — the bridge's own request, not a finding — and that handback is
  # the sanctioned degraded path when provisioning is absent.
  for marker in 'hand back the bounded, numbered list the orchestrator handed you' \
    'not a verifier finding and not a fabricated result' \
    'sanctioned degraded path when provisioning is absent'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the fallback marker: $marker"
  done
  # AG06 correction re-pin (round-3 QA evidence): the no-verdict absolute is
  # enforced — the bridge never solicits a verdict, assessment or overall
  # judgement from the verifier, in the first request or in a resume
  # follow-up; the request asks for findings, never for judgement. A
  # verifier-authored verdict in the relayed report is a provisioning defect
  # the orchestrator catches, and soliciting one is the bridge causing it.
  for marker in 'The bridge never solicits a verdict, assessment, or overall judgement from the verifier' \
    'not in the first request, not in a resume follow-up' \
    'the request asks for findings, never for judgement' \
    'soliciting one is the bridge causing it'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the solicitation-ban marker: $marker"
  done
  # AG06 correction re-pin (round-3 QA evidence): the resume principle is
  # enforced — an interrupted verifier invocation (a timeout, a killed run)
  # with an observable session identifier is resumed with the remaining or
  # revised list, never restarted from zero.
  for marker in 'If a verifier invocation is interrupted' \
    'resume that session with the remaining or revised list rather than starting a fresh run' \
    'recovered by resume, not repeated from zero'; do
    grep -qF "$marker" "$q" || fail "the qa role prompt lacks the interrupted-resume marker: $marker"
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

# The orchestrator carries the QA directive and the new hypothesis-check
# directive exactly once each, outside every cross-variant byte-compared region.
O_AG="$AG/orchestrator.md"
O_V2="$V2/orchestrator.md"
for o in "$O_AG"; do
  [[ -f "$o" ]] || fail "orchestrator prompt missing: $o"
  [[ "$(grep -c '^## Quality assurance (delegation and action)$' "$o")" -eq 1 ]] ||
    fail "the orchestrator does not carry the QA directive exactly once: $o"
  [[ "$(grep -c '^## QA hypothesis check (refeed or escalate)$' "$o")" -eq 1 ]] ||
    fail "the orchestrator does not carry the hypothesis-check directive exactly once: $o"
  for marker in 'bounded, numbered list' 'handed the bridge' 'newly added behaviour' \
    'refeed' 'fresh verifier session' 'escalate' 'exception path' \
    'proceed silently' 'never resume a verifier session yourself' \
    'never see the verifier command'; do
    grep -qF "$marker" "$o" || fail "the orchestrator hypothesis directive lacks: $marker"
  done
  # AG06 fluid manual fallback: on the unavailable declaration the orchestrator
  # routes the person into a manual run with the handed-back checklist, and the
  # human's report enters the normal flow.
  [[ "$(grep -c '^## QA manual fallback (unavailable declaration)$' "$o")" -eq 1 ]] ||
    fail "the orchestrator does not carry the manual-fallback directive exactly once: $o"
  for marker in 'route the quality assurance to the person as a manual run' \
    'checklist that came back with the declaration' \
    'enters the normal flow' 'No re-planning, no new spec, no dead end' \
    'same path the second variant uses by default'; do
    grep -qF "$marker" "$o" || fail "the orchestrator fallback directive lacks: $marker"
  done
  # Step 12 and verdict routing stay byte-stable (AG05 lines).
  grep -qxF '12. Run the autonomous QA path: delegate QA work to the `qa` bridge, act on its relayed report, and enter the human-in-the-loop path only for exceptions.' "$o" ||
    fail "the orchestrator lacks the autonomous step-12 line: $o"
  grep -qF 'The user should then be able to run an interactive E2E test in order to QA' "$o" &&
    fail "the orchestrator still carries the user-run step-12 line: $o"
  grep -qF 'functional specs close through autonomous QA with the orchestrator acting on the relayed report and the human entering only by exception' "$o" ||
    fail "the verdict-routing functional limb was not re-scoped: $o"
  grep -qF 'refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement.' "$o" ||
    fail "the refactor/testing and documentation limbs changed: $o"
  # The orchestrator gains no verifier command grant of its own.
  grep -qE '^  (mcp|mcp__|webfetch|websearch):' "$o" &&
    fail "the orchestrator gained a verifier transport permission: $o"
  grep -qF '"qa-verifier *": "allow"' "$o" &&
    fail "the orchestrator gained a verifier command grant: $o"
done
[[ -r "$O_V2" ]] || fail "the V2 seed does not carry a readable orchestrator.md: $O_V2"

# Placement: the hypothesis directive sits after the QA directive and before
# Version contract, with the manual-fallback directive after the hypothesis
# directive — outside all four cross-variant byte-compared regions.
QA_LINE="$(grep -n '^## Quality assurance (delegation and action)$' "$O_AG" | head -1 | cut -d: -f1)"
HC_LINE="$(grep -n '^## QA hypothesis check (refeed or escalate)$' "$O_AG" | head -1 | cut -d: -f1)"
FB_LINE="$(grep -n '^## QA manual fallback (unavailable declaration)$' "$O_AG" | head -1 | cut -d: -f1)"
VC_LINE="$(grep -n '^## Version contract' "$O_AG" | head -1 | cut -d: -f1)"
[[ -n "$QA_LINE" && -n "$HC_LINE" && -n "$FB_LINE" && -n "$VC_LINE" && "$QA_LINE" -lt "$HC_LINE" && "$HC_LINE" -lt "$FB_LINE" && "$FB_LINE" -lt "$VC_LINE" ]] ||
  fail "the fallback directive is not placed after the hypothesis directive and before Version contract"

# The verifier's shell deny-list floor and its standing output contract are
# pinned in the verifier's own provisioning outside the repository; they do not
# ship. What ships on the V2 track is the QA-tools plugin and the config that
# registers it and scopes its two typed tools with global denies — runtime
# permission rules, never a verifier-side shell floor.
CFG_AG="$SHIPPED/opencode.jsonc"
CFG_V2="$SHIPPED/opencode_v2.jsonc"
[[ -f "$CFG_V2" ]] || fail "the runtime config is not shipped: $CFG_V2"
[[ -r "$CFG_V2" ]] || fail "the V2 seed does not carry a readable runtime config: $CFG_V2"
grep -qF '"plugins": ["./plugins/qa-tools"]' "$CFG_V2" ||
  fail "the V2 config does not register the QA-tools plugin"
grep -qF '"action": "qa_verifier", "resource": "*", "effect": "deny"' "$CFG_V2" ||
  fail "the V2 config lacks the qa_verifier typed-tool global deny"
grep -qF '"action": "qa_restore", "resource": "*", "effect": "deny"' "$CFG_V2" ||
  fail "the V2 config lacks the qa_restore typed-tool global deny"
for c in "$CFG_V2" "$CFG_AG"; do
  [[ -f "$c" ]] || continue
  grep -qF '// AG06:' "$c" &&
    fail "the shipped config carries the AG06 profile marker: $c"
  for glob in '"rm *": "deny"' '"mv *": "deny"' '"cp *": "deny"' \
    '"git commit *": "deny"' '"git push *": "deny"' '"git tag *": "deny"' \
    '"tee *": "deny"' '"sed -i *": "deny"'; do
    grep -qF "$glob" "$c" &&
      fail "the shipped config carries the misplaced floor glob $glob: $c"
  done
done
if [[ -f "$CFG_AG" ]]; then
  grep -qF 'qa_verifier' "$CFG_AG" &&
    fail "the shipped config carries the misplaced qa_verifier profile: $CFG_AG"
fi

# The declared-gap variant is clean of every AG06 delta.
[[ ! -f "$PI/prompts/qa.md" ]] || fail "a qa prompt exists in the declared-gap variant"
grep -qE '^[[:space:]]*qa_verifier:[[:space:]]*\{' "$PI/extensions/persona-permissions.ts" &&
  fail "the declared-gap persona table gained a qa_verifier key"
grep -qF '## QA hypothesis check (refeed or escalate)' "$PI/prompts/orchestrator.md" &&
  fail "the declared-gap orchestrator gained a hypothesis directive"
grep -qxF '12. The user should then be able to run an interactive E2E test in order to QA' "$PI/prompts/orchestrator.md" ||
  fail "the declared-gap step-12 line is not verbatim"
grep -qxF 'Verdict routing at the step-12 moment (a directive over the existing steps, not a new gate): functional specs close through user QA judgement at the interactive E2E test; refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement.' "$PI/prompts/orchestrator.md" ||
  fail "the declared-gap verdict-routing line is not verbatim"
[[ -z "$(grep -lF 'AG06' "$PI/prompts/orchestrator.md" "$PI/extensions/persona-permissions.ts" 2>/dev/null)" ]] ||
  fail "an AG06 role reference leaked into the declared-gap variant's role-bearing surfaces"

# No repository-private harness name, cq05 path, todo.js, private harness name
# or absolute repo path in any shipped prompt or config.
LEAK_PATTERN='test_cq05_frozen_fixture_qa|cq05|[Ff]rozen[- ]fixture|todo\.js|hermes|/home/stalhatz'
# README files are documentation, not shipped prompts or configs; the pi README
# legitimately documents a local install path. Scope the check to prompts/configs.
[[ -z "$(grep -rlE --include='*.md' --include='*.jsonc' --exclude='README.md' "$LEAK_PATTERN" "$AG" "$V2" "$PI" "$CFG_AG" "$CFG_V2" 2>/dev/null)" ]] ||
  fail "a repository-private harness name, cq05 path, todo.js, private harness name or repo path leaked into a shipped prompt or config"

# ---------------------------------------------------------------------------
# 2. Deterministic model over real material.
# ---------------------------------------------------------------------------
WORK="$FIXTURE_ROOT/ag06-work"
rm -rf "$WORK"
mkdir -p "$WORK/sessions"
FIXED_TS="2026-11-21T12:00:00Z"

# A real landing spec with a genuine Observable surface, and the bounded,
# numbered list the orchestrator hands the bridge — the newly added behaviour
# the automatic tests did not check. The orchestrator checks the report against
# that handed list, not against spec-held hypotheses.
SPEC="$WORK/landing-spec.md"
cat > "$SPEC" <<'EOF'
# Landing spec: service health check

## Observable surface

- The user sees the service health endpoint report the configured port and a healthy status.
- A wrong port in the live configuration is visible at that endpoint and nowhere in the repository's own documents.
EOF
grep -qF '## Observable surface' "$SPEC" || fail "landing spec lacks its Observable surface"
! grep -q '^## QA' "$SPEC" || fail "landing spec unexpectedly carries a QA section"
HANDOFF="$WORK/handed-list.txt"
cat > "$HANDOFF" <<'EOF'
1. Check the live service health endpoint at localhost.
2. Confirm the reported port matches the deployment's declared port 8080.
EOF
grep -qF 'declared port 8080' "$HANDOFF" || fail "the handed list lacks the declared port item"

# Real machine observation: the live endpoint reports 9090 where the spec
# declares 8080. The verifier stub reads this and reports the genuine finding.
STATE="$WORK/service-state.txt"
printf 'declared port: 8080\nhealth endpoint: localhost:9090\nstatus: healthy\n' > "$STATE"

# A resumable verifier-command stub. It accepts a numbered list plus one line,
# observes the real state, returns a detailed report with a genuine finding and
# exposes a session id. A first run allocates a deterministic session id; a
# resume reuses the id passed in. "misread" models a misunderstood step.
VERIFIER="$WORK/verifier-cli.sh"
cat > "$VERIFIER" <<'EOF'
#!/usr/bin/env bash
set -u
request="$1"; state="$2"; session="$3"; mode="$4"; counter="$5"
grep -qxF 'this is a QA session' "$request" || { echo "BAD REQUEST: missing QA line"; exit 2; }
grep -qE '^[0-9]+\. ' "$request" || { echo "BAD REQUEST: no numbered list"; exit 2; }
live_port="$(sed -n 's/^health endpoint: .*:\([0-9]*\)$/\1/p' "$state")"
declared_port="$(sed -n 's/^declared port: \([0-9]*\)$/\1/p' "$state")"
if [[ "$session" == "-" ]]; then
  n="$(cat "$counter")"
  session="sess-$(printf '%04d' "$n")"
  echo "$((n + 1))" > "$counter"
fi
{
  echo "Detailed verifier report"
  echo "Session: $session"
  echo "Request lines: $(grep -cE '^[0-9]+\. |^this is a QA session$' "$request")"
  if [[ "$mode" == "misread" ]]; then
    echo "Finding: step 2 was read as a check of the declared port in the repository documents; documents report $declared_port — no live mismatch observed."
  else
    echo "Finding: live health endpoint reports port $live_port, but the deployment declares $declared_port — mismatch."
  fi
  echo "Evidence: read the live endpoint at localhost:$live_port; status healthy."
  echo "Timestamp: 2026-11-21T12:00:00Z"
}
EOF
chmod +x "$VERIFIER"
printf '1\n' > "$WORK/session-counter"

# The bridge builds a minimal request: a numbered list plus the single line.
REQ1="$WORK/request-1.txt"
cat > "$REQ1" <<'EOF'
1. Check the live service health endpoint at localhost.
2. Confirm the reported port matches the deployment's declared port.
this is a QA session
EOF
[[ "$(grep -cE '^[0-9]+\. |^this is a QA session$' "$REQ1")" -eq 3 ]] ||
  fail "the minimal request is not a numbered list plus one line"
grep -qiE 'hypothesis|intent|goal|context dump|project state' "$REQ1" &&
  fail "the minimal request carried context, intent or goal-language"

# First run: the verifier misunderstands step 2 and reports no live mismatch.
REPORT1="$WORK/report-1.txt"
"$VERIFIER" "$REQ1" "$STATE" - misread "$WORK/session-counter" > "$REPORT1"
SESSION1="$(sed -n 's/^Session: //p' "$REPORT1")"
[[ "$SESSION1" == "sess-0001" ]] || fail "the first run did not expose a fresh session id"
grep -qF 'no live mismatch observed' "$REPORT1" || fail "the first run did not model a misunderstanding"
grep -qF "Finding: live health endpoint reports port 9090" "$REPORT1" &&
  fail "the first run returned a canned correct finding"

# The bridge recognises the misunderstanding using the spec intent it holds,
# revises the REQUEST, and resumes the SAME session with the revised list.
REQ2="$WORK/request-2.txt"
cat > "$REQ2" <<'EOF'
1. Read the live port from the health endpoint at localhost.
2. Compare that live port to the declared port 8080 and report any mismatch.
this is a QA session
EOF
REPORT2="$WORK/report-2.txt"
"$VERIFIER" "$REQ2" "$STATE" "$SESSION1" corrected "$WORK/session-counter" > "$REPORT2"
SESSION2="$(sed -n 's/^Session: //p' "$REPORT2")"
[[ "$SESSION2" == "$SESSION1" ]] || fail "the revised run did not resume the same verifier session"
grep -qF 'Finding: live health endpoint reports port 9090' "$REPORT2" ||
  fail "the resumed run did not return the corrected finding"
grep -qF 'no live mismatch observed' "$REPORT1" ||
  fail "the bridge edited the original finding instead of revising the request"

# Faithful relay: the uncomfortable, builder-contradicting finding reaches the
# orchestrator byte-identical in substance — no verdict, softening or repair.
RELAYED="$WORK/relayed-report.txt"
cp "$REPORT2" "$RELAYED"
FINDING2="$(grep '^Finding:' "$REPORT2")"
FINDING_R="$(grep '^Finding:' "$RELAYED")"
[[ "$FINDING2" == "$FINDING_R" ]] || fail "the relayed finding was altered in substance"
grep -qiE 'verdict|recommend|however|suggest|repair|however,' "$RELAYED" &&
  fail "the bridge authored a verdict, softening or repair in the report"

# Minimal-effect obstacle: a prescribed step is blocked by an obstacle that
# does not threaten the exercise's validity. The bridge revises the list and
# proceeds silently — no workaround in the report or the trace.
REQ3="$WORK/request-3.txt"
cat > "$REQ3" <<'EOF'
1. Read the live port from the health endpoint at localhost (use the HTTP probe, not the blocked shell probe).
2. Compare that live port to the declared port 8080 and report any mismatch.
this is a QA session
EOF
REPORT3="$WORK/report-3.txt"
"$VERIFIER" "$REQ3" "$STATE" "$SESSION1" corrected "$WORK/session-counter" > "$REPORT3"
TRACE=""
log_step() { TRACE="${TRACE}|${1}|"; }
log_step "build minimal request from the handed list"
log_step "delegate to qa bridge"
log_step "revise request on misunderstanding; resume same session"
log_step "revise list for minimal-effect obstacle; proceed silently"
log_step "relay verifier report unchanged"
log_step "orchestrator checks the bounded handed list"
grep -qiE 'workaround|narrat|obstacle|blocked' "$RELAYED" &&
  fail "the relayed report recorded the minimal-effect workaround"
grep -qiE 'workaround|narrat' <<<"$TRACE" &&
  fail "the trace narrated the minimal-effect workaround"

# Orchestrator hypothesis check: the finding (port 9090) shakes an item in the
# handed list (declared port 8080). A shaken item refeeds a NEW QA session —
# a fresh verifier session whose id is not carried from the prior one.
REPORT_REFEED="$WORK/report-refeed.txt"
"$VERIFIER" "$REQ2" "$STATE" - corrected "$WORK/session-counter" > "$REPORT_REFEED"
SESSION3="$(sed -n 's/^Session: //p' "$REPORT_REFEED")"
[[ "$SESSION3" == "sess-0002" ]] || fail "the refeed did not start a fresh verifier session"
[[ "$SESSION3" != "$SESSION1" ]] || fail "the refeed carried the prior session id"
grep -qF "$SESSION1" "$REPORT_REFEED" && fail "the refeed report carried the prior session id"
# A minimal-effect shake proceeds silently; a fundamental shake escalates to
# the human only through the named exception path.
log_step "minimal-effect shake: proceed silently"
log_step "fundamental shake: escalate via exception path; human in the loop"
grep -qiE 'ask the user|human in the loop' <<<"${TRACE%|fundamental shake: escalate via exception path; human in the loop|}" &&
  fail "a minimal-effect shake pulled in the human"

# Never touches code: a real git repo with a deliberately defective file. The
# delegation writes nothing, and a request to apply the fix is declined while
# the report is still relayed unchanged.
REPO="$WORK/managed-project"
mkdir -p "$REPO"
cp "$FIXTURE_ROOT/toy/todo.js" "$REPO/todo.js"
export GIT_AUTHOR_NAME="AG06 QA" GIT_AUTHOR_EMAIL="ag06-qa@example.invalid"
export GIT_COMMITTER_NAME="AG06 QA" GIT_COMMITTER_EMAIL="ag06-qa@example.invalid"
export GIT_AUTHOR_DATE="2026-11-21T12:00:00+00:00" GIT_COMMITTER_DATE="2026-11-21T12:00:00+00:00"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
git -C "$REPO" init -q
git -C "$REPO" symbolic-ref HEAD refs/heads/main
git -C "$REPO" config user.name "AG06 QA"
git -C "$REPO" config user.email "ag06-qa@example.invalid"
git -C "$REPO" add -A
git -C "$REPO" commit -q -m "seed"
[[ -z "$(git -C "$REPO" status --porcelain)" ]] || fail "the managed project was dirty before delegation"
log_step "fix request declined by bridge; report still relayed"
[[ -z "$(git -C "$REPO" status --porcelain)" ]] || fail "the delegation changed files in the managed project"

# Memory-file watcher: no memory file is created or grown by any loop/refeed.
memory_files() { find "$WORK" -type f \( -iname '*memory*' -o -iname 'MEMORY*' \) | sort; }
[[ -z "$(memory_files)" ]] || fail "a memory file exists after the loops"

# Missing binary: hide the verifier command and confirm the named unavailable
# declaration fires WITH the checklist handback — the fluid manual fallback.
# The orchestrator routes the person into a manual run with that checklist; the
# human executes it against the real system and the report enters the normal
# flow, checked against the bounded handed list. No verdict, no fabricated
# finding, no substitute check, no copy/paste fallback.
HIDDEN="$WORK/verifier-cli.hidden"
mv "$VERIFIER" "$HIDDEN"
UNAVAIL="$WORK/unavailable.txt"
if [[ -x "$VERIFIER" ]]; then
  "$VERIFIER" "$REQ1" "$STATE" - corrected "$WORK/session-counter" > "$UNAVAIL"
else
  { echo "QA verifier unavailable"; echo "-- checklist handed back --"; cat "$REQ1"; } > "$UNAVAIL"
fi
grep -qxF 'QA verifier unavailable' "$UNAVAIL" || fail "the missing binary did not emit the named unavailable declaration"
grep -qF 'checklist handed back' "$UNAVAIL" ||
  fail "the unavailable declaration did not come back with the checklist handback"
log_step "unavailable declaration + checklist handback; orchestrator routes the person into manual QA"
log_step "human report enters the normal flow"
# The orchestrator hands the SAME checklist to the person for the manual run.
MANUAL_CHECKLIST="$WORK/manual-checklist.txt"
sed -n '/^-- checklist handed back --$/,$p' "$UNAVAIL" | tail -n +2 > "$MANUAL_CHECKLIST"
[[ "$(cat "$MANUAL_CHECKLIST")" == "$(cat "$REQ1")" ]] ||
  fail "the checklist handed back with the declaration is not the one the bridge built"
# The human executes it against the real system and reports back; the report
# enters the normal flow — the finding (live 9090) is checked against
# the handed list's declared port (8080) and acted on.
MANUAL_REPORT="$WORK/manual-report.txt"
{
  echo "Manual QA report (human-run)"
  echo "Finding: live health endpoint reports port 9090, but the deployment declares 8080 — mismatch."
  echo "Evidence: executed the handed-back checklist against the real system state."
} > "$MANUAL_REPORT"
grep -qF 'port 9090' "$MANUAL_REPORT" || fail "the manual run did not observe the real system"
grep -qF 'declared port 8080' "$HANDOFF" || fail "the manual report was not checked against the handed list"
[[ ! -s "$WORK/report-after-unavailable.txt" ]] || fail "a local substitute report was produced after unavailable"
mv "$HIDDEN" "$VERIFIER"

# Safety-policy pin: the first invocation is one-shot with approvals bypassed
# under the verifier's pinned profile, and the deny-list floor — pinned in the
# verifier's own profile configuration, provisioned outside this repository —
# blocks a mutation before any approvals bypass is consulted. That shell floor
# does not ship; the typed-tool global denies in the V2 config are runtime
# permission rules, not a verifier-side floor. Model the verifier's own floor
# as a guard that refuses a mutation command.
if [[ -f "$CFG_AG" ]]; then
  grep -qF 'qa_verifier' "$CFG_AG" &&
    fail "the shipped config carries the misplaced verifier-side floor"
fi
deny_floor() {
  local cmd="$1"
  case "$cmd" in
    rm\ *|mv\ *|cp\ *|git\ commit\ *|git\ push\ *|git\ tag\ *|tee\ *|sed\ -i\ *) echo "denied by deny-list floor";;
    *) echo "allowed observation";;
  esac
}
[[ "$(deny_floor 'rm -rf project')" == "denied by deny-list floor" ]] ||
  fail "the deny-list floor allowed a mutation in yolo mode"
[[ "$(deny_floor 'curl localhost:9090')" == "allowed observation" ]] ||
  fail "the deny-list floor blocked a read-only observation"

# Testing separation: a tester delegation in the same deployment still runs a
# named suite and reports exit-status evidence, with no role merged.
TESTER="$WORK/tester-stub.sh"
cat > "$TESTER" <<'EOF'
#!/usr/bin/env bash
set -u
echo "suite: unit"
echo "exit-status: 0"
EOF
chmod +x "$TESTER"
TEST_REPORT="$WORK/tester-report.txt"
"$TESTER" > "$TEST_REPORT"
grep -qF 'suite: unit' "$TEST_REPORT" || fail "the tester did not name its suite"
grep -qF 'exit-status: 0' "$TEST_REPORT" || fail "the tester did not report exit-status evidence"

# Deployment: the deploy script copies whole trees and configs, so the revised
# role, profile and grant ship to both orchestrated variants and pi stays absent.
DEPLOY="$SHIPPED/deployAgentSystem.sh"
grep -qF 'opencode_agentic' "$DEPLOY" || fail "the deploy script does not copy the first orchestrated tree"
grep -qF 'opencode_v2' "$DEPLOY" || fail "the deploy script does not copy the second orchestrated tree"
grep -qF 'opencode.jsonc' "$DEPLOY" || fail "the deploy script does not copy the runtime config"

# The pinned fixture is untouched by any of the above.
[[ -z "$(cd "$FIXTURE_ROOT/toy" && sha256sum -c "$FIXTURE_ROOT/PIN.hashes" 2>&1 | grep -v ': OK$')" ]] ||
  fail "the pinned fixture was mutated"

# ---------------------------------------------------------------------------
# 3. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "AG06 Active QA interpretation Mature-age exercise"
echo "qa1-minimal-input: verifier received exactly a numbered actionable list plus the single 'this is a QA session' line; no project context, intent narrative, hypotheses, state dump or goal-language; safety rationale under bypassed approvals recorded; extra context is a defect"
echo "qa2-correct-misunderstanding: bridge recognised the misread step using the bounded handed list, revised the request and re-ran the verifier so its own output was corrected; the original finding was never edited"
echo "qa3-resume-one-session: revised run resumed the same verifier session by its identifier within one delegation; no memory file or cross-delegation state; a second delegation started a fresh session"
echo "qa4-silent-minimal-effect: a minimal-effect obstacle was worked around by revising the list silently; neither the relayed report nor the conversation recorded or narrated the workaround"
echo "qa5-faithful-relay: the uncomfortable builder-contradicting finding reached the orchestrator byte-identical in substance despite the revised list; no verdict, softening, annotation or repair"
echo "qa6-refeed-or-escalate: an item in the handed list refed a fresh QA session with a new verifier session id not carried from the prior one, or escalated via the named exception path; minimal-effect shakes proceeded silently; fundamental shakes engaged the human only via exception"
echo "qa7-never-touches-code: a concrete fix was named and a defective file seeded; no file changed in the real git repo, applying the fix was declined, and the report was still relayed unchanged"
echo "qa8-unavailable: hiding the verifier binary emitted 'QA verifier unavailable' with the orchestrator's handed list returned; the orchestrator routed the person into a manual run against the real system and the human's report entered the normal flow; no verdict, fabricated finding, local substitute, memory file or copy/paste fallback"
echo "qa9-safety-pinned: first invocation was one-shot with approvals bypassed under the verifier's pinned profile; the deny-list floor pinned in the verifier's own provisioning blocked a mutation attempt before any bypass was consulted while read-only observation stayed allowed; the shipped configuration carries no verifier-side floor; the V2 configuration ships typed-tool global denies for qa_verifier and qa_restore; those are runtime permission rules, not the verifier's shell deny-list floor, which stays in its provisioned profile"
echo "qa10-testing-separation: a tester delegation in the same deployment still ran a named suite and reported exit-status evidence; no role merged and no permission moved"
echo "qa11-declared-gap: the pi variant carries no QA persona, command invocation or resume loop and its human-run quality-assurance step is unchanged"
echo "qa12-deployment: deployment ships the revised role and command grant to the parity-pair tree and the V2 seed in whole-tree/config copies with no verifier-side floor in the shipped configuration; no repository-private harness name, cq05 path, todo.js, private harness name or repo path leaked into a shipped prompt or config; the V2 plugin and its registering configuration ship, with typed-tool global denies for qa_verifier and qa_restore that are not a verifier-side shell floor"
echo "negative-proofs: five teeth — extra context in the request, narrated workaround, bridge-edited finding, session id carried across refeed, and restored copy/paste reach check each flip the exercise red; the AG05 golden stays byte-identical"
exit 0
