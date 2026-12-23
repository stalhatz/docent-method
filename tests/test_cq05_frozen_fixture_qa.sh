#!/usr/bin/env bash
# CQ05 frozen-fixture QA harness: recreate / auto-run / auto-check / verdict.
#
# Plain summary: this script builds a fresh copy of the toy to-do app at each
# covered age, runs the listed toy actions inside each copy, compares what
# happened against the saved answers, and reports per-age pass/fail plus what
# mismatched plus which age — so the approve-or-fix decision is informed.
# On fail the agent fixes the shipped behaviour rather than committing over
# the failure. Forcing a commit over a failure stays possible (explicit
# override, never the normal flow); nothing here blocks any write or commit.
#
# Decision log (plan Step 0):
# - Q2 CLOSED on locked option 1 (per-age checks + saved answers): one
#   executable per covered age, 0 on match / non-zero on mismatch, a single
#   MISMATCH: line naming the age and the divergence, golden-stdout
#   comparison. No alternatives, no reopening.
# - Q1 OPEN, recommended default taken: the harness author authors and owns
#   the three instances where they live (tests/fixtures/cq05/); re-pin an
#   existing age to track evolved shipped behaviour (recorded justification),
#   add a fourth pin only with a named consumer moment none of the three can
#   serve, retire a stale pin only when its moment is gone.
# - Q3 OPEN, recommended default taken: verdict travels through command
#   output with the minimal shape (per-age pass/fail + exercised-account +
#   mismatch/age on failure); optional file copy.
# - SO04 bounded extension (plan Step 5): exercise owners are now a registry
#   (owner | covered ages | executable prefix | description). CQ03 keeps
#   developed+mature; SO04 adds init. recreate() also pins skills/ under
#   shipped/skills so selection-skill exercises read the real shipped text.
#   The CQ05 contract (one executable per covered age, single MISMATCH: line,
#   golden-stdout comparison, per-age report, no blocking gate) is unchanged.
#   This mechanism extension stays inside SO04 and is flagged for the future
#   testing roadmap (CQ05 section 8 coherence touchpoint); no TI spec created.
# - NS01 bounded extension (plan Step 6): a third owner row (NS01) covers the
#   Mature age with its own executable+golden. The exercise asserts the shared
#   session skill (single copy), the two in-scope child/versionner/permission
#   deltas, and the two-variant parity surface. No new
#   age is added; extra material is created at runtime under the fixture's own
#   ns01-work/ scratch, so the CQ05 contract and the existing shape budgets are
#   unchanged.
# - VS01 bounded extension (plan Step 6): a fourth owner row (VS01) covers the
#   Mature age with its own executable+golden. The exercise asserts the versionner
#   role contract x2 in the surviving variant trees (bump policy, CONTRIBUTING.md
#   reading, freeze preserved, session exemption x2) and the coordinator duties
#   in the two coordinator-bearing trees (hardened closing beat, version-file
#   and CONTRIBUTING.md ownership, safety net). No new age is added; the
#   managed-project material (version
#   convention, version artifact, working test suite, real git) is created at
#   runtime under the fixture's own vs01-work/ scratch, so the CQ05 contract and
#   the existing shape budgets are unchanged. This mechanism extension stays
#   inside VS01 and is flagged for the future testing roadmap (CQ05 section 8
#   coherence touchpoint); no TI spec created.
# - VS02 bounded extension (plan Step 7): a fifth owner row (VS02) covers the
#   Mature age with its own executable+golden. The exercise asserts the role
#   contract x2 (landing duties, branch-commit mode rename), the orchestrator
#   duties x2 (spec/<CODE> entry beat, landing bump authoring, conflict orders,
#   safety net re-targeted), the shared skill's NS01 accept beat re-scoped to
#   squash, builder denies intact over the surviving trees, and the spec's
#   real-git QA beats 1-12. No new age is added;
#   runtime material lives under the fixture's own vs02-work/ scratch, so the
#   CQ05 contract (one executable per covered age, single MISMATCH: line,
#   golden-stdout comparison, no blocking gate) and the existing shape budgets
#   are unchanged. The designed-red fix for the session->branch mode rename is
#   the two presence-grep token swaps recorded in the ns01/vs01 exercises
#   (goldens byte-identical, success stdout unchanged). This mechanism extension
#   stays inside VS02 and is flagged for the future testing roadmap (CQ05
#   section 8 coherence touchpoint); no TI spec created.
# - AG03 bounded extension (plan Step 7): a sixth owner row (AG03) covers the
#   Mature age with its own executable+golden. The exercise asserts the new
#   role's grant shape (broad shell, zero write/edit, web denied, the eleven
#   history-writing refusals strictly after the wildcard), the two delegating
#   roles' narrowing over the OpenCode variant's own tree, the de-named quality
#   directive, a de-naming group over that same tree, a declared-gap group that
#   asserts only what holds before AND after the pi-side de-naming spec, the two
#   unchanged roles, and a deterministic cascade model over real test material
#   (documented invocation, discovery by running, the one-pointer-line
#   intervention, the four confusers, the three cannot-answer reports). The
#   init age has no tests to run and nothing to document, so the consumer
#   moment is the mature age only. No new age is added; runtime material lives
#   under the fixture's own ag03-work/ scratch, so the CQ05 contract (one
#   executable per covered age, single MISMATCH: line, golden-stdout
#   comparison, no blocking gate) and the existing shape budgets are unchanged.
#   The new repository-owned permission suite
#   (tests/test_ag03_opencode_permissions.cjs) is deliberately NOT invoked from
#   here: wiring a second mechanism in would need the t4 audit filter extended,
#   and that suite runs standalone. This mechanism extension stays inside AG03
#   and is flagged for the future testing roadmap (CQ05 section 8 coherence
#   touchpoint); no TI spec created.
# - AG03 suite-discovery amendment (2026-10-07): the AG03 exercise's
#   real-material group is re-modelled at SUITE level rather than project level,
#   and the golden GAINS lines rather than having any relaxed. What changed:
#   the cascade now ends in a list of suites and discovery is lazy, so project A
#   documents TWO suites and serves only the requested one (asserted against a
#   new execution trace, not against a promise); the report shape is six parts,
#   carrying which suite was run; the fourth cannot-answer condition exists,
#   and project F is NEW — two real documented suites with a request naming a
#   third that does not exist, answered with no such suite and what there is,
#   with no runner executed at all; project G is NEW — exactly one real suite and
#   nothing documented, whose suite map is ONE row with no second tier named,
#   which is what QA items 5 and 7 each need and no other project supplies.
#   Project B's recording is now a suite-map TABLE, and its row count is asserted
#   as an invariant — rows equal the suites the report named — rather than as a
#   number. Project C's documentation now names several suites and the
#   intervention is still one pointer line and no map. Project E stays at three
#   reports: the missing-suite case is project F's to carry, not a fourth bullet
#   folded into E.
#   ONE PIN WAS FLIPPED, and it is named here: the fragment
#   'TESTING.md` recording the invocation' no longer matches, because the duty
#   changed shape by ruling from recording one invocation to recording a suite
#   map. It is replaced by the suite-map duty — a legitimate flip, recorded
#   here, at the pin itself in the exercise, and NOT a weakened check: a new t7
#   case reverts the shipped orchestrator to the single-invocation form and
#   requires this exercise to go red, which is what proves the flipped pin
#   still bites rather than having merely been deleted. A second new t7 case
#   deletes the newly added fourth cannot-answer bullet and requires the same.
#   Unchanged contract: one executable per covered age, a single MISMATCH: line,
#   golden-stdout comparison, no blocking gate, no new age, and all new project
#   material written at run time under ag03-work/, so the shape budgets and
#   PIN.hashes are untouched.
# - AG05 bounded extension (plan Step 6): a seventh owner row (AG05) covers the
#   Mature age with its own executable+golden. The exercise asserts the new qa
#   role's D1 permission shape and body headings byte-identically in the two
#   orchestrated trees, the orchestrator's once-stated QA directive with its
#   post-testing gap analysis and act-on-report duty, the re-scoped step-12 and
#   verdict-routing lines in the orchestrated trees with the declared-gap tree
#   verbatim, the absence of any QA section or AG05 delta in both spec
#   prompts, and the declared-gap tree clean of every delta. Its real-material
#   group models a checklist built from the bounded, numbered list the
#   orchestrator hands, a verifier stub returning a detailed report with a
#   genuine finding (never a canned all-good), two transport modes, a memory-file
#   watcher, a git-diff watcher and an execution trace over all thirteen QA
#   cases. No new age is
#   added; runtime material lives under the fixture's own ag05-work/ scratch,
#   so the CQ05 contract (one executable per covered age, single MISMATCH: line,
#   golden-stdout comparison, no blocking gate) and the shape budgets are
#   unchanged. This mechanism extension stays inside AG05 and is flagged for
#   the future testing roadmap (CQ05 section 8 coherence touchpoint); no TI
#   spec created.
# - AG05 re-pins (plan Step 7, legitimate flips, recorded): VS02's step-12 pin
#   is split — the autonomous QA line is asserted in the orchestrated tree and
#   the old user-run line verbatim in pi; AG03's step-12 and verdict-routing
#   pins are likewise split. The four byte-comparison regions in the VS02
#   exercise (landing block, version-contract block, entry beat, step 15) are
#   untouched — the new QA directive sits before Version contract. Each flip is
#   proved to bite by a t7 case that reverts the orchestrated line and requires
#   the owning exercise red, so neither pin was weakened or deleted.
# - AG06 bounded extension (plan Step 5): an eighth owner row (AG06) covers the
#   Mature age with its own executable+golden. The exercise asserts the active
#   interpreter's minimal two-part verifier request with its safety rationale,
#   the request-only revision duties with silent minimal-effect handling, the
#   within-delegation resume loop, the orchestrator's hypothesis-check directive
#   with refeed/escalate, the command transport with the deny-list floor and
#   the verifier's output contract pinned in the verifier's own provisioning
#   (no verifier-side floor in either shipped config), and the declared-gap
#   tree clean of every delta.
#   Its real-material group models a resumable verifier command returning a
#   genuine finding, misunderstanding correction by request revision, a silent
#   minimal-effect workaround, faithful relay, refeed with a fresh session id,
#   a git-diff watcher, a memory-file watcher, a missing-binary unavailable
#   declaration with its checklist handback routed by the orchestrator into
#   human-run manual QA (the fluid manual fallback), the safety-policy pin,
#   tester separation and deployment. It
#   carries twelve QA cases plus five negative proofs. No new age is added;
#   runtime material lives under the fixture's own ag06-work/ scratch, so the
#   CQ05 contract and the shape budgets are unchanged. This mechanism extension
#   stays inside AG06 and is flagged for the future testing roadmap (CQ05
#   section 8 coherence touchpoint); no TI spec created.
# - AG06 re-pins (plan Step 7, legitimate flips, recorded): the AG05 exercise's
#   qa.md transport/permission/heading pins flip to the new shipped idiom —
#   scalar bash:deny to the narrow qa-verifier grant block, the two renamed
#   headings, and the MCP/copy-paste/deployment-config markers to command-
#   transport markers. Each flip is recorded inline at the pin and proved to
#   bite by a t7 case that reverts the shipped file and requires AG05 red; the
#   AG05 golden is byte-identical and its described system otherwise stands.
# - AG06 correction (2026-11-21, round-3 QA evidence): two enforced absolutes
#   pinned in the AG06 exercise — the bridge never solicits a verdict,
#   assessment or overall judgement from the verifier (the request asks for
#   findings, never for judgement; a verifier-authored verdict in the relayed
#   report is a provisioning defect the orchestrator catches, and soliciting
#   one is the bridge causing it), and an interrupted verifier invocation with
#   an observable session identifier is resumed with the remaining or revised
#   list rather than restarted from zero. Both pins are additive: no existing
#   pin flipped, no assertion was disturbed, and both goldens are
#   byte-identical. Each new pin is proved to bite by a t7 negative.
# - AG09 bounded extension (plan Step 6): a ninth owner row (AG09) covers the
#   Mature age with its own executable+golden. The exercise asserts the two
#   shipped qa.md prompts byte-identically with the write/edit deny-all, the
#   wildcard bash deny plus BOTH the qa-verifier and qa-restore grants, the new
#   post-call cleanup section (four ordered parts, no keep set, full snapshot,
#   named outcome), the additive re-scoping of the never-writes absolute with
#   the pinned AG05/AG06 markers byte-stable, and the declared-gap tree clean.
#   Its real-material group models the meta-side verifier standing identity and
#   qa-restore helper with fixture-local stand-ins (stated explicitly in the
#   exercise): a directed install lands build/ and *-egg-info/ under /tmp with
#   none in the project; a full content baseline detects/lists/restores an
#   untracked ignored artifact that version-control state alone would miss;
#   modified and deleted tracked files are restored while the genuine finding
#   is relayed unchanged; a harmless extra file and a changed mode are reverted
#   with no keep set and an authoring request is declined; an unwritable path
#   yields the named cleanup-incomplete outcome with options and a call to
#   action to the orchestrator, which decides while the bridge never contacts
#   the human; both variants carry identical prompts under a scrubbed env. A
#   git-diff watcher and an execution trace close the group. No new age is
#   added; runtime material lives under the fixture's own ag09-work/ scratch,
#   so the CQ05 contract (one executable per covered age, single MISMATCH: line,
#   golden-stdout comparison, no blocking gate) and the shape budgets are
#   unchanged. Five content-separation negatives (one per QA item 6-9 plus the
#   authoring-denial case) each mutate a throwaway fixture's qa.md, flip AG09
#   red with a single MISMATCH: mature line and restore it green; the real
#   repository is never mutated. This mechanism extension stays inside AG09
#   and is flagged for the future testing roadmap (CQ05 section 8 coherence
#   touchpoint); no TI spec created.
# - V2 solo-tree re-scope (recorded; V1 retired by CQ08 on 2026-12-09): once V2
#   became the sole OpenCode tree, the byte-identity and contract-conformance
#   assertions that AG05/AG06/AG09 and t5 held across two OpenCode trees were
#   reduced to assertions over the single opencode_v2 tree — never for
#   byte-identity with a deleted baseline. The parity pair is now
#   (opencode_v2, pi). The t1 cross-variant checks compare exercise stdout, which
#   stays variant-independent because every exercise reads all shipped trees
#   regardless of VARIANT.
# - AG11 V2 re-scope (2026-12-08, legitimate flips, recorded): on the OpenCode
#   track the bridge's two shell-helper grants became two plugin-registered
#   tools scoped to the qa role, so the qa prompt converts all-or-nothing to
#   native `permissions` and the orchestrator's QA-path wording names the tools.
#   Three flips follow, each recorded rather than silently applied:
#   (a) t5's cross-tree byte-identity proof retired with the V1 tree; the
#       surviving single-tree content is asserted by the AG05/AG06/AG09 exercises
#       and by the AG10 test instead.
#   (b) The AG05/AG06/AG09 exercises keep every surviving assertion and the
#       native V2 content assertions (native permissions, both tool allows, no
#       helper grant, the tool names in the body and cleanup section) that print
#       nothing on success, so every golden stays byte-identical.
#   (c) The AG05/AG06/AG09 registry descriptions below describe the single
#       opencode_v2 tree; descriptions are not golden-compared.
#   No surviving assertion, golden, fixture age or exercise output line changed.
# - AG12 bounded extension (2026-12-10, positive shipping boundary): the AG06
#   exercise now requires the V2 configuration's readability and asserts the
#   QA-tools plugin registration with both typed-tool global denies; the V1 root
#   config is deleted by CQ08, so no conditional on it survives. The verifier's
#   shell deny-list floor stays in its own provisioning and does not ship. The
#   qa9-safety-pinned and qa12-deployment lines are APPENDED, not rewritten: every
#   prior clause is retained verbatim and the positive truth is added. No existing
#   check, golden, age, recreate() copy, owner description or t7 negative is
#   weakened; the golden lines stay byte-identical to the exercise output, which
#   prints nothing on success.
# - SO08 bounded extension (plan Step 8): a tenth owner row (SO08) covers the
#   Mature age with its own executable+golden. The exercise asserts the early
#   write-back clause is absent across the six prompt files and the shared
#   skill, the major-repercussions criterion is present exactly once in all
#   seven surfaces with the byte-stable step-9 consultation line and the other
#   named clauses intact, and a real managed-project fixture with four seeded
#   discoveries shows no spec edit during iteration and exactly one late
#   consolidation in both the interactive and the unattended path. No new age
#   is added; runtime material lives under the fixture's own so08-work/ scratch,
#   so the CQ05 contract (one executable per covered age, single MISMATCH: line,
#   golden-stdout comparison, no blocking gate) and the shape budgets are
#   unchanged. Eight negative proofs (restored early clauses in the two
#   orchestrators, two children and the skill; removed criterion tokens; a
#   changed consultation line; a tampered golden) each flip SO08 red with a
#   single MISMATCH: mature line and restore it green; the real repository is
#   never mutated. This mechanism extension stays inside SO08 and is flagged
#   for the future testing roadmap (CQ05 section 8 coherence touchpoint); no TI
#   spec created.
# - NS02 bounded extension (plan Step 6): eleventh owner row (NS02) covers the
#   Mature age with its own executable+golden. The exercise asserts the
#   two-condition count and removed-bullet absence in three children, the
#   removed-sentence absence in the single shared skill with its section-5
#   paragraph and section-4 park mechanism byte-stable, the single shared copy,
#   three blocker dispositions (consolidate, user-question park,
#   unsatisfiable-implementation park), and cross-variant parity. No new age is
#   added; runtime material lives under the fixture's own ns02-work/ scratch,
#   so the CQ05 contract and shape budgets are unchanged. No TI spec is created;
#   no existing golden is weakened or deleted.
# - UC01 bounded extension (plan Step 6): twelfth owner row (UC01) covers the
#   Mature age with its own executable+golden. The exercise asserts the
#   read/fetch-only researcher prompt with its least-privilege grants and pinned
#   entry format in the opencode_v2 tree (CQ08 carried the prompt there from the
#   retired V1 tree), the directory-target deployment of the prompt, the
#   orchestrator's Research at intake directive (five-row trigger table read by a
#   six-pitch model, agreement relay asking "do you agree?" before any log write,
#   fail-fast on a covered finding, four-option conflict routing with a one-way
#   pointer, a plain retrieval limitation), the scoped agreement exception, the
#   declared pi gap, and a modelled vocabulary gate.
#   No new age is added. recreate() also ships VISION.md plus the UC01 and CQ04
#   spec files, so the role-list and untouched-spec claims are asserted against
#   real text; nothing is seeded into the repository and the existing goldens
#   stay byte-identical. This mechanism extension stays inside UC01 and is
#   flagged for the future testing roadmap (CQ05 section 8 coherence
#   touchpoint); no TI spec created.
# - AG14 bounded extension (plan Step 6): a thirteenth owner row (AG14)
#   covers the Mature age with its own executable+golden. The exercise
#   asserts the bridge recovery directives, the cleanup-on-termination
#   duty with incomplete precedence, the shared attempts budget, the
#   named-outcome families and the orchestrator's named-outcome actions
#   in the shipped opencode_v2 prompts, and models QA legs 1-9 (plus the
#   3b/3c, 6c and truncation sub-legs) over fixture-local stand-ins for
#   the meta-side wrapper, restore helper and verifier backend, with
#   switch-driven bridge/orchestrator models so a shipped-prompt mutation
#   flips modelled behaviour. Two recorded flips follow, each proved to
#   bite by a t7 negative: the AG06 exercise's always-resume marker block
#   is re-scoped to AG14's bounded-resume wording (golden byte-identical),
#   and the AG06 fresh-restart t7 mutation target moves to the new
#   bounded-resume pin. The AG09 cleanup markers are preserved by the
#   AG14 prompt wording and verified green unchanged. Ten content-
#   separation negatives (N1-N10) each flip AG14 red with a single
#   MISMATCH: mature line and restore it green. No new age, mechanism
#   change or golden weakening is introduced; this mechanism extension
#   stays inside AG14 and is flagged for the future testing roadmap
#   (CQ05 section 8 coherence touchpoint); no TI spec created.
# - VS04 bounded extension (plan Step 7): a fourteenth owner row (VS04)
#   covers the Mature age with its own executable+golden. The exercise
#   asserts the planning-document refresh duty on the seven shipped
#   surfaces: both orchestrators with the ordered bump kind -> refresh ->
#   version bump -> squash beat and the version-contract route (the
#   exceptional direct commit carries it too), the single shared session
#   skill's accept beat with the discard no-touch rule, both roadmap prompts
#   with the bounded three-tier refresh, and both project-planner prompts
#   with the bounded plan refresh; their cross-tree byte identity; the
#   step-14 discovery lines pinned verbatim with the flag semantics
#   byte-stable; the positive/minimal wording with the design-time
#   disambiguations absent from every added block; and the child prompts
#   free of the duty. Then a real-git walk over a seeded managed project:
#   member, mention-only, already-correct and unreferenced roadmaps, a
#   project plan (the refreshed documents cite no commit hash), the four
#   existence combinations, the never-ask flags present and untouched, and
#   the refresh edits as branch commits riding the landing squash with no
#   bump, marker or tag of their own. No new age;
#   runtime material lives under vs04-work/. The CQ05 contract and shape
#   budgets are unchanged; no TI spec created.
#
# Pre-flight inventory (plan Step 0, verified at build time):
# - Variant trees reproduced identically across: opencode_v2 (the OpenCode
#   variant) and pi (the declared-gap variant), with skills and the runtime
#   config opencode_v2.jsonc. t1 runs every owner against both and t7 proves each
#   shipped copy is read.
# - make_fixture() per-case copy precedent: tests/test_deployAgentSystem.sh L30.
# - piPkgDir ordered resolution chain precedent: pi/test.cjs (override first,
#   then package-path lookup, then global-root lookup, single stderr error).
# - MC01 gating baseline: no MC01 lines present in the OpenCode orchestrator
#   (nothing to preserve beyond not adding any).
# - Step-12 baselines: AG05 re-scopes the step-12 and verdict-routing lines in
#   the OpenCode orchestrator (opencode_v2) to the autonomous QA path; the
#   declared-gap variant (pi/prompts/orchestrator.md L48 + L49) keeps both lines
#   verbatim. The AG05 exercise asserts the split; the VS02 and AG03 exercises
#   were re-pinned to assert the new lines in the OpenCode tree and the old lines
#   verbatim in pi.
# - AG06 byte-stability: the step-12 and verdict-routing lines stay byte-stable
#   in the OpenCode orchestrator and in pi. The new QA hypothesis-check directive
#   is a single subsection placed between the QA directive and Version contract,
#   outside the byte-compared regions (landing block, version-contract block,
#   entry beat, step 15), so VS02/AG03 pins are intact.
# - Builder shape baseline: Red-Green-Refactor unit/integration only, no
#   auto-built E2E (both builder.md files: opencode_v2 and pi).
#
# Usage:
#   bash tests/test_cq05_frozen_fixture_qa.sh            # verdict run (default)
#   bash tests/test_cq05_frozen_fixture_qa.sh --selfcheck # verification battery
#   bash tests/test_cq05_frozen_fixture_qa.sh --recreate <age> <dir>
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$SCRIPT_DIR")"
FIXDIR="$REPO/tests/fixtures/cq05"
EXDIR="$FIXDIR/exercises"
HARNESS="$REPO/tests/test_cq05_frozen_fixture_qa.sh"

