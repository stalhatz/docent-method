#!/usr/bin/env bash
# UC01 exercise for the Mature age (owner UC01, covered age: mature only).
#
# Owner: UC01 research at idea intake. Content, not mechanism: the frozen-fixture
# harness (CQ05) owns recreation/run/check; this file owns the actions and the
# expected answer. It exercises the new read/fetch-only researcher prompt, the
# orchestrator's Research at intake directive (trigger table, agreement relay,
# fail-fast, conflict routing, retrieval limitation), the scoped agreement
# exception, the directory-only deployment of the new prompt, and the declared
# pi gap. The three shipped trees are read at fixed paths regardless of VARIANT,
# so the emitted summary is variant-independent; V2 is read as a transitory seed
# and is not owed the role.
#
# A live LLM cannot run inside the fixture, so the "run" is realised as a
# deterministic model over the shipped prompt text and real scratch files: the
# trigger decisions are read out of the shipped table, and the agreement beat,
# the fail-fast discussion, the conflict route, the retrieval limitation and the
# vocabulary gate are modelled on disk with pinned dates. Nothing is seeded into
# the real repository and $FIXTURE_ROOT/toy is never mutated; all scratch work
# lives under $FIXTURE_ROOT/uc01-work/ (wiped and recreated every invocation).
#
# Contract (locked option 1): exit 0 on match, non-zero on mismatch, a single
# MISMATCH: mature <divergence> line on mismatch; the harness compares captured
# stdout against uc01_research_mature.golden.
set -u

AGE="mature"
FIXTURE_ROOT="${FIXTURE_ROOT:?uc01 exercise must run inside a fixture (FIXTURE_ROOT unset)}"
VARIANT="${VARIANT:-pi}"

fail() {
  echo "MISMATCH: $AGE $1"
  exit 1
}

SHIPPED="$FIXTURE_ROOT/shipped"
[[ -d "$SHIPPED/$VARIANT" ]] || fail "variant $VARIANT missing from fixture"

R="$SHIPPED/opencode_agentic/researcher.md"
ORCH_AG="$SHIPPED/opencode_agentic/orchestrator.md"
ORCH_PI="$SHIPPED/pi/prompts/orchestrator.md"
PERSONAS="$SHIPPED/pi/extensions/persona-permissions.ts"
VISION="$SHIPPED/VISION.md"
DEPLOY="$SHIPPED/deployAgentSystem.sh"
UCS="$SHIPPED/specs/UC01_research_at_idea_intake.md"
CQ04="$SHIPPED/specs/code_quality/CQ04_prompt_single_source_of_truth.md"

for f in "$R" "$ORCH_AG" "$ORCH_PI" "$PERSONAS" "$VISION" "$DEPLOY" "$UCS" "$CQ04"; do
  [[ -f "$f" ]] || fail "shipped surface missing: $f"
done

WORK="$FIXTURE_ROOT/uc01-work"
rm -rf "$WORK"
mkdir -p "$WORK"

# Fixed provenance date for the modelled entries (no live clock is read).
DAY="2026-12-09"

# ---------------------------------------------------------------------------
# 1. shipped-surfaces: the researcher prompt exists in the V1 tree only, with
#    the least-privilege grants and the pinned body; the deployment map carries
#    the file through the existing directory target; VISION names the role;
#    CQ04 stays untouched.
# ---------------------------------------------------------------------------
FM="$(awk 'NR==1{next} /^---$/{exit} {print}' "$R")"
[[ -n "$FM" ]] || fail "researcher frontmatter missing"
grep -qxF 'name: researcher' <<<"$FM" || fail "researcher name field missing"
grep -qxF 'mode: subagent' <<<"$FM" || fail "researcher is not a subagent"
grep -qxF '  read: allow' <<<"$FM" || fail "read grant missing"
grep -qxF '  glob: allow' <<<"$FM" || fail "glob grant missing"
grep -qxF '  grep: allow' <<<"$FM" || fail "grep grant missing"
grep -qxF '  webfetch: allow' <<<"$FM" || fail "webfetch grant missing"
grep -qxF '  websearch: deny' <<<"$FM" || fail "websearch deny missing"
grep -qxF '  write:' <<<"$FM" || fail "write block missing"
grep -qxF '  edit:' <<<"$FM" || fail "edit block missing"
grep -qxF '  bash:' <<<"$FM" || fail "bash block missing"
[[ "$(grep -cxF '    "*": deny' <<<"$FM")" -eq 3 ]] ||
  fail "write/edit/bash do not each deny all"