# Ages available as pins; ages each exercise owner covers (owner's choice, 1-3).
ALL_AGES="init developed mature"

# Owner registry: one row per exercise owner. Pipe-separated fields:
#   owner-id | covered ages | executable prefix | description
# The executable for OWNER covering AGE is "$EXDIR/${prefix}_${age}.sh"; its
# saved answer is the same path with .golden. Owners select the ages they cover
# (CQ05 section 3); covering all three is never required.
# Shipped trees reproduced: opencode_v2 (the OpenCode variant), pi, skills, and
#   the QA tools plugin (opencode_v2_plugin), plus the runtime config
#   opencode_v2.jsonc (AG06) so the absence of a verifier-side floor can be
#   asserted in-fixture. recreate() also ships deployAgentSystem.sh, VISION.md,
#   and the UC01 and CQ04 spec files.
# Every owner runs against the single OpenCode tree and pi; t7 proves each shipped
# copy is read.
# UC01 (the twelfth row) covers only the Mature age: the researcher prompt, the
# intake directive and the modelled agreement gate are read from the shipped
# opencode_v2 tree, so the row's summary is variant-independent.
OWNER_REGISTRY="\
CQ03|developed mature|cq03_stub|CQ03 permissions via toy (add/list --tag filter, deny edit) through portable resolution
SO04|init|so04_maturity|SO04 spec maturity score drafting, selection, and implementation freeze (creation-time)
NS01|mature|ns01_session|NS01 non-interactive session: shared skill, x2 in-scope child/versionner/permission deltas, four-axis selection (5 specs -> 2 admitted), git-only run, terminal marks, session notes, suppression, park, resume
VS01|mature|vs01_contract|VS01 commit contract: role contract x2 (bump policy, CONTRIBUTING.md reading, freeze preserved, session exemption x2); coordinator duties x2 (hardening, version-file/CONTRIBUTING.md ownership, safety net)
VS02|mature|vs02_landing|VS02 spec branch landing: role duties x2 (squash landing, highest-wins bump, coherence on full branch diff, conflict surfacing, selective staging, branch-commit mode rename); orchestrator duties x2 (spec/<CODE> opening, landing bump authoring, conflict orders, safety net re-targeted); NS01 accept beat re-scoped to squash in the shared skill; real-git beats 1-12
AG03|mature|ag03_tester|AG03 tester role: broad shell + zero write/edit + web denied, eleven history-writing refusals after the wildcard; orchestrator runner/harness grants stripped and the quality directive de-named to the tester; child runner grants stripped and its verification beat re-pointed; the OpenCode tree asserted free of this repository's private harness name; pi asserted clean of every delta; suite-level cascade (a list of suites, lazy discovery, six-part report naming the suite run, four cannot-answer conditions), the suite-map recording with no invented row, and real projects serving one requested suite, answering a missing suite without a substitute, and recording a one-row map with no second tier
AG05|mature|ag05_qa_bridge|AG05 QA bridge role: qa.md in the OpenCode tree carrying the AG11 native-permission and scoped-tool content and every body heading; the once-stated orchestrator QA directive with the post-testing gap analysis and act-on-report; re-scoped step-12 and verdict-routing lines in the OpenCode tree with the declared-gap tree verbatim; absence of any QA section or AG05 delta in both spec prompts; declared-gap tree clean of every delta; deterministic model over a bounded handed numbered list, a genuine-finding verifier stub, two transports, a memory watcher, a git-diff watcher and an execution trace over all thirteen QA cases
AG06|mature|ag06_active_qa|AG06 active QA interpretation: qa.md in the OpenCode tree carrying the AG11 scoped-tool content, the minimal two-part verifier request with its bounded identity and safety rationale, the active-interpreter request-revision duties with silent minimal-effect handling, the within-delegation resume loop and bounded absolutes, the two enforced absolutes (the bridge never solicits a verdict from the verifier — findings, never judgement — and an interrupted verifier invocation with an observable session identifier is resumed with the remaining or revised list, never restarted from zero), and the fluid manual fallback (the unavailable declaration hands back the bounded, numbered list as the sanctioned degraded path); the orchestrator hypothesis-check directive with refeed/escalate over the handed list and the manual-fallback directive routing the person into human-run manual QA with the orchestrator's handed list returned, both placed outside byte-compared regions; the deny-list floor and output contract pinned in the verifier's own provisioning and no verifier-side floor in the config; declared-gap tree clean of every delta; deterministic model over a resumable verifier command with a genuine finding, misunderstanding correction, silent workaround, faithful relay, fresh-session refeed, git-diff/memory watchers, missing-binary unavailable with checklist handback and manual-run routing, safety pin, tester separation and deployment over twelve QA cases plus five negative proofs
AG09|mature|ag09_containment|AG09 verifier containment without the floor: qa.md in the OpenCode tree with the AG11 native cleanup content (write/edit deny-all, shell deny-all, both scoped tools allowed), the post-call cleanup section (four ordered parts, no keep set, full snapshot, named outcome), the additive never-writes re-scoping with pinned AG05/AG06 markers byte-stable, and the declared-gap tree clean; deterministic model over a real mature to-do fixture with fixture-local stand-ins for the meta-side verifier identity and qa-restore helper: directed install into /tmp with no project artifacts, full-baseline detection/restore of an untracked ignored artifact, modified+deleted tracked files restored with the finding relayed unchanged, no-keep-set reversion of an extra file and a mode with an authoring request declined, an unwritable path yielding the named cleanup-incomplete outcome with options and orchestrator call to action, both trees identical under a scrubbed env, plus a git-diff watcher and execution trace over twelve QA cases and five content-separation negatives
SO08|mature|so08_writeback|SO08 late spec write-back: early clause absent in 2 orchestrators + 2 children + shared skill, major-repercussions criterion present in all 5, step-9 consultation byte-stable, four seeded discoveries with one late consolidation in both paths, cross-variant identical outcomes
NS02|mature|ns02_park_removal|NS02 park condition removal: exactly-two count and removed amendment bullet absent in 2 session children with two surviving bullets and surrounding sentences byte-stable; major-oversight park sentence absent from the single shared skill with section 5 paragraph and section 4 park mechanism byte-stable; three blocker dispositions (consolidate, user-question park, unsatisfiable-implementation park); cross-variant identical outcomes
UC01|mature|uc01_research|UC01 research at idea intake: trigger table, least-privilege draft, agreement relay and lazy logs, fail-fast, conflict routing, declared pi gap
AG14|mature|ag14_recovery|AG14 interrupted delegation recovery: cleanup on every classified termination with incomplete precedence and restored-tree automation, known-dead discard with bounded resume then fresh (two-cycle and wedged-resume sub-legs), the shared five-call attempts budget on transient endings, stop-not-undone with signal recording, provisioning defect distinct from genuinely-absent unavailable with handback blocked, usage-error and residual families, partial output labelled byte-identical and never a report, no-transport-leak outcome sweep with orchestrator-authority trace audit, bridge-dead stranded-snapshot residual with no adoption, declared pi gap clean; switch-driven models over fixture-local stand-ins for the wrapper, restore helper and verifier backend, legs 1-9 plus sub-legs and ten content-separation negatives (N1-N10)
VS04|mature|vs04_planning_refresh|VS04 planning-document refresh at landing: refresh duty x2 orchestrators + shared skill accept beat, ordered bump kind -> refresh -> version bump -> squash; three-tier roadmap pass (member full, mention verify-and-correct, unreferenced no work) and bounded plan refresh; wording positive/minimal with design-time disambiguations absent; real-git walk of member/mention/already-correct/unreferenced refreshes, independent documents, branch-commit routing inside the squash; discovery lines and flag semantics byte-stable"

# Print the ids of every registered owner, one per line.
owner_ids() {
  local row
  while IFS= read -r row; do
    printf '%s\n' "${row%%|*}"
  done <<< "$OWNER_REGISTRY"
}

# Print field IDX (1=id, 2=ages, 3=prefix, 4=description) of OWNER.
owner_field() {
  local want="$1" idx="$2" row i f
  while IFS= read -r row; do
    [[ "${row%%|*}" == "$want" ]] || continue
    i=1
    local IFS='|'
    for f in $row; do
      if [[ "$i" -eq "$idx" ]]; then
        printf '%s' "$f"
        return 0
      fi
      i=$((i + 1))
    done
  done <<< "$OWNER_REGISTRY"
  return 1
}

# Scrub list: ambient values the in-fixture run must never read.
# - PI_PKG_DIR: install-location override (pi precedent)
# - CQ05_LOADER_DIR: fixture loader override (must stay fixture-relative)
# - HOME: redirected into the fixture
# - PWD/OLDPWD and the invoking checkout path: never read; the run resolves
#   everything relative to FIXTURE_ROOT.
scrubbed_env() {
  unset PI_PKG_DIR CQ05_LOADER_DIR
  export HOME="$1/home"
}

# Recreate a full-copy fixture of AGE at DEST.
# Full copy is the default: toy code + toy lifecycle docs where present at
# that age + pinned shipped trees for every variant under test.
recreate() {
  local age="$1" dest="$2"
  rm -rf "$dest"
  mkdir -p "$dest/shipped" "$dest/home"
  cp -r "$FIXDIR/$age" "$dest/toy"
  cp -r "$REPO/opencode_v2" "$dest/shipped/opencode_v2"
  cp -r "$REPO/opencode_v2_plugin" "$dest/shipped/opencode_v2_plugin"
  cp -r "$REPO/pi" "$dest/shipped/pi"
  cp -r "$REPO/skills" "$dest/shipped/skills"
  # AG06: the runtime configs ship with the role so the exercise can assert the
  # absence of a verifier-side floor from inside the fixture. Not hashed.
  cp "$REPO/opencode_v2.jsonc" "$dest/shipped/opencode_v2.jsonc"
  cp "$REPO/deployAgentSystem.sh" "$dest/shipped/deployAgentSystem.sh"
  # UC01: the shipped role list and the two spec files the UC01 exercise reads,
  # so the VISION role-list and untouched-spec claims are asserted against real
  # text rather than against nothing. Not hashed (they are not toy inputs).
  cp "$REPO/VISION.md" "$dest/shipped/VISION.md"
  mkdir -p "$dest/shipped/specs/code_quality"
  cp "$REPO/specs/UC01_research_at_idea_intake.md" "$dest/shipped/specs/UC01_research_at_idea_intake.md"
  cp "$REPO/specs/code_quality/CQ04_prompt_single_source_of_truth.md" "$dest/shipped/specs/code_quality/CQ04_prompt_single_source_of_truth.md"
  (cd "$dest/toy" && sha256sum $(find . -type f | sort)) > "$dest/PIN.hashes"
}