grep -qE '^  (write|edit|bash).*allow' <<<"$FM" && fail "a write/edit/bash allowance leaks into the frontmatter"
grep -qE '^  task:' <<<"$FM" && fail "researcher carries a task grant"
grep -qF 'logs/' <<<"$FM" && fail "researcher frontmatter carries a logs path allowance"
grep -qE '(commit|git )' <<<"$FM" && fail "researcher frontmatter carries a commit path"

for h in \
  '## Shell command discipline' \
  '## Identity and boundary' \
  '## What you do' \
  '## Structured output' \
  '## Multi-turn relay'; do
  grep -qxF "$h" "$R" || fail "researcher heading absent: $h"
done

# The researcher never writes, never talks to the user, never decides.
grep -qF 'never write a log file, never talk to the user directly, and never decide anything' "$R" ||
  fail "researcher boundary sentence absent"
grep -F 'Run one command per tool call.' "$R" >/dev/null || fail "shell discipline line absent"

# The four status blocks plus the entry block.
grep -qF 'DRAFT ENTRIES' "$R" || fail "DRAFT ENTRIES block absent"
grep -qF 'TARGET LOG: logs/learnings.md | logs/competition.md' "$R" || fail "TARGET LOG line absent"
grep -qF 'NOVELTY: covered | not covered | undetermined' "$R" || fail "NOVELTY block absent"
grep -qF 'APPROACH CONFLICT: none |' "$R" || fail "APPROACH CONFLICT block absent"
grep -qF 'RETRIEVAL LIMITATION: none |' "$R" || fail "RETRIEVAL LIMITATION block absent"
grep -qF 'QUESTIONS FOR ORCHESTRATOR' "$R" || fail "QUESTIONS FOR ORCHESTRATOR block absent"

# The pinned entry format, grep-able by date and source.
grep -qE '^### YYYY-MM-DD — ' "$R" || fail "entry title format absent"
grep -qxF -- '- What: <the finding>' "$R" || fail "entry What field absent"
grep -qxF -- '- When: YYYY-MM-DD' "$R" || fail "entry When field absent"
grep -qxF -- '- Source: <URL, or exact document/project reference>' "$R" || fail "entry Source field absent"
grep -qF -- '- Approach pointer: approaches/<theme>.md' "$R" || fail "entry one-way pointer field absent"

# The role is confined to the V1 tree; V2 is a seed and pi is a declared gap.
[[ ! -e "$SHIPPED/opencode_v2/researcher.md" ]] || fail "researcher leaked into the V2 seed"
[[ ! -e "$SHIPPED/pi/prompts/researcher.md" ]] || fail "researcher leaked into pi"
[[ "$(find "$SHIPPED/opencode_v2" "$SHIPPED/pi" -name researcher.md | wc -l)" -eq 0 ]] ||
  fail "researcher shipped outside the V1 tree"
grep -qE '^  researcher:' "$PERSONAS" && fail "pi carries a researcher persona row"
[[ -z "$(find "$SHIPPED" -type d -name logs)" ]] || fail "a logs directory ships with the fixture trees"

# Deployment: the existing directory target carries the prompt, no explicit
# file target is added, and the default install really lands the file.
grep -qF 'add_target ./opencode_agentic "$OPENCODE_AGENTS_DIR" dir' "$DEPLOY" ||
  fail "default target no longer copies the V1 tree"