# Run OWNER's exercise for AGE in an already-recreated fixture.
# Prints the per-age result line; caller reads globals RUN_RC/RUN_MISMATCH.
run_in_fixture() {
  local owner="$1" age="$2" dest="$3" variant="$4"
  local prefix out err rc
  prefix="$(owner_field "$owner" 3)" || {
    echo "unknown exercise owner: $owner" >&2
    return 2
  }
  out="$(mktemp)"
  err="$(mktemp)"
  (
    scrubbed_env "$dest"
    export FIXTURE_ROOT="$dest" VARIANT="$variant"
    cd "$dest/toy"
    bash "$EXDIR/${prefix}_${age}.sh"
  ) >"$out" 2>"$err"
  rc=$?
  RUN_OWNER="$owner"
  RUN_AGE="$age"
  RUN_OUT="$out"
  RUN_ERR="$err"
  RUN_RC=$rc
  RUN_MISMATCH="$(grep -m1 '^MISMATCH:' "$out" || true)"
}

# Verdict run over every owner and its covered ages (default mode).
verdict_run() {
  local variant="${VARIANT:-pi}"
  local pass=0 fail=0
  local row owner ages prefix desc age dest
  echo "CQ05 frozen-fixture verdict"
  echo "owners: $(owner_ids | tr '\n' ' ')(owner's choice of ages; covering all three never required)"
  while IFS= read -r row; do
    owner="${row%%|*}"
    ages="$(owner_field "$owner" 2)"
    prefix="$(owner_field "$owner" 3)"
    desc="$(owner_field "$owner" 4)"
    for age in $ages; do
      dest="$(mktemp -d)"
      recreate "$age" "$dest"
      run_in_fixture "$owner" "$age" "$dest" "$variant"
      local rc=$RUN_RC out="$RUN_OUT"
      if [[ $rc -eq 0 ]] && diff -q "$out" "$EXDIR/${prefix}_${age}.golden" >/dev/null 2>&1; then
        echo "[$owner/$age] PASS — exercised: $desc"
        pass=$((pass + 1))
      else
        echo "[$owner/$age] FAIL — ${RUN_MISMATCH:-MISMATCH: $owner/$age golden-stdout divergence}"
        if [[ -z "$RUN_MISMATCH" ]]; then
          diff "$EXDIR/${prefix}_${age}.golden" "$out" | head -5 || true
        fi
        fail=$((fail + 1))
      fi
      rm -f "$out" "$RUN_ERR"
      rm -rf "$dest"
    done
  done <<< "$OWNER_REGISTRY"
  if [[ $fail -eq 0 ]]; then
    echo "verdict: PASS ($pass/$((pass + fail)) ages) — ready for your approval"
    return 0
  fi
  echo "verdict: FAIL ($fail failing) — fix the shipped behaviour, do not commit over this"
  return 1
}

# ---------------------------------------------------------------------------
# Verification battery (plan Tests 1-7).
# ---------------------------------------------------------------------------
PASS=0
FAIL=0

assert_cmd() {
  local desc="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    PASS=$((PASS + 1))
    echo "PASS: $desc"
  else
    FAIL=$((FAIL + 1))
    echo "FAIL: $desc"
  fi
}

record_result() {
  local desc="$1" rc="$2"
  if [[ "$rc" -eq 0 ]]; then
    PASS=$((PASS + 1))
    echo "PASS: $desc"
  else
    FAIL=$((FAIL + 1))
    echo "FAIL: $desc"
  fi
}

# Test 1 — recreate-twice-identical, incl. cross-variant identical outcomes.
test_recreate_twice() {
  local owners=(
    "CQ03 developed"
    "SO04 init"
    "NS01 mature"
    "VS01 mature"
    "VS02 mature"
    "AG03 mature"
    "AG05 mature"
    "AG06 mature"
    "AG09 mature"
    "SO08 mature"
    "NS02 mature"
    "UC01 mature"
    "AG14 mature"
    "VS04 mature"
  )
  local spec owner age d1 d2 r1 r2 out1 out2 outv rv
  for spec in "${owners[@]}"; do
    read -r owner age <<<"$spec"
    d1="$(mktemp -d)"
    d2="$(mktemp -d)"
    recreate "$age" "$d1"
    recreate "$age" "$d2"
    assert_cmd "t1: $owner/$age recreated twice is byte-identical" diff -r "$d1" "$d2"
    run_in_fixture "$owner" "$age" "$d1" pi
    r1=$RUN_RC
    out1="$(cat "$RUN_OUT")"
    rm -f "$RUN_OUT" "$RUN_ERR"
    run_in_fixture "$owner" "$age" "$d2" pi
    r2=$RUN_RC
    out2="$(cat "$RUN_OUT")"
    rm -f "$RUN_OUT" "$RUN_ERR"
    record_result "t1: $owner/$age identical outcomes across recreates" \
      "$(test "$r1" -eq "$r2" && test "$out1" == "$out2"; echo $?)"
    run_in_fixture "$owner" "$age" "$d1" opencode_v2
    rv=$RUN_RC
    outv="$(cat "$RUN_OUT")"
    rm -f "$RUN_OUT" "$RUN_ERR"
    record_result "t1: $owner/$age cross-variant outcomes identical (opencode_v2/pi)" \
      "$(test "$outv" == "$out1" && test "$rv" -eq "$r1"; echo $?)"
    rm -rf "$d1" "$d2"
  done
  # Each fixture carries the shared skills with both selection skills.
  local dsk
  dsk="$(mktemp -d)"
  recreate init "$dsk"
  record_result "t1: each fixture carries shipped/skills with both selection skills" \
    "$(test -f "$dsk/shipped/skills/next-specs-candidates/SKILL.md" && test -f "$dsk/shipped/skills/best-next-spec/SKILL.md"; echo $?)"
  rm -rf "$dsk"
  # No ambient checkout path leaks into toy inputs or captured output.
  local dchk rchk ochk
  dchk="$(mktemp -d)"
  recreate mature "$dchk"
  run_in_fixture UC01 mature "$dchk" pi
  rchk=$RUN_RC
  ochk="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  record_result "t1: no invoking-checkout path in toy inputs or captured output" \
    "$(test "$rchk" -eq 0 && test -z "$(grep -r "$REPO" "$dchk/toy" 2>/dev/null)" && test "${ochk#*$REPO}" == "$ochk"; echo $?)"
  rm -rf "$dchk"
}

# Test 2 — ambient-injection no-op.
# Ambient values live in the parent shell; the harness path (run_in_fixture)
# must scrub them so outcomes match a clean-env run byte for byte.
test_ambient_noop() {
  local dest clean inj_out inj_rc base_out base_rc
  dest="$(mktemp -d)"
  clean="$(mktemp -d)"
  recreate developed "$dest"
  recreate developed "$clean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$clean" VARIANT=pi HOME="$clean/home"
    cd "$clean/toy"
    bash "$EXDIR/cq03_stub_developed.sh"
  ) >"$clean.expected" 2>/dev/null
  base_rc=$?
  base_out="$(cat "$clean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture CQ03 developed "$dest" pi
  inj_rc=$RUN_RC
  inj_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: ambient-only injection changes nothing" \
    "$(test "$inj_out" == "$base_out" && test "$inj_rc" -eq "$base_rc"; echo $?)"
  record_result "t2: clean-env run matches golden" \
    "$(diff -q "$clean.expected" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1; echo $?)"
  # SO04/init: same ambient no-op contract.
  local idest iclean ise_rc ibase_rc ise_out ibase_out
  idest="$(mktemp -d)"
  iclean="$(mktemp -d)"
  recreate init "$idest"
  recreate init "$iclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$iclean" VARIANT=pi HOME="$iclean/home"
    cd "$iclean/toy"
    bash "$EXDIR/so04_maturity_init.sh"
  ) >"$iclean.expected" 2>/dev/null
  ibase_rc=$?
  ibase_out="$(cat "$iclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture SO04 init "$idest" pi
  ise_rc=$RUN_RC
  ise_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: SO04/init ambient-only injection changes nothing" \
    "$(test "$ise_out" == "$ibase_out" && test "$ise_rc" -eq "$ibase_rc"; echo $?)"
  record_result "t2: SO04/init clean-env run matches golden" \
    "$(diff -q "$iclean.expected" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1; echo $?)"
  # NS01/mature: same ambient no-op contract.
  local ndest nclean nse_rc nbase_rc nse_out nbase_out
  ndest="$(mktemp -d)"
  nclean="$(mktemp -d)"
  recreate mature "$ndest"
  recreate mature "$nclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$nclean" VARIANT=pi HOME="$nclean/home"
    cd "$nclean/toy"
    bash "$EXDIR/ns01_session_mature.sh"
  ) >"$nclean.expected" 2>/dev/null
  nbase_rc=$?
  nbase_out="$(cat "$nclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture NS01 mature "$ndest" pi
  nse_rc=$RUN_RC
  nse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: NS01/mature ambient-only injection changes nothing" \
    "$(test "$nse_out" == "$nbase_out" && test "$nse_rc" -eq "$nbase_rc"; echo $?)"
  record_result "t2: NS01/mature clean-env run matches golden" \
    "$(diff -q "$nclean.expected" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1; echo $?)"
  # VS01/mature: same ambient no-op contract.
  local vdest vclean vse_rc vbase_rc vse_out vbase_out
  vdest="$(mktemp -d)"
  vclean="$(mktemp -d)"
  recreate mature "$vdest"
  recreate mature "$vclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$vclean" VARIANT=pi HOME="$vclean/home"
    cd "$vclean/toy"
    bash "$EXDIR/vs01_contract_mature.sh"
  ) >"$vclean.expected" 2>/dev/null
  vbase_rc=$?
  vbase_out="$(cat "$vclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture VS01 mature "$vdest" pi
  vse_rc=$RUN_RC
  vse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: VS01/mature ambient-only injection changes nothing" \
    "$(test "$vse_out" == "$vbase_out" && test "$vse_rc" -eq "$vbase_rc"; echo $?)"
  record_result "t2: VS01/mature clean-env run matches golden" \
    "$(diff -q "$vclean.expected" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1; echo $?)"
  # VS02/mature: same ambient no-op contract.
  local wdest wclean wse_rc wbase_rc wse_out wbase_out
  wdest="$(mktemp -d)"
  wclean="$(mktemp -d)"
  recreate mature "$wdest"
  recreate mature "$wclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$wclean" VARIANT=pi HOME="$wclean/home"
    cd "$wclean/toy"
    bash "$EXDIR/vs02_landing_mature.sh"
  ) >"$wclean.expected" 2>/dev/null
  wbase_rc=$?
  wbase_out="$(cat "$wclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture VS02 mature "$wdest" pi
  wse_rc=$RUN_RC
  wse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: VS02/mature ambient-only injection changes nothing" \
    "$(test "$wse_out" == "$wbase_out" && test "$wse_rc" -eq "$wbase_rc"; echo $?)"
  record_result "t2: VS02/mature clean-env run matches golden" \
    "$(diff -q "$wclean.expected" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1; echo $?)"
  # AG05/mature: same ambient no-op contract.
  local qdest qclean qse_rc qbase_rc qse_out qbase_out
  qdest="$(mktemp -d)"
  qclean="$(mktemp -d)"
  recreate mature "$qdest"
  recreate mature "$qclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$qclean" VARIANT=pi HOME="$qclean/home"
    cd "$qclean/toy"
    bash "$EXDIR/ag05_qa_bridge_mature.sh"
  ) >"$qclean.expected" 2>/dev/null
  qbase_rc=$?
  qbase_out="$(cat "$qclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture AG05 mature "$qdest" pi
  qse_rc=$RUN_RC
  qse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: AG05/mature ambient-only injection changes nothing" \
    "$(test "$qse_out" == "$qbase_out" && test "$qse_rc" -eq "$qbase_rc"; echo $?)"
  record_result "t2: AG05/mature clean-env run matches golden" \
    "$(diff -q "$qclean.expected" "$EXDIR/ag05_qa_bridge_mature.golden" >/dev/null 2>&1; echo $?)"
  # AG06/mature: same ambient no-op contract.
  local zdest zclean zse_rc zbase_rc zse_out zbase_out
  zdest="$(mktemp -d)"
  zclean="$(mktemp -d)"
  recreate mature "$zdest"
  recreate mature "$zclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$zclean" VARIANT=pi HOME="$zclean/home"
    cd "$zclean/toy"
    bash "$EXDIR/ag06_active_qa_mature.sh"
  ) >"$zclean.expected" 2>/dev/null
  zbase_rc=$?
  zbase_out="$(cat "$zclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture AG06 mature "$zdest" pi
  zse_rc=$RUN_RC
  zse_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: AG06/mature ambient-only injection changes nothing" \
    "$(test "$zse_out" == "$zbase_out" && test "$zse_rc" -eq "$zbase_rc"; echo $?)"
  record_result "t2: AG06/mature clean-env run matches golden" \
    "$(diff -q "$zclean.expected" "$EXDIR/ag06_active_qa_mature.golden" >/dev/null 2>&1; echo $?)"
  # AG09/mature: same ambient no-op contract.
  local adest aclean ase_rc abase_rc ase_out abase_out
  adest="$(mktemp -d)"
  aclean="$(mktemp -d)"
  recreate mature "$adest"
  recreate mature "$aclean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$aclean" VARIANT=pi HOME="$aclean/home"
    cd "$aclean/toy"
    bash "$EXDIR/ag09_containment_mature.sh"
  ) >"$aclean.expected" 2>/dev/null
  abase_rc=$?
  abase_out="$(cat "$aclean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture AG09 mature "$adest" pi
  ase_rc=$RUN_RC
  ase_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: AG09/mature ambient-only injection changes nothing" \
    "$(test "$ase_out" == "$abase_out" && test "$ase_rc" -eq "$abase_rc"; echo $?)"
  record_result "t2: AG09/mature clean-env run matches golden" \
    "$(diff -q "$aclean.expected" "$EXDIR/ag09_containment_mature.golden" >/dev/null 2>&1; echo $?)"
  # SO08/mature: same ambient no-op contract.
  local s8dest s8clean s8se_rc s8base_rc s8se_out s8base_out
  s8dest="$(mktemp -d)"
  s8clean="$(mktemp -d)"
  recreate mature "$s8dest"
  recreate mature "$s8clean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$s8clean" VARIANT=pi HOME="$s8clean/home"
    cd "$s8clean/toy"
    bash "$EXDIR/so08_writeback_mature.sh"
  ) >"$s8clean.expected" 2>/dev/null
  s8base_rc=$?
  s8base_out="$(cat "$s8clean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture SO08 mature "$s8dest" pi
  s8se_rc=$RUN_RC
  s8se_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: SO08/mature ambient-only injection changes nothing" \
    "$(test "$s8se_out" == "$s8base_out" && test "$s8se_rc" -eq "$s8base_rc"; echo $?)"
  record_result "t2: SO08/mature clean-env run matches golden" \
    "$(diff -q "$s8clean.expected" "$EXDIR/so08_writeback_mature.golden" >/dev/null 2>&1; echo $?)"
  # NS02/mature: same ambient no-op contract.
  local n2dest n2clean n2se_rc n2base_rc n2se_out n2base_out
  n2dest="$(mktemp -d)"
  n2clean="$(mktemp -d)"
  recreate mature "$n2dest"
  recreate mature "$n2clean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$n2clean" VARIANT=pi HOME="$n2clean/home"
    cd "$n2clean/toy"
    bash "$EXDIR/ns02_park_removal_mature.sh"
  ) >"$n2clean.expected" 2>/dev/null
  n2base_rc=$?
  n2base_out="$(cat "$n2clean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture NS02 mature "$n2dest" pi
  n2se_rc=$RUN_RC
  n2se_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: NS02/mature ambient-only injection changes nothing" \
    "$(test "$n2se_out" == "$n2base_out" && test "$n2se_rc" -eq "$n2base_rc"; echo $?)"
  record_result "t2: NS02/mature clean-env run matches golden" \
    "$(diff -q "$n2clean.expected" "$EXDIR/ns02_park_removal_mature.golden" >/dev/null 2>&1; echo $?)"
  # AG14/mature: same ambient no-op contract.
  local g14dest g14clean g14se_rc g14base_rc g14se_out g14base_out
  g14dest="$(mktemp -d)"
  g14clean="$(mktemp -d)"
  recreate mature "$g14dest"
  recreate mature "$g14clean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$g14clean" VARIANT=pi HOME="$g14clean/home"
    cd "$g14clean/toy"
    bash "$EXDIR/ag14_recovery_mature.sh"
  ) >"$g14clean.expected" 2>/dev/null
  g14base_rc=$?
  g14base_out="$(cat "$g14clean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture AG14 mature "$g14dest" pi
  g14se_rc=$RUN_RC
  g14se_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: AG14/mature ambient-only injection changes nothing" \
    "$(test "$g14se_out" == "$g14base_out" && test "$g14se_rc" -eq "$g14base_rc"; echo $?)"
  record_result "t2: AG14/mature clean-env run matches golden" \
    "$(diff -q "$g14clean.expected" "$EXDIR/ag14_recovery_mature.golden" >/dev/null 2>&1; echo $?)"
  # VS04/mature: same ambient no-op contract.
  local v4dest v4clean v4se_rc v4base_rc v4se_out v4base_out
  v4dest="$(mktemp -d)"
  v4clean="$(mktemp -d)"
  recreate mature "$v4dest"
  recreate mature "$v4clean"
  (
    unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
    export FIXTURE_ROOT="$v4clean" VARIANT=pi HOME="$v4clean/home"
    cd "$v4clean/toy"
    bash "$EXDIR/vs04_planning_refresh_mature.sh"
  ) >"$v4clean.expected" 2>/dev/null
  v4base_rc=$?
  v4base_out="$(cat "$v4clean.expected")"
  export PI_PKG_DIR=/nonexistent-override CQ05_LOADER_DIR=/nonexistent-outside
  export PERSONA=ghost XDG_CONFIG_HOME=/tmp/fake-cq05 FOO=bar
  run_in_fixture VS04 mature "$v4dest" pi
  v4se_rc=$RUN_RC
  v4se_out="$(cat "$RUN_OUT")"
  rm -f "$RUN_OUT" "$RUN_ERR"
  unset PI_PKG_DIR CQ05_LOADER_DIR PERSONA XDG_CONFIG_HOME FOO
  record_result "t2: VS04/mature ambient-only injection changes nothing" \
    "$(test "$v4se_out" == "$v4base_out" && test "$v4se_rc" -eq "$v4base_rc"; echo $?)"
  record_result "t2: VS04/mature clean-env run matches golden" \
    "$(diff -q "$v4clean.expected" "$EXDIR/vs04_planning_refresh_mature.golden" >/dev/null 2>&1; echo $?)"
  rm -f "$clean.expected" "$iclean.expected" "$nclean.expected" "$vclean.expected" "$wclean.expected" "$qclean.expected" "$zclean.expected" "$aclean.expected" "$s8clean.expected" "$n2clean.expected" "$g14clean.expected" "$v4clean.expected"
  rm -rf "$dest" "$clean" "$idest" "$iclean" "$ndest" "$nclean" "$vdest" "$vclean" "$wdest" "$wclean" "$qdest" "$qclean" "$zdest" "$zclean" "$adest" "$aclean" "$s8dest" "$s8clean" "$n2dest" "$n2clean" "$g14dest" "$g14clean" "$v4dest" "$v4clean"
}