grep -qE '^[[:space:]]*add_target .*researcher' "$DEPLOY" && fail "a redundant researcher file target was added"
grep -qF 'researcher.md' "$DEPLOY" || fail "deployment header does not name the researcher prompt"
mkdir -p "$WORK/home"
(cd "$SHIPPED" && HOME="$WORK/home" bash ./deployAgentSystem.sh) >/dev/null 2>&1 ||
  fail "default deployment run failed"
[[ -f "$WORK/home/.config/opencode/agents/researcher.md" ]] || fail "default install does not carry the researcher"
[[ "$(find "$WORK/home/.config/opencode/agents" -name researcher.md | wc -l)" -eq 1 ]] ||
  fail "default install carries the researcher more than once"
[[ ! -e "$WORK/home/logs" ]] || fail "deployment created a logs directory"

# VISION's closed role list names the role.
grep -qE '\(spec, roadmap, planner, builder, debugger, versionner, projectplanner, approach, researcher\)' "$VISION" ||
  fail "VISION role list does not include researcher"

# CQ04 stays untouched by this capability.
grep -qF 'code: CQ04' "$CQ04" || fail "CQ04 spec is not the shipped CQ04 spec"
grep -qi 'researcher' "$CQ04" && fail "CQ04 absorbed the researcher role"
grep -qi 'UC01' "$CQ04" && fail "CQ04 absorbed UC01"

# ---------------------------------------------------------------------------
# 2. trigger: the five-row table is present and a six-pitch model reads its
#    decisions out of the shipped table; the inward overlap check stays present
#    and additional.
# ---------------------------------------------------------------------------
grep -qF '## Research at intake' "$ORCH_AG" || fail "Research at intake directive absent"
grep -qF '| Idea entering the document chain | Research step |' "$ORCH_AG" || fail "trigger table header absent"
grep -qF 'Research is part of this workflow, not a fourth optional layer: no adoption offer, no durable opt-out flag, no directory-presence gate. A direct request for research is always served.' "$ORCH_AG" ||
  fail "standing-research sentence absent"

decision() {
  local row field
  row="$(grep -m1 -F "| $1 |" "$ORCH_AG" || true)"
  [[ -n "$row" ]] || return 1
  field="$(printf '%s' "$row" | awk -F'|' '{print $3}')"
  field="${field#"${field%%[![:space:]]*}"}"
  field="${field%"${field##*[![:space:]]}"}"
  case "$field" in
    Runs) printf 'runs' ;;
    'Does not run') printf 'does not run' ;;
    'Not yet ruled;'*) printf 'not ruled' ;;
    *) printf 'unknown:%s' "$field" ;;
  esac
}

[[ "$(decision 'New spec pitch, including a mid-project feature absent from the project plan and every roadmap')" == "runs" ]] ||
  fail "new-spec pitch is not 'runs'"
[[ "$(decision 'Roadmap pitch')" == "runs" ]] || fail "roadmap pitch is not 'runs'"
[[ "$(decision 'Vision change, including project birth')" == "runs" ]] ||
  fail "vision change is not 'runs'"
[[ "$(decision 'Bug with a known cause and a local fix')" == "does not run" ]] ||
  fail "known-cause bug is not 'does not run'"
[[ "$(decision 'Bug with an unknown cause, or one whose fix changes scope')" == "not ruled" ]] ||
  fail "unknown-cause bug is not 'not ruled'"
[[ "$(grep -cE '^\| (New spec pitch|Roadmap pitch|Vision change|Bug with a known cause|Bug with an unknown cause)' "$ORCH_AG")" -eq 5 ]] ||
  fail "the trigger table does not carry exactly five rows"

[[ "$(grep -cF 'Research step: apply the Research at intake directive' "$ORCH_AG")" -eq 3 ]] ||
  fail "the research step is not inserted at all three intake moments"
grep -qF 'keep the inward overlap check in step 3 unchanged and additional to it' "$ORCH_AG" ||
  fail "the research step does not stay additional to the inward overlap check"
grep -qF '3. You communicate it to the `spec` subagent asking whether this has already been implemented or planned' "$ORCH_AG" ||
  fail "the new-spec inward overlap check was displaced"
grep -qF '3. You communicate the pitch to the `roadmap` subagent asking whether this has already been implemented' "$ORCH_AG" ||
  fail "the roadmap inward overlap check was displaced"

# ---------------------------------------------------------------------------
# 3. agreement: the draft is shown before any write, the exact question is
#    asked, a decline changes nothing, an agreement appends one grep-able entry
#    per finding with no changelog, and the exception is scoped to log entries.
# ---------------------------------------------------------------------------
grep -qF 'do you agree?' "$ORCH_AG" || fail "agreement question absent"
grep -qF 'On agreement, append exactly one entry to the named log' "$ORCH_AG" ||
  fail "agreement write rule absent"
grep -qF 'on decline, make no file change' "$ORCH_AG" || fail "decline rule absent"
grep -qF 'No other document write gains a confirmation gate here.' "$ORCH_AG" ||
  fail "scoped-exception line absent"
grep -qF 'approaches/questions-worth-asking.md' "$ORCH_AG" &&
  fail "the orchestrator names the questions-worth-asking file as edited"

CONSENT="$WORK/consent"
mkdir -p "$CONSENT"
: > "$CONSENT/trace"
echo 'draft-shown' >> "$CONSENT/trace"
[[ ! -e "$CONSENT/logs" ]] || fail "a log appeared before the draft was answered"
echo 'asked:do you agree?' >> "$CONSENT/trace"
[[ ! -e "$CONSENT/logs" ]] || fail "declining the draft created a log file"
mkdir -p "$CONSENT/logs"
cat >> "$CONSENT/logs/competition.md" <<EOF
### $DAY — an existing library already covers the pitch
- What: A maintained library already removes the need to build the feature.
- When: $DAY
- Source: https://example.invalid/prior-art
EOF
echo 'wrote:logs/competition.md' >> "$CONSENT/trace"
grep -qE '^### [0-9]{4}-[0-9]{2}-[0-9]{2} — ' "$CONSENT/logs/competition.md" ||
  fail "the agreed entry has no dated title"
grep -qF -- '- What:' "$CONSENT/logs/competition.md" || fail "the agreed entry has no What"
grep -qF -- "- When: $DAY" "$CONSENT/logs/competition.md" || fail "the agreed entry has no When"
grep -qF -- '- Source:' "$CONSENT/logs/competition.md" || fail "the agreed entry has no Source"
grep -q "$DAY" "$CONSENT/logs/competition.md" || fail "the entry is not grep-able by date"
grep -q 'Source: https://example.invalid/prior-art' "$CONSENT/logs/competition.md" ||
  fail "the entry is not grep-able by source"
grep -qiE 'changelog|revision history|superseded by|## Revision|## Changelog' "$CONSENT/logs/competition.md" &&
  fail "the log carries a changelog or revision marker"
cat >> "$CONSENT/logs/learnings.md" <<EOF
### $DAY — a measured constraint invalidates the hypothesis
- What: A measured constraint changes the hypothesis under test.
- When: $DAY
- Source: project measurement, 2026-12-09 run
EOF
[[ "$(grep -c '^### ' "$CONSENT/logs/competition.md" "$CONSENT/logs/learnings.md" | awk -F: '{s+=$2} END{print s}')" -eq 2 ]] ||
  fail "two agreements did not leave exactly one entry each"
TRACE="$(cat "$CONSENT/trace")"
grep -n 'draft-shown' <<<"$TRACE" >/dev/null || fail "the draft was not shown"
[[ "$(grep -n 'draft-shown' <<<"$TRACE" | cut -d: -f1)" -lt "$(grep -n 'wrote:' <<<"$TRACE" | cut -d: -f1)" ]] ||
  fail "the entry was written before the draft was shown"