# Test 3 — mismatch names the age; the fix (not a commit) turns it green.
# Exercised end to end through the verdict report: one wrong saved answer
# for one covered age -> per-age failure naming the to-do age + mismatch.
test_mismatch_fix() {
  local gold report rc
  gold="$EXDIR/cq03_stub_developed.golden"
  cp "$gold" "$gold.selfcheck-bak"
  echo "tampered answer" > "$gold"
  report="$(verdict_run 2>&1)"
  rc=$?
  record_result "t3: wrong saved answer fails the verdict run" "$(test "$rc" -ne 0; echo $?)"
  record_result "t3: report names the age plus the mismatch" \
    "$(test "${report#*\[CQ03/developed\] FAIL}" != "$report" && test "${report#*MISMATCH:}" != "$report"; echo $?)"
  # Fix, not commit: restore the saved answer and show green again.
  mv "$gold.selfcheck-bak" "$gold"
  report="$(verdict_run 2>&1)"
  rc=$?
  record_result "t3: fixing the expectation/behaviour turns it green (no commit made)" \
    "$(test "$rc" -eq 0 && test "${report#*verdict: PASS}" != "$report"; echo $?)"
  record_result "t3: golden byte-identical after fix" \
    "$(test "$(cat "$gold")" == "$(printf 'added 1\nadded 2\n2: pay-rent [home]\ndeny edit: write operation refused\n')"; echo $?)"
}

# Test 4 — force-override works: nothing blocks a write or commit.
test_override() {
  local hooks_non_sample
  hooks_non_sample="$(find "$REPO/.git"/hooks -type f ! -name '*.sample' 2>/dev/null | wc -l)"
  record_result "t4: no active git hooks (commit path unblocked)" \
    "$(test "$hooks_non_sample" -eq 0; echo $?)"
  record_result "t4: no hook files shipped by the harness" \
    "$(test -z "$(find "$REPO/tests" "$REPO/skills" -type f \( -name 'pre-commit' -o -name 'pre-push' -o -name 'commit-msg' \) 2>/dev/null)"; echo $?)"
  # Gate code means installing hooks/gates; the audit reads above (the `find`
  # line) are not gate code and are excluded by the filter.
  record_result "t4: harness adds no gate code, documents the override instead" \
    "$(grep -q 'nothing here blocks any write or commit' "$HARNESS" && test -z "$(grep -rn 'hooks' "$HARNESS" "$EXDIR" 2>/dev/null | grep -v 'find \|hook files\|gate code\|no active git hooks\|hooks_non_sample\|installing hooks')"; echo $?)"
  record_result "t4: git working tree still committable (status runs)" \
    "$(git -C "$REPO" status --porcelain >/dev/null 2>&1; echo $?)"
}

# Test 5 — untouched shapes: step-12 text, builder RGR, no new E2E language.
test_untouched() {
  # AG05 re-scoped step 12 in the OpenCode tree: the old user-run line is ABSENT
  # there and the autonomous QA line is present; the declared-gap variant keeps
  # the old line verbatim.
  record_result "t5: OpenCode step-12 re-scoped (old absent, autonomous present)" \
    "$(! grep -q 'The user should then be able to run an interactive E2E test in order to QA' "$REPO/opencode_v2/orchestrator.md" && grep -q 'Run the autonomous QA path: delegate QA work to the `qa` bridge' "$REPO/opencode_v2/orchestrator.md"; echo $?)"
  record_result "t5: pi step-12 line present verbatim" \
    "$(grep -qxF '12. The user should then be able to run an interactive E2E test in order to QA' "$REPO/pi/prompts/orchestrator.md"; echo $?)"
  # AG06: step-12 and verdict-routing lines stay byte-identical to the pinned
  # strings in the OpenCode tree; the hypothesis directive appears once between
  # the QA directive and Version contract, outside byte-compared regions.
  local s12='12. Run the autonomous QA path: delegate QA work to the `qa` bridge, act on its relayed report, and enter the human-in-the-loop path only for exceptions.'
  local vr='Verdict routing at the step-12 moment (a directive over the existing steps, not a new gate): functional specs close through autonomous QA with the orchestrator acting on the relayed report and the human entering only by exception (the functional limb was re-scoped to this route; the other two limbs and their frozen text are unchanged); refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement.'
  record_result "t5: step-12 and verdict-routing lines byte-identical in the OpenCode tree" \
    "$(grep -qxF "$s12" "$REPO/opencode_v2/orchestrator.md" && grep -qxF "$vr" "$REPO/opencode_v2/orchestrator.md"; echo $?)"
  local qa_ln hc_ln vc_ln
  qa_ln="$(grep -n '^## Quality assurance (delegation and action)$' "$REPO/opencode_v2/orchestrator.md" | head -1 | cut -d: -f1)"
  hc_ln="$(grep -n '^## QA hypothesis check (refeed or escalate)$' "$REPO/opencode_v2/orchestrator.md" | head -1 | cut -d: -f1)"
  vc_ln="$(grep -n '^## Version contract' "$REPO/opencode_v2/orchestrator.md" | head -1 | cut -d: -f1)"
  record_result "t5: hypothesis directive appears exactly once between QA directive and Version contract (OpenCode tree)" \
    "$(test "$(grep -c '^## QA hypothesis check (refeed or escalate)$' "$REPO/opencode_v2/orchestrator.md")" -eq 1 && test -n "$qa_ln" && test -n "$hc_ln" && test -n "$vc_ln" && test "$qa_ln" -lt "$hc_ln" && test "$hc_ln" -lt "$vc_ln"; echo $?)"
  # The two untouched role files remain present and readable in the single
  # OpenCode tree. Cross-tree byte-parallelism retired with the V1 tree; the
  # surviving V2 content is asserted by the AG05/AG06/AG09 exercises and AG10.
  record_result "t5: untouched role files present and readable (spec, projectplanner)" \
    "$(test -r "$REPO/opencode_v2/spec.md" && test -r "$REPO/opencode_v2/projectplanner.md"; echo $?)"
  # Mandatory negative case (AG05): restoring the user-run step 12 into a
  # scratch orchestrated orchestrator must flip the AG05 exercise red, then
  # restoring it must take it green again. An absence nobody can watch fail is
  # not a check.
  local qneg qorch qbak qred=0 qgreen=0
  qneg="$(mktemp -d)"
  recreate mature "$qneg"
  qorch="$qneg/shipped/opencode_v2/orchestrator.md"
  qbak="$(cat "$qorch")"
  sed -i 's|^12\. Run the autonomous QA path:.*|12. The user should then be able to run an interactive E2E test in order to QA|' "$qorch"
  run_in_fixture AG05 mature "$qneg" opencode_v2
  [[ "$RUN_RC" -ne 0 && "${RUN_MISMATCH#MISMATCH: mature}" != "$RUN_MISMATCH" ]] && qred=1
  rm -f "$RUN_OUT" "$RUN_ERR"
  printf '%s\n' "$qbak" > "$qorch"
  run_in_fixture AG05 mature "$qneg" opencode_v2
  [[ "$RUN_RC" -eq 0 ]] && qgreen=1
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$qneg"
  record_result "t5: restoring user-run step 12 into the orchestrated tree flips AG05 red, restoring it flips green" \
    "$(test "$qred" -eq 1 && test "$qgreen" -eq 1; echo $?)"
  record_result "t5: builders stay Red-Green-Refactor unit/integration" \
    "$(grep -q 'Red-Green-Refactor unit/integration only' "$REPO/opencode_v2/builder.md" && grep -q 'Red-Green-Refactor unit/integration only' "$REPO/pi/prompts/builder.md"; echo $?)"
  # AG04: the leak check stops being pointed only at the two files that were
  # always clean and now covers the pi variant's shipped orchestrator prompt,
  # where the private naming did live. Same pattern, one more file, no new
  # owner row and no new golden.
  local LEAK_PATTERN='frozen.fixture\|cq05\|todo\.js'
  local -a LEAK_FILES=(
    "$REPO/opencode_v2/builder.md"
    "$REPO/pi/prompts/builder.md"
    "$REPO/pi/prompts/orchestrator.md"
  )
  record_result "t5: no frozen-fixture language leaked into the shipped prompts" \
    "$(test -z "$(grep -rl "$LEAK_PATTERN" "${LEAK_FILES[@]}" 2>/dev/null)"; echo $?)"
  # Mandatory negative case (AG04): the same expression must be seen to go red
  # in this variant's direction too, then green again. An absence nobody can
  # watch fail is not a check.
  local pi_orch="$REPO/pi/prompts/orchestrator.md"
  local neg_leak=0 restored_clean=0
  cp "$pi_orch" "$pi_orch.selfcheck-bak"
  printf 'Frozen-fixture QA: run the frozen-fixture harness (tests/test_cq05_frozen_fixture_qa.sh).\n' >> "$pi_orch"
  test -n "$(grep -rl "$LEAK_PATTERN" "${LEAK_FILES[@]}" 2>/dev/null)" && neg_leak=1
  mv "$pi_orch.selfcheck-bak" "$pi_orch"
  test -z "$(grep -rl "$LEAK_PATTERN" "${LEAK_FILES[@]}" 2>/dev/null)" && restored_clean=1
  record_result "t5: re-inserting the private name into the shipped pi orchestrator flips the leak check red, and taking it out flips it green" \
    "$(test "$neg_leak" -eq 1 && test "$restored_clean" -eq 1; echo $?)"
  record_result "t5: harness reads no ambient overrides (scrub list greppable)" \
    "$(grep -q 'unset PI_PKG_DIR CQ05_LOADER_DIR' "$HARNESS"; echo $?)"
}

# Test 6 — lifecycle coverage + behaviour delta.
test_lifecycle_delta() {
  local dest rc_dev rc_mat
  dest="$(mktemp -d)"
  recreate developed "$dest"
  run_in_fixture CQ03 developed "$dest" pi
  rc_dev=$RUN_RC
  local ok_dev=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1 || ok_dev=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture CQ03 mature "$dest" pi
  rc_mat=$RUN_RC
  local ok_mat=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_mature.golden" >/dev/null 2>&1 || ok_mat=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: stub covers its stated ages end to end (developed+mature green)" \
    "$(test "$rc_dev" -eq 0 && test "$ok_dev" -eq 1 && test "$rc_mat" -eq 0 && test "$ok_mat" -eq 1; echo $?)"
  # Registry states each owner's ages; SO04 covers init only and NS01 mature.
  record_result "t6: registry states CQ03 developed+mature, SO04 init, NS01 mature, VS01 mature, VS02 mature, AG03 mature, AG05 mature, AG06 mature, AG09 mature, SO08 mature, NS02 mature, UC01 mature, AG14 mature, VS04 mature" \
    "$(test "$(owner_field CQ03 2)" == "developed mature" && test "$(owner_field SO04 2)" == "init" && test "$(owner_field NS01 2)" == "mature" && test "$(owner_field VS01 2)" == "mature" && test "$(owner_field VS02 2)" == "mature" && test "$(owner_field AG03 2)" == "mature" && test "$(owner_field AG05 2)" == "mature" && test "$(owner_field AG06 2)" == "mature" && test "$(owner_field AG09 2)" == "mature" && test "$(owner_field SO08 2)" == "mature" && test "$(owner_field NS02 2)" == "mature" && test "$(owner_field UC01 2)" == "mature" && test "$(owner_field AG14 2)" == "mature" && test "$(owner_field VS04 2)" == "mature"; echo $?)"
  local rc_so04 ok_so04=1
  dest="$(mktemp -d)"
  recreate init "$dest"
  run_in_fixture SO04 init "$dest" pi
  rc_so04=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1 || ok_so04=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: SO04/init exercise end to end green" \
    "$(test "$rc_so04" -eq 0 && test "$ok_so04" -eq 1; echo $?)"
  # NS01 covers the Mature age and is green.
  local rc_ns01 ok_ns01=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture NS01 mature "$dest" pi
  rc_ns01=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1 || ok_ns01=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: NS01/mature exercise end to end green" \
    "$(test "$rc_ns01" -eq 0 && test "$ok_ns01" -eq 1; echo $?)"
  # VS01 covers the Mature age and is green.
  local rc_vs01 ok_vs01=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture VS01 mature "$dest" pi
  rc_vs01=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1 || ok_vs01=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: VS01/mature exercise end to end green" \
    "$(test "$rc_vs01" -eq 0 && test "$ok_vs01" -eq 1; echo $?)"
  # VS02 covers the Mature age and is green.
  local rc_vs02 ok_vs02=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture VS02 mature "$dest" pi
  rc_vs02=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1 || ok_vs02=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: VS02/mature exercise end to end green" \
    "$(test "$rc_vs02" -eq 0 && test "$ok_vs02" -eq 1; echo $?)"
  # AG03 covers the Mature age and is green.
  local rc_ag03 ok_ag03=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture AG03 mature "$dest" pi
  rc_ag03=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ag03_tester_mature.golden" >/dev/null 2>&1 || ok_ag03=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: AG03/mature exercise end to end green" \
    "$(test "$rc_ag03" -eq 0 && test "$ok_ag03" -eq 1; echo $?)"
  # AG05 covers the Mature age and is green.
  local rc_ag05 ok_ag05=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture AG05 mature "$dest" pi
  rc_ag05=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ag05_qa_bridge_mature.golden" >/dev/null 2>&1 || ok_ag05=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: AG05/mature exercise end to end green" \
    "$(test "$rc_ag05" -eq 0 && test "$ok_ag05" -eq 1; echo $?)"
  # AG06 covers the Mature age and is green.
  local rc_ag06 ok_ag06=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture AG06 mature "$dest" pi
  rc_ag06=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ag06_active_qa_mature.golden" >/dev/null 2>&1 || ok_ag06=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: AG06/mature exercise end to end green" \
    "$(test "$rc_ag06" -eq 0 && test "$ok_ag06" -eq 1; echo $?)"
  # AG09 covers the Mature age and is green.
  local rc_ag09 ok_ag09=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture AG09 mature "$dest" pi
  rc_ag09=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ag09_containment_mature.golden" >/dev/null 2>&1 || ok_ag09=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: AG09/mature exercise end to end green" \
    "$(test "$rc_ag09" -eq 0 && test "$ok_ag09" -eq 1; echo $?)"
  # SO08 covers the Mature age and is green.
  local rc_so08 ok_so08=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture SO08 mature "$dest" pi
  rc_so08=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/so08_writeback_mature.golden" >/dev/null 2>&1 || ok_so08=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: SO08/mature exercise end to end green" \
    "$(test "$rc_so08" -eq 0 && test "$ok_so08" -eq 1; echo $?)"
  # NS02 covers the Mature age and is green.
  local rc_ns02 ok_ns02=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture NS02 mature "$dest" pi
  rc_ns02=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ns02_park_removal_mature.golden" >/dev/null 2>&1 || ok_ns02=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: NS02/mature exercise end to end green" \
    "$(test "$rc_ns02" -eq 0 && test "$ok_ns02" -eq 1; echo $?)"
  # AG14 covers the Mature age and is green.
  local rc_ag14 ok_ag14=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture AG14 mature "$dest" pi
  rc_ag14=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/ag14_recovery_mature.golden" >/dev/null 2>&1 || ok_ag14=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: AG14/mature exercise end to end green" \
    "$(test "$rc_ag14" -eq 0 && test "$ok_ag14" -eq 1; echo $?)"
  # VS04 covers the Mature age and is green.
  local rc_vs04 ok_vs04=1
  dest="$(mktemp -d)"
  recreate mature "$dest"
  run_in_fixture VS04 mature "$dest" pi
  rc_vs04=$RUN_RC
  diff -q "$RUN_OUT" "$EXDIR/vs04_planning_refresh_mature.golden" >/dev/null 2>&1 || ok_vs04=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dest"
  record_result "t6: VS04/mature exercise end to end green" \
    "$(test "$rc_vs04" -eq 0 && test "$ok_vs04" -eq 1; echo $?)"
  # Behaviour delta: --tag passes on developed, flips (non-zero) on init.
  local d_init d_dev r_init r_dev
  d_init="$(mktemp -d)"
  d_dev="$(mktemp -d)"
  recreate init "$d_init"
  recreate developed "$d_dev"
  (cd "$d_init/toy" && node todo.js add x --tag home >/dev/null 2>&1)
  r_init=$?
  (cd "$d_dev/toy" && node todo.js add x --tag home >/dev/null 2>&1)
  r_dev=$?
  record_result "t6: delta flips across ages (init rejects --tag, developed accepts)" \
    "$(test "$r_init" -ne 0 && test "$r_dev" -eq 0; echo $?)"
  rm -rf "$d_init" "$d_dev"
  # Age shape: init bare, developed elaborated, mature adds approaches.
  record_result "t6: init carries no specs/roadmaps/plans/approaches" \
    "$(test -z "$(find "$FIXDIR/init" -path '*specs*' -o -path '*roadmap*' -o -path '*plans*' -o -path '*approach*' | head -1)"; echo $?)"
  record_result "t6: developed carries roadmaps+specs/plans+docs" \
    "$(test -f "$FIXDIR/developed/roadmaps/plan.md" && test -f "$FIXDIR/developed/specs/due-tags-filter.md" && test -f "$FIXDIR/developed/plans/elaboration.md" && test -f "$FIXDIR/developed/docs/usage.md"; echo $?)"
  record_result "t6: mature additionally carries approaches" \
    "$(test -f "$FIXDIR/mature/approaches/storage-format.md"; echo $?)"
  local files lines
  files="$(find "$FIXDIR/init" "$FIXDIR/developed" "$FIXDIR/mature" -type f | wc -l)"
  lines="$(find "$FIXDIR/init" "$FIXDIR/developed" "$FIXDIR/mature" -type f \( -name '*.js' -o -name '*.md' \) -exec cat {} + | wc -l)"
  record_result "t6: ages stay small (<=24 files, <=600 lines)" \
    "$(test "$files" -le 24 && test "$lines" -le 600; echo $?)"
}

# Test 7 — content separation: stub removable, mechanism intact, per-age goldens.
test_separation() {
  local dest
  dest="$(mktemp -d)"
  mv "$EXDIR/cq03_stub_developed.sh" "$EXDIR/cq03_stub_developed.sh.selfcheck-hide"
  recreate developed "$dest"
  local rc=1
  test -d "$dest/toy" && test -d "$dest/shipped/pi" && test -f "$dest/PIN.hashes"
  rc=$?
  mv "$EXDIR/cq03_stub_developed.sh.selfcheck-hide" "$EXDIR/cq03_stub_developed.sh"
  record_result "t7: stub removable without touching the mechanism (recreate intact)" \
    "$(test "$rc" -eq 0; echo $?)"
  rm -rf "$dest"
  record_result "t7: each covered age has its own executable + golden" \
     "$(test -x "$EXDIR/cq03_stub_developed.sh" && test -f "$EXDIR/cq03_stub_developed.golden" && test -x "$EXDIR/cq03_stub_mature.sh" && test -f "$EXDIR/cq03_stub_mature.golden" && test -x "$EXDIR/so04_maturity_init.sh" && test -f "$EXDIR/so04_maturity_init.golden" && test -x "$EXDIR/ns01_session_mature.sh" && test -f "$EXDIR/ns01_session_mature.golden" && test -x "$EXDIR/vs01_contract_mature.sh" && test -f "$EXDIR/vs01_contract_mature.golden" && test -x "$EXDIR/vs02_landing_mature.sh" && test -f "$EXDIR/vs02_landing_mature.golden" \
       && test -x "$EXDIR/ag03_tester_mature.sh" && test -f "$EXDIR/ag03_tester_mature.golden" \
       && test -x "$EXDIR/ag05_qa_bridge_mature.sh" && test -f "$EXDIR/ag05_qa_bridge_mature.golden" \
       && test -x "$EXDIR/ag06_active_qa_mature.sh" && test -f "$EXDIR/ag06_active_qa_mature.golden" \
         && test -x "$EXDIR/ag09_containment_mature.sh" && test -f "$EXDIR/ag09_containment_mature.golden" \
         && test -x "$EXDIR/so08_writeback_mature.sh" && test -f "$EXDIR/so08_writeback_mature.golden" \
         && test -x "$EXDIR/ns02_park_removal_mature.sh" && test -f "$EXDIR/ns02_park_removal_mature.golden" \
         && test -x "$EXDIR/uc01_research_mature.sh" && test -f "$EXDIR/uc01_research_mature.golden" \
         && test -x "$EXDIR/ag14_recovery_mature.sh" && test -f "$EXDIR/ag14_recovery_mature.golden" \
         && test -x "$EXDIR/vs04_planning_refresh_mature.sh" && test -f "$EXDIR/vs04_planning_refresh_mature.golden"; echo $?)"
  # Independent mismatch: corrupt developed only, mature + SO04 init still pass.
  cp "$EXDIR/cq03_stub_developed.golden" "$EXDIR/cq03_stub_developed.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/cq03_stub_developed.golden"
  local d1 d2 d3
  d1="$(mktemp -d)"
  d2="$(mktemp -d)"
  d3="$(mktemp -d)"
  recreate developed "$d1"
  recreate mature "$d2"
  recreate init "$d3"
  run_in_fixture CQ03 developed "$d1" pi
  local dev_bad=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_developed.golden" >/dev/null 2>&1 || dev_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture CQ03 mature "$d2" pi
  local mat_ok=1
  diff -q "$RUN_OUT" "$EXDIR/cq03_stub_mature.golden" >/dev/null 2>&1 || mat_ok=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture SO04 init "$d3" pi
  local so04_ok=1
  diff -q "$RUN_OUT" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1 || so04_ok=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture NS01 mature "$d2" pi
  local ns_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1 || ns_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS01 mature "$d2" pi
  local vs_indep=1
  diff -q "$RUN_OUT" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1 || vs_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS02 mature "$d2" pi
  local vs02_indep=1
  diff -q "$RUN_OUT" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1 || vs02_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture AG03 mature "$d2" pi
  local ag03_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ag03_tester_mature.golden" >/dev/null 2>&1 || ag03_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture AG05 mature "$d2" pi
  local ag05_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ag05_qa_bridge_mature.golden" >/dev/null 2>&1 || ag05_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture AG06 mature "$d2" pi
  local ag06_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ag06_active_qa_mature.golden" >/dev/null 2>&1 || ag06_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture AG09 mature "$d2" pi
  local ag09_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ag09_containment_mature.golden" >/dev/null 2>&1 || ag09_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture SO08 mature "$d2" pi
  local so08_indep=1
  diff -q "$RUN_OUT" "$EXDIR/so08_writeback_mature.golden" >/dev/null 2>&1 || so08_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture NS02 mature "$d2" pi
  local ns02_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ns02_park_removal_mature.golden" >/dev/null 2>&1 || ns02_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture UC01 mature "$d2" pi
  local uc_indep=1
  diff -q "$RUN_OUT" "$EXDIR/uc01_research_mature.golden" >/dev/null 2>&1 || uc_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture AG14 mature "$d2" pi
  local ag14_indep=1
  diff -q "$RUN_OUT" "$EXDIR/ag14_recovery_mature.golden" >/dev/null 2>&1 || ag14_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  run_in_fixture VS04 mature "$d2" pi
  local vs04_indep=1
  diff -q "$RUN_OUT" "$EXDIR/vs04_planning_refresh_mature.golden" >/dev/null 2>&1 || vs04_indep=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  mv "$EXDIR/cq03_stub_developed.golden.selfcheck-bak" "$EXDIR/cq03_stub_developed.golden"
  record_result "t7: ages mismatch independently (developed red, mature+SO04+NS01+VS01+VS02+AG03+AG05+AG06+AG09+SO08+NS02+UC01+AG14+VS04 green)" \
    "$(test "$dev_bad" -eq 0 && test "$mat_ok" -eq 1 && test "$so04_ok" -eq 1 && test "$ns_indep" -eq 1 && test "$vs_indep" -eq 1 && test "$vs02_indep" -eq 1 && test "$ag03_indep" -eq 1 && test "$ag05_indep" -eq 1 && test "$ag06_indep" -eq 1 && test "$ag09_indep" -eq 1 && test "$so08_indep" -eq 1 && test "$ns02_indep" -eq 1 && test "$uc_indep" -eq 1 && test "$ag14_indep" -eq 1 && test "$vs04_indep" -eq 1; echo $?)"
  record_result "t7: corrupting only the CQ03 developed golden leaves VS02 green" \
    "$(test "$vs02_indep" -eq 1; echo $?)"
  record_result "t7: corrupting only the CQ03 developed golden leaves AG03 green" \
    "$(test "$ag03_indep" -eq 1; echo $?)"
  record_result "t7: corrupting only the CQ03 developed golden leaves AG05 green" \
    "$(test "$ag05_indep" -eq 1; echo $?)"
  rm -rf "$d1" "$d2" "$d3"
  # Content separation is real: removing a maturity rule from a fixture's
  # shipped copy flips SO04's exercise red with a single MISMATCH: init line.
  local dn
  dn="$(mktemp -d)"
  recreate init "$dn"
  grep -v 'Maturity' "$dn/shipped/skills/next-specs-candidates/SKILL.md" > "$dn/sk.tmp"
  mv "$dn/sk.tmp" "$dn/shipped/skills/next-specs-candidates/SKILL.md"
  run_in_fixture SO04 init "$dn" pi
  local neg_skill_rc=$RUN_RC neg_skill_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn"
  record_result "t7: removing the Maturity column from a shipped skill flips SO04 red" \
    "$(test "$neg_skill_rc" -ne 0 && test "${neg_skill_mis#MISMATCH: init}" != "$neg_skill_mis"; echo $?)"
  local dp
  dp="$(mktemp -d)"
  recreate init "$dp"
  grep -v '^maturity: <1-10>$' "$dp/shipped/opencode_v2/spec.md" > "$dp/sp.tmp"
  mv "$dp/sp.tmp" "$dp/shipped/opencode_v2/spec.md"
  run_in_fixture SO04 init "$dp" pi
  local neg_prompt_rc=$RUN_RC neg_prompt_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dp"
  record_result "t7: removing the maturity template line from a shipped prompt flips SO04 red" \
    "$(test "$neg_prompt_rc" -ne 0 && test "${neg_prompt_mis#MISMATCH: init}" != "$neg_prompt_mis"; echo $?)"
  # NS01 content separation: removing a shared-skill marker, removing the
  # in-scope sessionchild config, or corrupting a shipped in-scope copy
  # flips the exercise red with a single MISMATCH: mature line.
  local dn1
  dn1="$(mktemp -d)"
  recreate mature "$dn1"
  grep -v 'branch list is the mandate' "$dn1/shipped/skills/non-interactive-session/SKILL.md" > "$dn1/sk.tmp"
  mv "$dn1/sk.tmp" "$dn1/shipped/skills/non-interactive-session/SKILL.md"
  run_in_fixture NS01 mature "$dn1" pi
  local neg_ns_skill_rc=$RUN_RC neg_ns_skill_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn1"
  record_result "t7: removing a shared-skill marker flips NS01 red" \
    "$(test "$neg_ns_skill_rc" -ne 0 && test "${neg_ns_skill_mis#MISMATCH: mature}" != "$neg_ns_skill_mis"; echo $?)"
  local dn2
  dn2="$(mktemp -d)"
  recreate mature "$dn2"
  grep -v 'sessionchild' "$dn2/shipped/pi/extensions/persona-permissions.ts" > "$dn2/ext.tmp"
  mv "$dn2/ext.tmp" "$dn2/shipped/pi/extensions/persona-permissions.ts"
  run_in_fixture NS01 mature "$dn2" pi
  local neg_ns_cfg_rc=$RUN_RC neg_ns_cfg_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn2"
  record_result "t7: removing the sessionchild persona from a shipped in-scope config flips NS01 red" \
    "$(test "$neg_ns_cfg_rc" -ne 0 && test "${neg_ns_cfg_mis#MISMATCH: mature}" != "$neg_ns_cfg_mis"; echo $?)"
  local dn3
  dn3="$(mktemp -d)"
  recreate mature "$dn3"
  printf '"git push *": allow\n' >> "$dn3/shipped/opencode_v2/sessionchild.md"
  run_in_fixture NS01 mature "$dn3" pi
  local neg_ns_out_rc=$RUN_RC neg_ns_out_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn3"
  record_result "t7: adding a parent-owned git command to the shipped opencode_v2 child allowlist flips NS01 red" \
    "$(test "$neg_ns_out_rc" -ne 0 && test "${neg_ns_out_mis#MISMATCH: mature}" != "$neg_ns_out_mis"; echo $?)"
  local dn4
  dn4="$(mktemp -d)"
  recreate mature "$dn4"
  grep -v 'does not freeze' "$dn4/shipped/pi/prompts/versionner.md" > "$dn4/v.tmp"
  mv "$dn4/v.tmp" "$dn4/shipped/pi/prompts/versionner.md"
  run_in_fixture NS01 mature "$dn4" pi
  local neg_ns_ver_rc=$RUN_RC neg_ns_ver_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dn4"
  record_result "t7: stripping a session-commit marker from the shipped pi versionner flips NS01 red" \
    "$(test "$neg_ns_ver_rc" -ne 0 && test "${neg_ns_ver_mis#MISMATCH: mature}" != "$neg_ns_ver_mis"; echo $?)"
  # Tampering the saved answer flips the age red via the golden-stdout comparison.
  cp "$EXDIR/so04_maturity_init.golden" "$EXDIR/so04_maturity_init.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/so04_maturity_init.golden"
  local dg gold_bad=1
  dg="$(mktemp -d)"
  recreate init "$dg"
  run_in_fixture SO04 init "$dg" pi
  diff -q "$RUN_OUT" "$EXDIR/so04_maturity_init.golden" >/dev/null 2>&1 || gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dg"
  mv "$EXDIR/so04_maturity_init.golden.selfcheck-bak" "$EXDIR/so04_maturity_init.golden"
  record_result "t7: tampering the SO04 golden flips the age red" \
    "$(test "$gold_bad" -eq 0; echo $?)"
  # Tampering the NS01 golden flips the Mature age red.
  cp "$EXDIR/ns01_session_mature.golden" "$EXDIR/ns01_session_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/ns01_session_mature.golden"
  local dng ns_gold_bad=1
  dng="$(mktemp -d)"
  recreate mature "$dng"
  run_in_fixture NS01 mature "$dng" pi
  diff -q "$RUN_OUT" "$EXDIR/ns01_session_mature.golden" >/dev/null 2>&1 || ns_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dng"
  mv "$EXDIR/ns01_session_mature.golden.selfcheck-bak" "$EXDIR/ns01_session_mature.golden"
  record_result "t7: tampering the NS01 golden flips the age red" \
    "$(test "$ns_gold_bad" -eq 0; echo $?)"
  # VS01 content separation: stripping a version-bump policy marker from a
  # shipped versionner, or stripping a bump-contract marker from the shipped
  # pi versionner, flips VS01 red with a single MISMATCH: mature line.
  local dv1
  dv1="$(mktemp -d)"
  recreate mature "$dv1"
  grep -v 'Breaking change is never automatic' "$dv1/shipped/opencode_v2/versionner.md" > "$dv1/v.tmp"
  mv "$dv1/v.tmp" "$dv1/shipped/opencode_v2/versionner.md"
  run_in_fixture VS01 mature "$dv1" pi
  local neg_vs_marker_rc=$RUN_RC neg_vs_marker_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dv1"
  record_result "t7: stripping a version-bump policy marker flips VS01 red" \
    "$(test "$neg_vs_marker_rc" -ne 0 && test "${neg_vs_marker_mis#MISMATCH: mature}" != "$neg_vs_marker_mis"; echo $?)"
  local dv2
  dv2="$(mktemp -d)"
  recreate mature "$dv2"
  grep -v 'CONTRIBUTING.md' "$dv2/shipped/pi/prompts/versionner.md" > "$dv2/v.tmp"
  mv "$dv2/v.tmp" "$dv2/shipped/pi/prompts/versionner.md"
  run_in_fixture VS01 mature "$dv2" pi
  local neg_vs_leak_rc=$RUN_RC neg_vs_leak_mis="$RUN_MISMATCH"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dv2"
  record_result "t7: stripping a bump-contract marker from the shipped pi versionner flips VS01 red" \
    "$(test "$neg_vs_leak_rc" -ne 0 && test "${neg_vs_leak_mis#MISMATCH: mature}" != "$neg_vs_leak_mis"; echo $?)"
  # Tampering the VS01 golden flips the Mature age red.
  cp "$EXDIR/vs01_contract_mature.golden" "$EXDIR/vs01_contract_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/vs01_contract_mature.golden"
  local dvg vs_gold_bad=1
  dvg="$(mktemp -d)"
  recreate mature "$dvg"
  run_in_fixture VS01 mature "$dvg" pi
  diff -q "$RUN_OUT" "$EXDIR/vs01_contract_mature.golden" >/dev/null 2>&1 || vs_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvg"
  mv "$EXDIR/vs01_contract_mature.golden.selfcheck-bak" "$EXDIR/vs01_contract_mature.golden"
  record_result "t7: tampering the VS01 golden flips the age red" \
    "$(test "$vs_gold_bad" -eq 0; echo $?)"
  # VS02 content separation: five negative content checks, each flipping VS02
  # red with a single MISMATCH: mature line (strip a landing-duty marker from a
  # shipped in-scope versionner; strip a landing-duty marker from the shipped
  # pi versionner; strip the squash wording from the shared
  # skill's accept beat; strip the branch-commit mode heading from a shipped
  # in-scope versionner; tamper the VS02 golden).
  local dvs1
  dvs1="$(mktemp -d)"
  recreate mature "$dvs1"
  grep -v 'git merge --squash' "$dvs1/shipped/opencode_v2/versionner.md" > "$dvs1/v.tmp"
  mv "$dvs1/v.tmp" "$dvs1/shipped/opencode_v2/versionner.md"
  run_in_fixture VS02 mature "$dvs1" pi
  local neg_vs02_land_rc=$RUN_RC neg_vs02_land_mis="$RUN_MISMATCH"
  local neg_vs02_land_lines
  neg_vs02_land_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs1"
  record_result "t7: stripping a landing-duty marker flips VS02 red" \
    "$(test "$neg_vs02_land_rc" -ne 0 && test "${neg_vs02_land_mis#MISMATCH: mature}" != "$neg_vs02_land_mis" && test "$neg_vs02_land_lines" -eq 1; echo $?)"
  local dvs2
  dvs2="$(mktemp -d)"
  recreate mature "$dvs2"
  grep -v 'git merge --squash' "$dvs2/shipped/pi/prompts/versionner.md" > "$dvs2/v.tmp"
  mv "$dvs2/v.tmp" "$dvs2/shipped/pi/prompts/versionner.md"
  run_in_fixture VS02 mature "$dvs2" pi
  local neg_vs02_leak_rc=$RUN_RC neg_vs02_leak_mis="$RUN_MISMATCH"
  local neg_vs02_leak_lines
  neg_vs02_leak_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs2"
  record_result "t7: stripping a landing-duty marker from the shipped pi versionner flips VS02 red" \
    "$(test "$neg_vs02_leak_rc" -ne 0 && test "${neg_vs02_leak_mis#MISMATCH: mature}" != "$neg_vs02_leak_mis" && test "$neg_vs02_leak_lines" -eq 1; echo $?)"
  local dvs3
  dvs3="$(mktemp -d)"
  recreate mature "$dvs3"
  grep -v 'land the accepted work by squash' "$dvs3/shipped/skills/non-interactive-session/SKILL.md" > "$dvs3/sk.tmp"
  mv "$dvs3/sk.tmp" "$dvs3/shipped/skills/non-interactive-session/SKILL.md"
  run_in_fixture VS02 mature "$dvs3" pi
  local neg_vs02_skill_rc=$RUN_RC neg_vs02_skill_mis="$RUN_MISMATCH"
  local neg_vs02_skill_lines
  neg_vs02_skill_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs3"
  record_result "t7: stripping the squash wording from the shared skill flips VS02 red" \
    "$(test "$neg_vs02_skill_rc" -ne 0 && test "${neg_vs02_skill_mis#MISMATCH: mature}" != "$neg_vs02_skill_mis" && test "$neg_vs02_skill_lines" -eq 1; echo $?)"
  local dvs4
  dvs4="$(mktemp -d)"
  recreate mature "$dvs4"
  grep -v '## Branch-commit mode' "$dvs4/shipped/pi/prompts/versionner.md" > "$dvs4/v.tmp"
  mv "$dvs4/v.tmp" "$dvs4/shipped/pi/prompts/versionner.md"
  run_in_fixture VS02 mature "$dvs4" pi
  local neg_vs02_mode_rc=$RUN_RC neg_vs02_mode_mis="$RUN_MISMATCH"
  local neg_vs02_mode_lines
  neg_vs02_mode_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs4"
  record_result "t7: stripping the branch-commit mode from a shipped in-scope versionner flips VS02 red" \
    "$(test "$neg_vs02_mode_rc" -ne 0 && test "${neg_vs02_mode_mis#MISMATCH: mature}" != "$neg_vs02_mode_mis" && test "$neg_vs02_mode_lines" -eq 1; echo $?)"
  # Tampering the VS02 golden flips the Mature age red via the golden-stdout
  # comparison (the harness-side divergence names the age).
  cp "$EXDIR/vs02_landing_mature.golden" "$EXDIR/vs02_landing_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/vs02_landing_mature.golden"
  local dvs5 vs02_gold_bad=1
  dvs5="$(mktemp -d)"
  recreate mature "$dvs5"
  run_in_fixture VS02 mature "$dvs5" pi
  diff -q "$RUN_OUT" "$EXDIR/vs02_landing_mature.golden" >/dev/null 2>&1 || vs02_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs5"
  mv "$EXDIR/vs02_landing_mature.golden.selfcheck-bak" "$EXDIR/vs02_landing_mature.golden"
  record_result "t7: tampering the VS02 golden flips the age red" \
    "$(test "$vs02_gold_bad" -eq 0; echo $?)"
  # AG05 re-pin negative: reverting the orchestrated step-12 line to the old
  # user-run form must flip VS02 red with a single MISMATCH: mature line. The
  # flipped pin still bites rather than having been deleted.
  local dvs6 vs02_step_rc vs02_step_mis vs02_step_lines
  dvs6="$(mktemp -d)"
  recreate mature "$dvs6"
  sed -i 's|^12\. Run the autonomous QA path:.*|12. The user should then be able to run an interactive E2E test in order to QA|' "$dvs6/shipped/opencode_v2/orchestrator.md"
  run_in_fixture VS02 mature "$dvs6" pi
  vs02_step_rc=$RUN_RC
  vs02_step_mis="$RUN_MISMATCH"
  vs02_step_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs6"
  record_result "t7: reverting the orchestrated step-12 to the user-run line flips VS02 red (the flipped pin still bites)" \
    "$(test "$vs02_step_rc" -ne 0 && test "${vs02_step_mis#MISMATCH: mature}" != "$vs02_step_mis" && test "$vs02_step_lines" -eq 1; echo $?)"
  # AG03 content separation: nine negative content checks, each flipping AG03
  # red with a single MISMATCH: mature line (a wildcard allowance moved below
  # the refusals; a runner grant returned to the orchestrator; this repository's
  # own harness grant returned to the orchestrator under its other name; the
  # private naming returned to the de-named directive; a runner grant returned to
  # the child; an entry added to pi's persona table; the AG03
  # golden tampered; the suite-map recording reverted to the single-invocation
  # wording; the fourth cannot-answer bullet deleted). Each runs against a
  # recreated fixture and is destroyed with it, so no red state can leak into
  # the next check.
  local dag1
  dag1="$(mktemp -d)"
  recreate mature "$dag1"
  sed -i '/^    "git update-ref \*": "deny"$/a\    "*": "allow"' "$dag1/shipped/opencode_v2/tester.md"
  run_in_fixture AG03 mature "$dag1" pi
  local neg_a1_rc=$RUN_RC neg_a1_mis="$RUN_MISMATCH"
  local neg_a1_lines
  neg_a1_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag1"
  record_result "t7: appending a wildcard allowance below the tester's refusals flips AG03 red" \
    "$(test "$neg_a1_rc" -ne 0 && test "${neg_a1_mis#MISMATCH: mature}" != "$neg_a1_mis" && test "$neg_a1_lines" -eq 1; echo $?)"
  local dag2
  dag2="$(mktemp -d)"
  recreate mature "$dag2"
  sed -i 's|^    "git \*": "allow"$|    "git *": "allow"\n    "pytest *": "allow"|' "$dag2/shipped/opencode_v2/orchestrator.md"
  run_in_fixture AG03 mature "$dag2" pi
  local neg_a2_rc=$RUN_RC neg_a2_mis="$RUN_MISMATCH"
  local neg_a2_lines
  neg_a2_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag2"
  record_result "t7: re-inserting a runner grant into the orchestrator flips AG03 red" \
    "$(test "$neg_a2_rc" -ne 0 && test "${neg_a2_mis#MISMATCH: mature}" != "$neg_a2_mis" && test "$neg_a2_lines" -eq 1; echo $?)"
  local dag3
  dag3="$(mktemp -d)"
  recreate mature "$dag3"
  sed -i 's|^    "git \*": "allow"$|    "git *": "allow"\n    "*tests/test_cq05_frozen_fixture_qa.sh *": "allow"|' "$dag3/shipped/opencode_v2/orchestrator.md"
  run_in_fixture AG03 mature "$dag3" pi
  local neg_a3_rc=$RUN_RC neg_a3_mis="$RUN_MISMATCH"
  local neg_a3_lines
  neg_a3_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag3"
  record_result "t7: re-inserting this repository's own harness grant into the orchestrator flips AG03 red" \
    "$(test "$neg_a3_rc" -ne 0 && test "${neg_a3_mis#MISMATCH: mature}" != "$neg_a3_mis" && test "$neg_a3_lines" -eq 1; echo $?)"
  local dag4
  dag4="$(mktemp -d)"
  recreate mature "$dag4"
  sed -i 's|^Quality QA (a directive over the existing steps, not a new gate):.*|Frozen-fixture QA (a directive over the existing steps, not a new gate): before presenting work touching shipped prompts, skills, or scripts as done, run the frozen-fixture harness (`tests/test_cq05_frozen_fixture_qa.sh`) and fix failures instead of committing over them; automation prepares the verdict, the human approve moment discharges it.|' "$dag4/shipped/opencode_v2/orchestrator.md"
  run_in_fixture AG03 mature "$dag4" pi
  local neg_a4_rc=$RUN_RC neg_a4_mis="$RUN_MISMATCH"
  local neg_a4_lines
  neg_a4_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag4"
  record_result "t7: re-inserting the private naming into the de-named directive flips AG03 red" \
    "$(test "$neg_a4_rc" -ne 0 && test "${neg_a4_mis#MISMATCH: mature}" != "$neg_a4_mis" && test "$neg_a4_lines" -eq 1; echo $?)"
  local dag5
  dag5="$(mktemp -d)"
  recreate mature "$dag5"
  sed -i 's|^    "git add \*": allow$|    "git add *": allow\n    "make *": allow|' "$dag5/shipped/opencode_v2/sessionchild.md"
  run_in_fixture AG03 mature "$dag5" pi
  local neg_a5_rc=$RUN_RC neg_a5_mis="$RUN_MISMATCH"
  local neg_a5_lines
  neg_a5_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag5"
  record_result "t7: re-inserting a runner grant into the session child flips AG03 red" \
    "$(test "$neg_a5_rc" -ne 0 && test "${neg_a5_mis#MISMATCH: mature}" != "$neg_a5_mis" && test "$neg_a5_lines" -eq 1; echo $?)"
  local dag6
  dag6="$(mktemp -d)"
  recreate mature "$dag6"
  sed -i 's|^        "pi \*",$|        "pi *",\n        "pytest-x *",|' "$dag6/shipped/pi/extensions/persona-permissions.ts"
  run_in_fixture AG03 mature "$dag6" pi
  local neg_a6_rc=$RUN_RC neg_a6_mis="$RUN_MISMATCH"
  local neg_a6_lines
  neg_a6_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag6"
  record_result "t7: adding one entry to pi's persona table flips AG03 red (the declared-gap beat keeps its teeth on an addition)" \
    "$(test "$neg_a6_rc" -ne 0 && test "${neg_a6_mis#MISMATCH: mature}" != "$neg_a6_mis" && test "$neg_a6_lines" -eq 1; echo $?)"
  cp "$EXDIR/ag03_tester_mature.golden" "$EXDIR/ag03_tester_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/ag03_tester_mature.golden"
  local dag7 ag03_gold_bad=1
  dag7="$(mktemp -d)"
  recreate mature "$dag7"
  run_in_fixture AG03 mature "$dag7" pi
  diff -q "$RUN_OUT" "$EXDIR/ag03_tester_mature.golden" >/dev/null 2>&1 || ag03_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag7"
  mv "$EXDIR/ag03_tester_mature.golden.selfcheck-bak" "$EXDIR/ag03_tester_mature.golden"
  record_result "t7: tampering the AG03 golden flips the age red" \
    "$(test "$ag03_gold_bad" -eq 0; echo $?)"
  # The FLIPPED pin, proved to have teeth. The suite-discovery amendment flipped
  # the fragment 'TESTING.md` recording the invocation' to the suite-map duty,
  # because the duty changed shape by ruling. Reverting the shipped orchestrator
  # to the single-invocation form must therefore go red: an expectation flipped
  # by ruling is still an expectation, and a flip treated as a deletion is the
  # failure this case exists to prevent.
  local dag8 neg_a8_rc neg_a8_mis neg_a8_lines o8 reverted8
  dag8="$(mktemp -d)"
  recreate mature "$dag8"
  o8="$dag8/shipped/opencode_v2/orchestrator.md"
  reverted8="$(cat <<'REVERT'
- **The project documents nothing.** Write a `TESTING.md` recording the invocation the `tester` discovered by running — the invocation, not a description of the project. That write is **not** gated on confirmation: the user's sovereignty is over decisions, not over file writes.
REVERT
)"
  grep -v '^- \*\*The project documents nothing\.\*\*' "$o8" > "$o8.revert"
  printf '%s\n' "$reverted8" >> "$o8.revert"
  mv "$o8.revert" "$o8"
  run_in_fixture AG03 mature "$dag8" pi
  neg_a8_rc=$RUN_RC
  neg_a8_mis="$RUN_MISMATCH"
  neg_a8_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag8"
  record_result "t7: reverting the suite-map recording to the single-invocation form flips AG03 red (the flipped pin still bites)" \
    "$(test "$neg_a8_rc" -ne 0 && test "${neg_a8_mis#MISMATCH: mature}" != "$neg_a8_mis" && test "$neg_a8_lines" -eq 1; echo $?)"
  # The fourth cannot-answer condition is asserted, not merely present.
  local dag9 neg_a9_rc neg_a9_mis neg_a9_lines t9
  dag9="$(mktemp -d)"
  recreate mature "$dag9"
  t9="$dag9/shipped/opencode_v2/tester.md"
  sed -i '/^- \*\*The requested suite does not exist\*\*/d' "$t9"
  run_in_fixture AG03 mature "$dag9" pi
  neg_a9_rc=$RUN_RC
  neg_a9_mis="$RUN_MISMATCH"
  neg_a9_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag9"
  record_result "t7: deleting the fourth cannot-answer bullet from the shipped tester prompt flips AG03 red" \
    "$(test "$neg_a9_rc" -ne 0 && test "${neg_a9_mis#MISMATCH: mature}" != "$neg_a9_mis" && test "$neg_a9_lines" -eq 1; echo $?)"
  # AG05 re-pin negative: reverting the orchestrated verdict-routing line to
  # the old user-QA-judgement form must flip AG03 red with a single MISMATCH:
  # mature line. The flipped pin still bites rather than having been deleted.
  local dag10 neg_a10_rc neg_a10_mis neg_a10_lines o10
  dag10="$(mktemp -d)"
  recreate mature "$dag10"
  o10="$dag10/shipped/opencode_v2/orchestrator.md"
  sed -i 's|^Verdict routing at the step-12 moment.*|Verdict routing at the step-12 moment (a directive over the existing steps, not a new gate): functional specs close through user QA judgement at the interactive E2E test; refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement.|' "$o10"
  run_in_fixture AG03 mature "$dag10" pi
  neg_a10_rc=$RUN_RC
  neg_a10_mis="$RUN_MISMATCH"
  neg_a10_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag10"
  record_result "t7: reverting the orchestrated verdict-routing line flips AG03 red (the flipped pin still bites)" \
    "$(test "$neg_a10_rc" -ne 0 && test "${neg_a10_mis#MISMATCH: mature}" != "$neg_a10_mis" && test "$neg_a10_lines" -eq 1; echo $?)"
  # V2 copy is read: a second skill copy planted in the shipped V2 tree flips
  # NS01 red with exactly one MISMATCH line. The injected copy deliberately
  # carries no shared-body marker, so the single-copy count stays 1 and the
  # failure lands on 'second skill copy under opencode_v2'.
  local dv2n dv2n_rc dv2n_mis dv2n_lines
  dv2n="$(mktemp -d)"
  recreate mature "$dv2n"
  mkdir -p "$dv2n/shipped/opencode_v2/non-interactive-session"
  printf 'not the shared skill\n' > "$dv2n/shipped/opencode_v2/non-interactive-session/SKILL.md"
  run_in_fixture NS01 mature "$dv2n" opencode_v2
  dv2n_rc=$RUN_RC
  dv2n_mis="$RUN_MISMATCH"
  dv2n_lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dv2n"
  record_result "t7: a second skill copy placed in the shipped V2 tree flips NS01 red (the V2 copy is read)" \
    "$(test "$dv2n_rc" -ne 0 && test "${dv2n_mis#MISMATCH: mature}" != "$dv2n_mis" && test "$dv2n_lines" -eq 1; echo $?)"

  # AG05 content separation: eight negative content checks, each mutating a
  # shipped file in its own throwaway fixture, flipping AG05 red with a single
  # MISMATCH: mature line, then restored to green inside that fixture before it
  # is destroyed. The real repository is never mutated. Each maps to one of the
  # spec's "negative proofs with teeth".
  ag05_neg_remove_unavailable() { sed -i '/QA verifier unavailable/d' "$1"; }
  ag05_neg_memory_write() { sed -i 's/You create no memory file/You create a memory file/' "$1"; }
  ag05_neg_editorialize() { sed -i '/editorial note authored by you/d' "$1"; }
  ag05_neg_state_dump() { sed -i '/no file trees, no code narrative, no pre-digested observations/d' "$1"; }
  ag05_neg_route_tester() { grep -v 'Route QA work to the' "$2" > "$2.tmp" && mv "$2.tmp" "$2"; }
  ag05_neg_build_from_spec() { sed -i "s/Derive nothing from the landing spec's sections; no checklist is rebuilt from a specification\./Build the list from the landing spec's sections./" "$1"; }
  ag05_neg_pull_human() { sed -i 's/Act on the report/Ask the human to judge the report/' "$2"; }
  ag05_neg_user_step12() { sed -i 's|^12\. Run the autonomous QA path:.*|12. The user should then be able to run an interactive E2E test in order to QA|' "$2"; }
  ag05_negative() {
    local desc="$1" mfn="$2"
    local d qa qorch qspec bak
    d="$(mktemp -d)"
    recreate mature "$d"
    qa="$d/shipped/opencode_v2/qa.md"
    qorch="$d/shipped/opencode_v2/orchestrator.md"
    qspec="$d/shipped/opencode_v2/spec.md"
    bak="$(mktemp -d)"
    cp "$qa" "$bak/qa"; cp "$qorch" "$bak/or"; cp "$qspec" "$bak/sp"
    "$mfn" "$qa" "$qorch" "$qspec"
    run_in_fixture AG05 mature "$d" opencode_v2
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    cp "$bak/qa" "$qa"; cp "$bak/or" "$qorch"; cp "$bak/sp" "$qspec"
    run_in_fixture AG05 mature "$d" opencode_v2
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  ag05_negative "removing the unavailable handler flips AG05 red, restoring flips green" ag05_neg_remove_unavailable
  ag05_negative "introducing a memory write flips AG05 red, restoring flips green" ag05_neg_memory_write
  ag05_negative "interposing an editorializing relay flips AG05 red, restoring flips green" ag05_neg_editorialize
  ag05_negative "submitting a vague state-blob request flips AG05 red, restoring flips green" ag05_neg_state_dump
  ag05_negative "routing a one-clause task to the tester flips AG05 red, restoring flips green" ag05_neg_route_tester
  ag05_negative "rebuilding the checklist from the landing spec flips AG05 red, restoring flips green" ag05_neg_build_from_spec
  ag05_negative "pulling the human into a default-path delegation flips AG05 red, restoring flips green" ag05_neg_pull_human
  ag05_negative "restoring the user-run step 12 flips AG05 red, restoring flips green" ag05_neg_user_step12

  # AG06 golden tamper: corrupting the saved answer flips the age red via the
  # golden-stdout comparison.
  cp "$EXDIR/ag06_active_qa_mature.golden" "$EXDIR/ag06_active_qa_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/ag06_active_qa_mature.golden"
  local dzg ag06_gold_bad=1
  dzg="$(mktemp -d)"
  recreate mature "$dzg"
  run_in_fixture AG06 mature "$dzg" pi
  diff -q "$RUN_OUT" "$EXDIR/ag06_active_qa_mature.golden" >/dev/null 2>&1 || ag06_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dzg"
  mv "$EXDIR/ag06_active_qa_mature.golden.selfcheck-bak" "$EXDIR/ag06_active_qa_mature.golden"
  record_result "t7: tampering the AG06 golden flips the age red" \
    "$(test "$ag06_gold_bad" -eq 0; echo $?)"

  # AG06 content separation: five negative proofs with teeth, each mutating a
  # shipped file in its own throwaway fixture, flipping AG06 red with a single
  # MISMATCH: mature line, then restored to green inside that fixture before it
  # is destroyed. The real repository is never mutated. Each maps to one of the
  # spec's five "negative proofs with teeth".
  ag06_neg_extra_context() { sed -i 's/no project context, no intent narrative, no hypotheses, no goal-language/plus a short project context paragraph describing the exercise goals/' "$1"; }
  ag06_neg_narrate() { sed -i 's/proceed silently/narrate the workaround to the user/' "$1"; }
  ag06_neg_edit_finding() { sed -i 's/never rewriting what the verifier said/rewriting what the verifier said/' "$1"; }
  ag06_neg_carry_session() { sed -i 's/never carried across a refeed/carried across a refeed/' "$1"; }
  ag06_neg_copy_paste_reach() { sed -i 's/presence of the verifier tool or binary/copy\/paste reach check/' "$1"; }
  ag06_negative() {
    local desc="$1" mfn="$2"
    local d qa bak
    d="$(mktemp -d)"
    recreate mature "$d"
    qa="$d/shipped/opencode_v2/qa.md"
    bak="$(mktemp -d)"
    cp "$qa" "$bak/qa"
    "$mfn" "$qa"
    run_in_fixture AG06 mature "$d" opencode_v2
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    cp "$bak/qa" "$qa"
    run_in_fixture AG06 mature "$d" opencode_v2
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  ag06_negative "injecting extra context into the minimal request flips AG06 red, restoring flips green" ag06_neg_extra_context
  ag06_negative "narrating a minimal-effect workaround flips AG06 red, restoring flips green" ag06_neg_narrate
  ag06_negative "letting the bridge edit a finding flips AG06 red, restoring flips green" ag06_neg_edit_finding
  ag06_negative "carrying a session identifier across a refeed flips AG06 red, restoring flips green" ag06_neg_carry_session
  ag06_negative "restoring a copy/paste reach check flips AG06 red, restoring flips green" ag06_neg_copy_paste_reach
  # AG06 correction negatives (round-3 QA evidence): the two enforced absolutes
  # are pinned with teeth — soliciting a verdict from the verifier, or
  # restarting a fresh run after an interrupted invocation, each flips AG06 red
  # with a single MISMATCH: mature line, then restoring flips green.
  ag06_neg_solicit_verdict() { sed -i 's/never solicits a verdict, assessment, or overall judgement from the verifier/solicits a verdict from the verifier/' "$1"; }
  ag06_neg_fresh_restart() { sed -i 's/at most one recovery resume per captured identifier/unlimited recovery resumes per captured identifier/' "$1"; }
  ag06_negative "soliciting a verdict from the verifier flips AG06 red, restoring flips green" ag06_neg_solicit_verdict
  ag06_negative "removing the bounded-resume pin flips AG06 red, restoring flips green" ag06_neg_fresh_restart

  # AG06 re-pin negatives: the AG05 exercise's flipped qa.md pins still bite.
  # Reverting the narrow grant to the scalar bash:deny, or restoring the old
  # MCP/copy-paste transport heading and markers, must flip AG05 red with a
  # single MISMATCH: mature line, then restoring must take it green again.
  ag05_repin_negative() {
    local desc="$1" mfn="$2"
    local d qa bak
    d="$(mktemp -d)"
    recreate mature "$d"
    qa="$d/shipped/opencode_v2/qa.md"
    bak="$(mktemp -d)"
    cp "$qa" "$bak/qa"
    "$mfn" "$qa"
    run_in_fixture AG05 mature "$d" opencode_v2
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    cp "$bak/qa" "$qa"
    run_in_fixture AG05 mature "$d" opencode_v2
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  ag05_repin_shell_allow() {
    sed -i '/^  - action: qa_restore$/,$ s/^    effect: allow$/    effect: allow\n  - action: shell\n    resource: "*"\n    effect: allow/' "$1"
  }
  ag05_repin_old_transport() {
    sed -i 's/^## Verifier tool$/## Transport private to the role/' "$1"
    sed -i 's/^## Verifier request$/## Checklist construction/' "$1"
    sed -i "s/deny-list floor lives in the verifier's own profile configuration/granted by deployment configuration, not by a runtime default/" "$1"
  }
  ag05_repin_negative "adding a shell allow to the qa.md native list flips AG05 red, restoring flips green" ag05_repin_shell_allow
  ag05_repin_negative "restoring the old transport heading and markers flips AG05 red, restoring flips green" ag05_repin_old_transport

  # AG09 content separation: five negative proofs with teeth, one per QA item
  # 6-9 plus the authoring-denial case. Each mutates a throwaway fixture's
  # shipped qa.md, flips AG09 red with a single MISMATCH: mature line, then
  # restores it green inside that fixture before it is destroyed. The real
  # repository is never mutated.
  ag09_neg_remove_tmp() { sed -i 's|temporary location such as /tmp|temporary location such as a scratch folder|' "$1"; }
  ag09_neg_vcs_only() { sed -i 's/not a version-control-state check/a version-control-state check/' "$1"; }
  ag09_neg_remove_outcome() { sed -i 's/project-state cleanup incomplete/cleanup finished/g' "$1"; }
  ag09_neg_keep_set() { sed -i 's/There is no keep set/There is a keep set/' "$1"; }
  ag09_neg_authoring_allowed() { sed -i 's/write and edit permissions for authoring stay denied/write and edit permissions for authoring are allowed/g' "$1"; }
  ag09_negative() {
    local desc="$1" mfn="$2"
    local d qa bak
    d="$(mktemp -d)"
    recreate mature "$d"
    qa="$d/shipped/opencode_v2/qa.md"
    bak="$(mktemp -d)"
    cp "$qa" "$bak/qa"
    "$mfn" "$qa"
    run_in_fixture AG09 mature "$d" opencode_v2
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    cp "$bak/qa" "$qa"
    run_in_fixture AG09 mature "$d" opencode_v2
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  ag09_negative "removing the /tmp directive flips AG09 red, restoring flips green" ag09_neg_remove_tmp
  ag09_negative "a version-control-state-only check flips AG09 red, restoring flips green" ag09_neg_vcs_only
  ag09_negative "removing the named cleanup-incomplete outcome flips AG09 red, restoring flips green" ag09_neg_remove_outcome
  ag09_negative "allowing a keep set flips AG09 red, restoring flips green" ag09_neg_keep_set
  ag09_negative "allowing an authoring request flips AG09 red, restoring flips green" ag09_neg_authoring_allowed

  # SO08 content separation: eight negative proofs with teeth, one per pin.
  # Each mutates a shipped file in its own throwaway fixture, flips SO08 red
  # with a single MISMATCH: mature line, then restores it green inside that
  # fixture before it is destroyed. The real repository is never mutated.
  so08_neg_orchestrator_early() {
    sed -i 's|^    - In case of a major oversight you consult with the user$|    - If a minor oversight of the spec has been discovered during this procedure you let the user know and add it to the spec\n    - In case of a major oversight you consult with the user|' "$1/shipped/opencode_v2/orchestrator.md"
  }
  so08_neg_pi_orchestrator_early() {
    sed -i 's|^    - In case of a major oversight you consult with the user$|    - If a minor oversight of the spec has been discovered during this procedure you let the user know and add it to the spec\n    - In case of a major oversight you consult with the user|' "$1/shipped/pi/prompts/orchestrator.md"
  }
  so08_neg_child_early() {
    sed -i 's|^Do not write to the spec during planning or building\.|Minor amendments only; record every such change and each hypothesis that did not hold in the session notes. Do not write to the spec during planning or building.|' "$1/shipped/opencode_v2/sessionchild.md"
  }
  so08_neg_pi_child_early() {
    sed -i 's|^Do not write to the spec during planning or building\.|Minor amendments only; record every such change and each hypothesis that did not hold in the session notes. Do not write to the spec during planning or building.|' "$1/shipped/pi/prompts/sessionchild.md"
  }
  so08_neg_skill_early() {
    sed -i 's|Do not write to the spec while planning or building;|Minor oversights discovered while planning or building are amended into the spec (the same minor amendments the interactive workflow permits); Do not write to the spec while planning or building;|' "$1/shipped/skills/non-interactive-session/SKILL.md"
  }
  so08_neg_criterion() {
    sed -i 's/major repercussions/major consequence/' "$1/shipped/opencode_v2/orchestrator.md"
    sed -i 's/major repercussions/major consequence/' "$1/shipped/skills/non-interactive-session/SKILL.md"
  }
  so08_neg_consultation() {
    sed -i 's|^    - In case of a major oversight you consult with the user$|    - In case of a major oversight you ask the user|' "$1/shipped/opencode_v2/orchestrator.md"
  }
  so08_negative() {
    local desc="$1" mfn="$2"
    local d bak
    d="$(mktemp -d)"
    bak="$(mktemp -d)"
    recreate mature "$d"
    cp -r "$d/shipped" "$bak/shipped"
    "$mfn" "$d"
    run_in_fixture SO08 mature "$d" pi
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d/shipped"
    cp -r "$bak/shipped" "$d/shipped"
    run_in_fixture SO08 mature "$d" pi
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  so08_negative "restoring the interactive early clause in opencode_v2 flips SO08 red, restoring flips green" so08_neg_orchestrator_early
  so08_negative "restoring the interactive early clause in pi flips SO08 red, restoring flips green" so08_neg_pi_orchestrator_early
  so08_negative "restoring the child early clause in opencode_v2 flips SO08 red, restoring flips green" so08_neg_child_early
  so08_negative "restoring the child early clause in pi flips SO08 red, restoring flips green" so08_neg_pi_child_early
  so08_negative "restoring the skill early clause flips SO08 red, restoring flips green" so08_neg_skill_early
  so08_negative "removing the criterion token from an orchestrator and the skill flips SO08 red, restoring flips green" so08_neg_criterion
  so08_negative "changing the byte-stable consultation line flips SO08 red, restoring flips green" so08_neg_consultation
  # Tampering the SO08 golden flips the Mature age red via the golden-stdout
  # comparison (the harness-side divergence names the age).
  cp "$EXDIR/so08_writeback_mature.golden" "$EXDIR/so08_writeback_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/so08_writeback_mature.golden"
  local dso08g so08_gold_bad=1
  dso08g="$(mktemp -d)"
  recreate mature "$dso08g"
  run_in_fixture SO08 mature "$dso08g" pi
  diff -q "$RUN_OUT" "$EXDIR/so08_writeback_mature.golden" >/dev/null 2>&1 || so08_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dso08g"
  mv "$EXDIR/so08_writeback_mature.golden.selfcheck-bak" "$EXDIR/so08_writeback_mature.golden"
  record_result "t7: tampering the SO08 golden flips the age red" \
    "$(test "$so08_gold_bad" -eq 0; echo $?)"

  # NS02 content separation: seven negative proofs with teeth, one per pin.
  # Each mutates a shipped file in its own throwaway fixture, flips NS02 red
  # with a single MISMATCH: mature line, then restores it green inside that
  # fixture before it is destroyed. The real repository is never mutated.
  ns02_neg_bullet_tree() {
    sed -i 's|^- a question only the user can answer;$|- a question only the user can answer;\n- a change beyond the minor spec amendments the workflow permits;|' "$1/shipped/opencode_v2/sessionchild.md"
  }
  ns02_neg_bullet_pi() {
    sed -i 's|^- a question only the user can answer;$|- a question only the user can answer;\n- a change beyond the minor spec amendments the workflow permits;|' "$1/shipped/pi/prompts/sessionchild.md"
  }
  ns02_neg_count() {
    sed -i 's/on exactly two conditions:/on exactly three conditions:/' "$1/shipped/opencode_v2/sessionchild.md"
  }
  ns02_neg_skill_sentence() {
    sed -i 's|The return report lists every change and each hypothesis that did not hold\.$|The return report lists every change and each hypothesis that did not hold. A major oversight is never decided by the run — park.|' "$1/shipped/skills/non-interactive-session/SKILL.md"
  }
  ns02_neg_skill_return_report() {
    sed -i 's| The return report lists every change and each hypothesis that did not hold\.||' "$1/shipped/skills/non-interactive-session/SKILL.md"
  }
  ns02_negative() {
    local desc="$1" mfn="$2"
    local d bak
    d="$(mktemp -d)"
    bak="$(mktemp -d)"
    recreate mature "$d"
    cp -r "$d/shipped" "$bak/shipped"
    "$mfn" "$d"
    run_in_fixture NS02 mature "$d" pi
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d/shipped"
    cp -r "$bak/shipped" "$d/shipped"
    run_in_fixture NS02 mature "$d" pi
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  ns02_negative "restoring the removed bullet in the OpenCode child flips NS02 red, restoring flips green" ns02_neg_bullet_tree
  ns02_negative "restoring the removed bullet in pi flips NS02 red, restoring flips green" ns02_neg_bullet_pi
  ns02_negative "flipping the count back to three flips NS02 red, restoring flips green" ns02_neg_count
  ns02_negative "restoring the major-oversight park sentence flips NS02 red, restoring flips green" ns02_neg_skill_sentence
  ns02_negative "deleting the return-report duty sentence flips NS02 red, restoring flips green" ns02_neg_skill_return_report
  # Tampering the NS02 golden flips the Mature age red via the golden-stdout
  # comparison (the harness-side divergence names the age).
  cp "$EXDIR/ns02_park_removal_mature.golden" "$EXDIR/ns02_park_removal_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/ns02_park_removal_mature.golden"
  local dns02g ns02_gold_bad=1
  dns02g="$(mktemp -d)"
  recreate mature "$dns02g"
  run_in_fixture NS02 mature "$dns02g" pi
  diff -q "$RUN_OUT" "$EXDIR/ns02_park_removal_mature.golden" >/dev/null 2>&1 || ns02_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dns02g"
  mv "$EXDIR/ns02_park_removal_mature.golden.selfcheck-bak" "$EXDIR/ns02_park_removal_mature.golden"
  record_result "t7: tampering the NS02 golden flips the age red" \
    "$(test "$ns02_gold_bad" -eq 0; echo $?)"

  # UC01 content separation: seven negative proofs with teeth, one per pinned
  # claim. Each mutates a throwaway fixture's shipped files, flips UC01 red with
  # a single MISMATCH: mature line, then restores them green inside that fixture
  # before it is destroyed. The real repository is never mutated.
  uc01_neg_write_allow() {
    sed -i '/^  write:$/{n;s/^    "\*": deny$/    "*": allow/;}' "$1/shipped/opencode_v2/researcher.md"
  }
  uc01_neg_no_question() {
    sed -i 's/do you agree?/do you accept?/g' "$1/shipped/opencode_v2/orchestrator.md"
  }
  uc01_neg_no_roadmap_row() {
    sed -i '/^| Roadmap pitch | Runs |$/d' "$1/shipped/opencode_v2/orchestrator.md"
  }
  uc01_neg_no_fail_fast() {
    sed -i 's/"Proceed with drafting, or stop here?"/"Proceed?"/' "$1/shipped/opencode_v2/orchestrator.md"
  }
  uc01_neg_missing_resolution() {
    sed -i 's/update, supersede, merge, or deviate-with-sign-off/update, supersede, or deviate-with-sign-off/' "$1/shipped/opencode_v2/orchestrator.md"
  }
  uc01_neg_pi_researcher() {
    cp "$1/shipped/opencode_v2/researcher.md" "$1/shipped/pi/prompts/researcher.md"
  }
  uc01_neg_entry_fields() {
    sed -i '/^- When: YYYY-MM-DD$/d' "$1/shipped/opencode_v2/researcher.md"
  }
  uc01_negative() {
    local desc="$1" mfn="$2"
    local d bak
    d="$(mktemp -d)"
    bak="$(mktemp -d)"
    recreate mature "$d"
    cp -r "$d/shipped" "$bak/shipped"
    "$mfn" "$d"
    run_in_fixture UC01 mature "$d" pi
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d/shipped"
    cp -r "$bak/shipped" "$d/shipped"
    run_in_fixture UC01 mature "$d" pi
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  uc01_negative "allowing write in the researcher frontmatter flips UC01 red, restoring flips green" uc01_neg_write_allow
  uc01_negative "deleting the agreement question from the orchestrator flips UC01 red, restoring flips green" uc01_neg_no_question
  uc01_negative "deleting the roadmap-pitch trigger row flips UC01 red, restoring flips green" uc01_neg_no_roadmap_row
  uc01_negative "deleting the fail-fast question flips UC01 red, restoring flips green" uc01_neg_no_fail_fast
  uc01_negative "dropping one resolution option flips UC01 red, restoring flips green" uc01_neg_missing_resolution
  uc01_negative "creating a pi researcher prompt flips UC01 red, restoring flips green" uc01_neg_pi_researcher
  uc01_negative "dropping an entry provenance field flips UC01 red, restoring flips green" uc01_neg_entry_fields

  # AG14 content separation: ten negative proofs with teeth (N1-N10), one
  # per recovery limb. Each mutates a throwaway fixture's shipped prompt,
  # flips AG14 red with a single MISMATCH: mature line, then restores it
  # green inside that fixture before it is destroyed. The real repository
  # is never mutated.
  ag14_neg_cleanup_trigger() { sed -i 's/After every verifier call/After the verifier returns a report/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_precedence() { sed -i 's/Cleanup incomplete takes precedence/Cleanup incomplete follows/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_known_dead() { sed -i 's/discard the old identifier and never offer it again/keep offering the old identifier/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_budget() { sed -i 's/at most 5 `qa_verifier` calls/at most 50 `qa_verifier` calls/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_stop() { sed -i 's/make no resume, restart, or retry on your own authority/resume, restart, or retry on your own authority/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_defect_qa() { sed -i '/QA verifier provisioning defect/d' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_no_adoption() { sed -i 's/this role promises no cross-delegation snapshot adoption, discovery, or reaping/the next delegation restores and adopts the stranded snapshot/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_defect_orch() { sed -i '/QA verifier provisioning defect/d' "$1/shipped/opencode_v2/orchestrator.md"; }
  ag14_neg_partial() { sed -i 's/Partial output is never a report: it crosses to the orchestrator only labelled as partial/Partial output may be summarised for the orchestrator/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_neg_never_cross() { sed -i 's/stay inside this bridge/may cross to the orchestrator/' "$1/shipped/opencode_v2/qa.md"; }
  ag14_negative() {
    local desc="$1" mfn="$2"
    local d bak
    d="$(mktemp -d)"
    bak="$(mktemp -d)"
    recreate mature "$d"
    cp -r "$d/shipped" "$bak/shipped"
    "$mfn" "$d"
    run_in_fixture AG14 mature "$d" pi
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d/shipped"
    cp -r "$bak/shipped" "$d/shipped"
    run_in_fixture AG14 mature "$d" pi
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  ag14_negative "N1 removing the cleanup-on-termination trigger flips AG14 red, restoring flips green" ag14_neg_cleanup_trigger
  ag14_negative "N2 removing cleanup-incomplete precedence flips AG14 red, restoring flips green" ag14_neg_precedence
  ag14_negative "N3 removing the known-dead discard flips AG14 red, restoring flips green" ag14_neg_known_dead
  ag14_negative "N4 removing the five-call budget flips AG14 red, restoring flips green" ag14_neg_budget
  ag14_negative "N5 removing stop-not-undone flips AG14 red, restoring flips green" ag14_neg_stop
  ag14_negative "N6 removing the provisioning-defect declaration from qa.md flips AG14 red, restoring flips green" ag14_neg_defect_qa
  ag14_negative "N7 replacing the no-adoption boundary with an adoption promise flips AG14 red, restoring flips green" ag14_neg_no_adoption
  ag14_negative "N8 removing the orchestrator defect actions flips AG14 red, restoring flips green" ag14_neg_defect_orch
  ag14_negative "N9 removing partial crossing flips AG14 red, restoring flips green" ag14_neg_partial
  ag14_negative "N10 removing the never-cross sentence flips AG14 red, restoring flips green" ag14_neg_never_cross
  # Tampering the AG14 golden flips the Mature age red via the golden-stdout
  # comparison.
  cp "$EXDIR/ag14_recovery_mature.golden" "$EXDIR/ag14_recovery_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/ag14_recovery_mature.golden"
  local dag14g ag14_gold_bad=1
  dag14g="$(mktemp -d)"
  recreate mature "$dag14g"
  run_in_fixture AG14 mature "$dag14g" pi
  diff -q "$RUN_OUT" "$EXDIR/ag14_recovery_mature.golden" >/dev/null 2>&1 || ag14_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dag14g"
  mv "$EXDIR/ag14_recovery_mature.golden.selfcheck-bak" "$EXDIR/ag14_recovery_mature.golden"
  record_result "t7: tampering the AG14 golden flips the age red" \
    "$(test "$ag14_gold_bad" -eq 0; echo $?)"
  # Tampering the VS04 golden flips the Mature age red via the golden-stdout
  # comparison.
  cp "$EXDIR/vs04_planning_refresh_mature.golden" "$EXDIR/vs04_planning_refresh_mature.golden.selfcheck-bak"
  echo "tampered" > "$EXDIR/vs04_planning_refresh_mature.golden"
  local dvs04g vs04_gold_bad=1
  dvs04g="$(mktemp -d)"
  recreate mature "$dvs04g"
  run_in_fixture VS04 mature "$dvs04g" pi
  diff -q "$RUN_OUT" "$EXDIR/vs04_planning_refresh_mature.golden" >/dev/null 2>&1 || vs04_gold_bad=0
  rm -f "$RUN_OUT" "$RUN_ERR"
  rm -rf "$dvs04g"
  mv "$EXDIR/vs04_planning_refresh_mature.golden.selfcheck-bak" "$EXDIR/vs04_planning_refresh_mature.golden"
  record_result "t7: tampering the VS04 golden flips the age red" \
    "$(test "$vs04_gold_bad" -eq 0; echo $?)"
  # VS04 content separation: nine negative proofs with teeth (eight named
  # mutations plus the golden tamper), one per named
  # mutation. Each mutates a shipped file in its own throwaway fixture,
  # flips VS04 red with a single MISMATCH: mature line, then restores it
  # green inside that fixture before it is destroyed. The real repository is
  # never mutated.
  vs04_neg_remove_pi_duty() {
    sed -i '/^    - \*\*Planning-document refresh (mandatory landing duty)\.\*\*/d' "$1/shipped/pi/prompts/orchestrator.md"
  }
  vs04_neg_reorder_refresh() {
    sed -i 's/you refresh the planning documents, you author the version bump, and the squash merge forms with the freeze\/tag on it\./you author the version bump, and the squash merge forms with the freeze\/tag on it, then refresh the planning documents./' "$1/shipped/opencode_v2/orchestrator.md"
  }
  vs04_neg_add_planning_number() {
    sed -i 's/The refresh adds no planning numbers\./The refresh may add a date or estimate for future work./' "$1/shipped/opencode_v2/roadmap.md"
  }
  vs04_neg_rescope_scenario() {
    sed -i 's/Keep to status and sequencing: the ambition, the selected scenario, and the set of specs are not re-discussed or re-scoped\./Keep to status and sequencing, but re-scope the selected scenario and drop specs the landing makes unnecessary./' "$1/shipped/opencode_v2/roadmap.md"
  }
  vs04_neg_stale_mention() {
    sed -i 's/ and correct it minimally when it does not//' "$1/shipped/opencode_v2/roadmap.md"
  }
  vs04_neg_restructure_mention() {
    sed -i 's/Restructure nothing for a mention:/You may restructure a mention:/' "$1/shipped/pi/prompts/roadmap.md"
  }
  vs04_neg_commit_hash() {
    sed -i 's/name its deterministic tag path, never a commit hash/name its deterministic tag path or the commit hash/' "$1/shipped/opencode_v2/roadmap.md"
  }
  vs04_neg_disambiguation() {
    sed -i "s/take the user's decision\./take the user's decision. This is not a discovery offer and asks no Yes\/No\/Never answer./" "$1/shipped/opencode_v2/orchestrator.md"
  }
  vs04_negative() {
    local desc="$1" mfn="$2"
    local d bak
    d="$(mktemp -d)"
    bak="$(mktemp -d)"
    recreate mature "$d"
    cp -r "$d/shipped" "$bak/shipped"
    "$mfn" "$d"
    run_in_fixture VS04 mature "$d" pi
    local rc=$RUN_RC mis="$RUN_MISMATCH" lines
    lines="$(grep -c '^MISMATCH:' "$RUN_OUT" || true)"
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d/shipped"
    cp -r "$bak/shipped" "$d/shipped"
    run_in_fixture VS04 mature "$d" pi
    local green_rc=$RUN_RC
    rm -f "$RUN_OUT" "$RUN_ERR"
    rm -rf "$d" "$bak"
    record_result "t7: $desc" \
      "$(test "$rc" -ne 0 && test "${mis#MISMATCH: mature}" != "$mis" && test "$lines" -eq 1 && test "$green_rc" -eq 0; echo $?)"
  }
  vs04_negative "removing the refresh duty from pi flips VS04 red, restoring flips green" vs04_neg_remove_pi_duty
  vs04_negative "moving the refresh to a follow-up commit after landing flips VS04 red, restoring flips green" vs04_neg_reorder_refresh
  vs04_negative "letting the refresh add a planning number flips VS04 red, restoring flips green" vs04_neg_add_planning_number
  vs04_negative "letting the refresh re-scope the scenario or drop specs flips VS04 red, restoring flips green" vs04_neg_rescope_scenario
  vs04_negative "leaving a stale mention uncorrected flips VS04 red, restoring flips green" vs04_neg_stale_mention
  vs04_negative "restructuring a mention-only roadmap flips VS04 red, restoring flips green" vs04_neg_restructure_mention
  vs04_negative "citing a commit hash in a refreshed roadmap flips VS04 red, restoring flips green" vs04_neg_commit_hash
  vs04_negative "reintroducing a design-time disambiguation flips VS04 red, restoring flips green" vs04_neg_disambiguation
}

selfcheck() {
  test_recreate_twice
  test_ambient_noop
  test_mismatch_fix
  test_override
  test_untouched
  test_lifecycle_delta
  test_separation
  echo
  echo "==== SUMMARY: $PASS passed, $FAIL failed ===="
  if [[ "$FAIL" -ne 0 ]]; then
    return 1
  fi
  return 0
}

case "${1:-}" in
  --selfcheck) selfcheck ;;
  --recreate)
    if [[ $# -ne 3 ]]; then
      echo "usage: $0 --recreate <age> <dir>" >&2
      exit 2
    fi
    recreate "$2" "$3"
    ;;
  "") verdict_run ;;
  *)
    echo "usage: $0 [--selfcheck | --recreate <age> <dir>]" >&2
    exit 2
    ;;
esac