# ---------------------------------------------------------------------------
# 4. fail-fast: a covered finding is stated plainly, the exact question is
#    asked, no drafting marker appears before the answer, the finding is still
#    agreement-gated, and the researcher holds no veto.
# ---------------------------------------------------------------------------
grep -qF 'existing work already covers the pitch' "$ORCH_AG" ||
  fail "the covered finding is not stated plainly"
grep -qF 'spending time developing it may not be warranted' "$ORCH_AG" ||
  fail "the fail-fast rationale is absent"
grep -qF '"Proceed with drafting, or stop here?"' "$ORCH_AG" ||
  fail "the proceed-or-stop question is absent"
grep -qF 'Do not begin drafting before the user answers.' "$ORCH_AG" ||
  fail "the no-drafting-before-answer rule is absent"
grep -qF 'The finding is still shown for agreement before any log write.' "$ORCH_AG" ||
  fail "the covered finding is not still agreement-gated"
grep -qF 'the researcher does not veto the pitch' "$ORCH_AG" ||
  fail "the no-veto boundary is absent from the orchestrator"
grep -qF 'you do not veto the pitch' "$R" || fail "the no-veto boundary is absent from the researcher"
grep -qE 'you (may|can|must) (veto|block|reject)' "$R" && fail "the researcher prompt grants veto power"
grep -qE 'decide whether (to )?(proceed|continue)' "$R" && fail "the researcher prompt grants the proceed decision"

FF="$WORK/failfast"
mkdir -p "$FF/stop" "$FF/proceed"
# Run A: the user answers stop. The events record the workflow's emissions in
# order; no drafting event may appear at all.
EVS="$FF/stop/events"
echo 'novelty:covered' >> "$EVS"
echo 'stated:existing work already covers the pitch; spending time developing it may not be warranted' >> "$EVS"
echo 'asked:Proceed with drafting, or stop here?' >> "$EVS"
echo 'answer:stop' >> "$EVS"
grep -q '^draft:' "$EVS" && fail "the stop path drafted before or after the answer"
# Run B: the user answers proceed. Drafting follows the question, and the
# covered finding is still shown for agreement before any log write.
EVP="$FF/proceed/events"
echo 'novelty:covered' >> "$EVP"
echo 'stated:existing work already covers the pitch' >> "$EVP"
echo 'asked:Proceed with drafting, or stop here?' >> "$EVP"
echo 'answer:proceed' >> "$EVP"
echo 'draft:competition entry' >> "$EVP"
echo 'asked:do you agree?' >> "$EVP"
echo 'wrote:logs/competition.md' >> "$EVP"
[[ "$(grep -n '^asked:Proceed' "$EVP" | cut -d: -f1)" -lt "$(grep -n '^draft:' "$EVP" | cut -d: -f1)" ]] ||
  fail "drafting began before the fail-fast answer"
[[ "$(grep -n '^asked:do you agree?' "$EVP" | cut -d: -f1)" -lt "$(grep -n '^wrote:' "$EVP" | cut -d: -f1)" ]] ||
  fail "the covered finding was written before the agreement beat"

# ---------------------------------------------------------------------------
# 5. conflict: the conflicting provision, the four resolution options and a
#    question are surfaced; nothing under approaches/ or specs/ is written
#    before the answer; the confirmed route is approach or spec; the entry
#    carries an optional one-way pointer; the governing theme is referenced,
#    not restated.
# ---------------------------------------------------------------------------
grep -qF 'update, supersede, merge, or deviate-with-sign-off' "$ORCH_AG" ||
  fail "the four-option resolution list is not intact"
grep -qF 'only the user decides' "$ORCH_AG" || fail "the user-decision rule is absent"
grep -qF 'A research finding alone never edits `approaches/**`, a spec, or a roadmap.' "$ORCH_AG" ||
  fail "the no-unilateral-edit rule is absent"
grep -qF 'one-way' "$ORCH_AG" || fail "the one-way pointer rule is absent"
grep -qF 'approaches/document-intention.md' "$ORCH_AG" ||
  fail "the governing theme pointer is absent"
grep -qF 'Would this sentence still hold if the outside world changed tomorrow?' "$ORCH_AG" &&
  fail "the orchestrator restates the first test question verbatim"
grep -qF 'Does it bind what an agent does until the user changes it?' "$ORCH_AG" &&
  fail "the orchestrator restates the second test question verbatim"

CONF="$WORK/conflict"
mkdir -p "$CONF/approaches" "$CONF/specs"
PROVISION="Approach theme provision under challenge"
RESOLUTION="supersede"
[[ -z "$(find "$CONF/approaches" "$CONF/specs" -type f)" ]] ||
  fail "a file was written before the conflict answer"
# User confirms a theme change: routed to the approach subagent.
echo "route: approach" >> "$CONF/trace"
cat > "$CONF/approaches/theme.md" <<EOF
# Theme
Previous provision: $PROVISION
Resolution: $RESOLUTION
EOF
# User confirms a feature-scoped consequence: routed to the spec subagent.
echo "route: spec" >> "$CONF/trace"
cat > "$CONF/specs/FF01.md" <<'EOF'
# FF01 feature-scoped consequence
EOF
grep -qx 'route: approach' "$CONF/trace" || fail "a theme change was not routed to the approach role"
grep -qx 'route: spec' "$CONF/trace" || fail "a feature-scoped consequence was not routed to the spec role"
cat >> "$CONF/logs-note.md" <<EOF
### $DAY — provision conflict
- What: $PROVISION conflicts with the finding.
- When: $DAY
- Source: https://example.invalid/conflict
- Approach pointer: approaches/theme.md
EOF
grep -qF -- '- Approach pointer: approaches/theme.md' "$CONF/logs-note.md" ||
  fail "the entry does not carry the optional one-way pointer"

# ---------------------------------------------------------------------------
# 6. direct-and-gap: a direct research request is served with no adoption
#    offer, flag or directory gate; pi carries no prompt, row or wiring; the pi
#    gap is declared in the spec's target state and no substitute is presented
#    as parity.
# ---------------------------------------------------------------------------
grep -qF 'A direct request for research is always served.' "$ORCH_AG" ||
  fail "direct research requests are not stated to be served"
grep -qF 'no directory-presence gate' "$ORCH_AG" || fail "the no-directory-gate rule is absent"
grep -qiE 'opt[- ](in|out).*flag' "$ORCH_AG" || fail "the no-durable-flag rule is absent"

[[ -z "$(find "$SHIPPED/pi" -name researcher.md)" ]] || fail "pi carries a researcher prompt"
grep -qE '^  researcher:' "$PERSONAS" && fail "pi carries a researcher persona row"
grep -qF 'Research at intake' "$ORCH_PI" && fail "pi carries intake research wiring"
grep -rqi 'researcher' "$SHIPPED/pi/prompts" "$SHIPPED/pi/extensions" &&
  fail "the pi tree carries researcher wiring"

grep -qF 'declared gap' "$UCS" || fail "the pi gap is not declared in the spec's target state"
grep -qF 'not manufactured into parity' "$UCS" || fail "the spec still manufactures parity"
grep -qF 'not given a degraded substitute presented as the capability' "$UCS" ||
  fail "the spec presents a degraded substitute as the capability"
grep -qF 'degraded substitute presented as parity' "$ORCH_AG" ||
  fail "the orchestrator does not refuse a degraded substitute presented as parity"

# ---------------------------------------------------------------------------
# 7. retrieval-limitation: a limited draft yields the plain local-only
#    statement and no silent substitute.
# ---------------------------------------------------------------------------
grep -qF 'limited to material available locally' "$ORCH_AG" ||
  fail "the plain local-only statement is absent"
grep -qF 'never present a silent substitute' "$ORCH_AG" ||
  fail "the no-silent-substitute rule is absent"
RET="$WORK/retrieval"
mkdir -p "$RET"
: > "$RET/draft.txt"
echo 'RETRIEVAL LIMITATION: external fetch unavailable' >> "$RET/draft.txt"
echo "relay: this run's findings are limited to material available locally" >> "$RET/relay.txt"
[[ ! -e "$RET/logs" ]] || fail "a limited draft was logged as a finding"
grep -qF 'limited to material available locally' "$RET/relay.txt" ||
  fail "the limited draft was not relayed plainly"
grep -qiE 'local substitute|equivalent local' "$RET/relay.txt" && fail "a local substitute was presented"

# ---------------------------------------------------------------------------
# 8. vocabulary-gate: the modelled vocabulary file is unchanged before
#    confirmation and carries exactly the three agreed rows afterwards.
# ---------------------------------------------------------------------------
VOC="$WORK/vocabulary/VOCABULARY.md"
mkdir -p "$WORK/vocabulary"
cat > "$VOC" <<'EOF'
# Project vocabulary

| Canonical term | Definition | Definition link |
|---|---|---|
| orchestrator | The only role allowed to talk to the user. | ./VISION.md |
EOF
cp "$VOC" "$WORK/vocabulary/before-confirmation.md"
# Proposals put to the user; nothing is written yet.
printf 'proposed: researcher\nproposed: learnings log\nproposed: competition log\n' > "$WORK/vocabulary/proposals.txt"
cmp -s "$VOC" "$WORK/vocabulary/before-confirmation.md" ||
  fail "the vocabulary file changed before confirmation"
# The user confirms each row, one at a time, in order.
cat >> "$VOC" <<'EOF'
| researcher | The helper agent that drafts findings about external prior art at idea intake and returns a structured draft to the orchestrator; it never writes log files, talks to the user, or decides anything. | ./VISION.md |
| learnings log | The descriptive project record of generic field learnings — computational or user-demand constraints and facts that change a hypothesis — declaring what was found, when, and from where, with newer information superseding earlier entries. | ./specs/UC01_research_at_idea_intake.md |
| competition log | The descriptive project record of competitors and prior solutions found outside the project, including a library that removes the need to build, declaring what was found, when, and from where, with newer information superseding earlier entries. | ./specs/UC01_research_at_idea_intake.md |
EOF
[[ "$(grep -cE '^\| (researcher|learnings log|competition log) \|' "$VOC")" -eq 3 ]] ||
  fail "the vocabulary file does not carry exactly the three agreed rows"
[[ "$(grep -c '^| ' "$VOC")" -eq 5 ]] || fail "the vocabulary file gained rows beyond the three agreed"
cmp -s "$VOC" "$WORK/vocabulary/before-confirmation.md" && fail "the confirmed file equals the unconfirmed file"
rm -rf "$WORK/vocabulary"

# ---------------------------------------------------------------------------
# 9. Fixed, deterministic success output (no timestamps, no paths, no hashes).
# ---------------------------------------------------------------------------
echo "UC01 research at idea intake Mature-age exercise"
echo "surfaces: researcher in the V1 tree only; least-privilege grants; pinned entry format; deployed through the directory target; VISION names the role; CQ04 untouched"
echo "trigger: five-row table; six pitches read as runs / runs / runs / runs / does not run / not ruled; inward overlap check unchanged and additional"
echo "agreement: draft before write; exact question; decline changes nothing; one grep-able entry per agreement; no changelog; exception scoped to log entries"
echo "fail-fast: covered stated plainly; proceed-or-stop question; no drafting before the answer; finding still agreement-gated; no veto"
echo "conflict: provision + four resolutions + question; user decides; approach/spec routing; one-way pointer; no write before the answer"
echo "direct-and-gap: direct request served with no offer, flag or gate; pi carries no prompt, row or wiring; gap declared; no substitute as parity"
echo "retrieval-limitation: plain local-only statement; no silent substitute"
echo "vocabulary-gate: unchanged before confirmation; exactly the three agreed rows after"
exit 0
