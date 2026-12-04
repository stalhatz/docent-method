---
code: AG04
size: small
maturity: 8
modified_date: 2026-12-04
approaches: [spec-semantics, runtime-idiom-parity, meta-managed-separation, questions-worth-asking]
implemented_git_tag: specs/agent_governance/AG04_pi_private_naming_removal.md/implemented
---

# The pi variant stops naming private quality machinery

## Introduction

A product that installs itself into someone else's project must not hand that project instructions it cannot possibly follow. This repository is such a product: it ships role prompts, a permission extension, a permission-checking suite and a readme into other people's working directories, and every word of those artifacts is read by someone who has never seen this repository and will never see inside it.

One of the standing instructions in the second runtime variant — the *pi* variant — breaks that rule. It tells the receiving project's orchestrator, as a matter of routine, to go and run a specific quality script by its path before presenting work as done. That script is this repository's own private quality machinery. It is never installed anywhere: it lives in the author's tests directory, which no deployment copies. So every pi user receives an instruction that is dead on arrival, pointing at a file they do not have — and, worse, advertising an internal tool as though it were part of what they installed.

The fix is a distinction, not a deletion. **The behaviour travels; the private naming does not.** What is true in every project on earth stays in the instruction: before you call work on the shipped prompts, skills or scripts done, run this project's tests, fix what fails rather than committing over it, let automation prepare the verdict and let a human approve it, and know that this is advice rather than a gate — with a deliberate override always available and never the normal way to work. What goes is the address: the harness's name, the file path, the `tests/…` spelling, and the internal quality-machinery name. And the reverse mistake is equally forbidden: the author's own quality machinery stays exactly as it is, because the problem is that it was advertised, not that it exists.

The user ruled on this directly — *"This has to be reverted immediately. Remove any reference of a 'frozen fixture' from all shipped artifacts."* This spec is the pi-side half of that instruction. The tester role spec (AG03) is the opencode-side half, and the two are deliberately separate.

## Current state

The pi variant ships as one package: its prompts, its permission extension, its own permission suite, and its readme all reach the user's environment together. Five places in that package name the author's private quality machinery, and they were put there by a permission review that was fixing a real defect — the pi orchestrator's shell was too narrow to run the author's own quality gate, so a grant and a directive were added together. Both were correct inside this repository. Neither was correct outside it.

The shipped directive is the sharpest instance. It sits in the pi orchestrator's workflow as a standing directive over the existing steps, and it names a script by path while telling the orchestrator to run it and fix failures rather than committing over them. A second sentence in the same prompt tells the pi orchestrator which commands its own shell covers, and that list includes "this repo's own harness" — a self-reference that is simply false in somebody else's project. The shipped persona table grants the pi orchestrator the same private path, in a spelling broad enough to accept the absolute, `./`-prefixed and shell-prefixed forms, with a comment explaining that the breadth exists because agents emit all those forms. The shipped permission suite then asserts that grant in six invocation forms, and the shipped readme's persona row repeats the claim in prose.

Two things make this a removal rather than a narrowing. First, the grant is dead everywhere it ships: no pi user has the file, so no pi user loses a capability when the entry goes. Second, the same file already carries a permanent check for exactly this class of defect — the assertion that no private quality language has leaked into the shipped builder prompts — and it is green, because the builder prompts are the two files that never carried the leak. The check is pointed at the two places where there was nothing to find.

The same defect exists in the first runtime variant and is being repaired there by the tester role spec (AG03), which owns that variant's prompt tree. AG03 does not touch the pi variant at all, by a ruling this spec does not disturb: the pi runtime cannot dispatch a subagent, so a role whose whole purpose is to be delegated to cannot exist there, and withdrawing the pi orchestrator's ability to run tests would take that ability away with nothing to replace it.

## Target state

**The pi variant's shipped artifacts name no private quality machinery.** No harness name, no script path, no repository-internal qualifier, no self-reference to a repository the recipient is not standing in. That covers the standing directive, the sentence describing the orchestrator's own shell reach, the persona table, the permission suite, and the readme row.

**The behaviour is untouched; only the address changes.** The directive keeps, in the pi variant's own idiom: run *this project's* tests before presenting work touching shipped prompts, skills or scripts as done; act on what comes back and fix failures rather than committing over them; automation prepares the verdict and the human approve moment discharges it; nothing blocks a write or a commit; forcing a commit over a failing exercise remains an explicit override path and never the normal flow. What the pi copy cannot carry is the delegation beat, because there is no tester role to delegate to — so it says plainly that the orchestrator runs the project's own tests, and stops there.

**The permission change is one entry, and it takes nothing away.** The pi orchestrator persona keeps every command it can run today: both build-task invocations, the general-purpose script host, the four other runner families, `git`, the pi client itself, the seven read-only text utilities, directory listing and search, the deployment-script grant, and the versioner-only refusal set. What goes is the single entry granting a path that exists only in this repository. The removal is the *opposite* of a narrowing: it deletes access to a file that is not there, and every test runner the pi orchestrator holds today keeps working exactly as before, in every invocation form the shipped suite already exercises.

**De-advertisement is not demolition, and the line is drawn explicitly.** The private quality harness, its frozen fixtures, its exercises and its recorded expectations stay exactly as they are, and keep their full force as this repository's own gate over its shipped prompts. Nothing under the tests directory is deleted, weakened, renamed, moved or de-registered by this spec. The prohibition is on what the shipped artifacts *say*, never on what this repository *has* — and no implementer may read "remove the reference" as "remove the harness".

**AG03's declared gap is untouched, and this spec lands beside it rather than against it.** No tester persona appears in the pi variant. No pi persona loses a test runner. The pi orchestrator and the unattended session child keep every testing permission they hold today, unchanged. The gap AG03 declared — no delegated role in that runtime, therefore no narrowing — stands exactly as declared, and this spec is not a step toward closing it or a covert attempt to route around it.

**The permanent invariant becomes leak-free in both variants.** The existing leak check stops being pointed only at the two files that were always clean and covers the shipped orchestrator prompt of each variant — this one here, the first variant's by AG03. A negative case proves it has teeth in this variant's direction too.

## Observable surface

An observer with the pi variant installed sees each of the following.

- **The standing quality directive names nothing the reader does not have.** It instructs the orchestrator to run the project's own tests before presenting work on shipped prompts, skills or scripts as done, to fix failures rather than commit over them, and it still carries the automation-prepares/human-approves split, the not-a-gate statement, and the explicit-override path. No sentence in it names a harness, a path, or an internal quality name.
- **The sentence describing the orchestrator's own shell reach no longer claims a repository the reader is not in.** Everything else that sentence lists is still listed.
- **Nothing about what the pi orchestrator can run has changed.** Each runner family, the general-purpose script host, the text utilities, the directory tools, the deployment-script grant and read-only repository inspection behave exactly as they did before, with and without arguments, and the shipped suite proves each one.
- **The private path is now refused for the pi orchestrator, for the same reason it was already refused everywhere else.** The debugger's refusal of that path is unchanged and unchanged in its ground: that persona never held the entry, and never will.
- **The shipped permission suite asserts the refusal rather than the grant**, in all six invocation forms an agent might emit — bare, with a flag, `./`-prefixed, absolute, and through each of two shells — and every other assertion in the suite is unchanged and green.
- **The readme's persona row no longer advertises a harness**, and still describes every command the persona really has.
- **The two variants' copies of this directive now differ in exactly one respect**: the first variant's delegates the run to a tester, this one has no tester to delegate to. That difference is AG03's declared gap, visible where it belongs, and it is not a leak in either direction.
- What does not happen is part of the surface: no tester role appears in this variant, no test runner is withdrawn from any persona, the unattended child is untouched, and this repository's private quality machinery is neither removed nor weakened — it still gates this repository's shipped-prompt changes, exactly as before. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise runs against the real installed package and the real runtime, because the claim is about what a pi user's session does with a command, and only the real matcher and the real suite can show that.

1. **The shipped suite is green, and green for the right reason.** Run the pi permission suite against the installed package. Every assertion that used to assert the grant now asserts the refusal, in all six forms; every other assertion is byte-unchanged and passes; nothing was deleted to make it pass.
2. **The positive direction, which is the load-bearing one.** With the pi orchestrator persona active in a real project, run one real command from every family that persona holds — both build-task invocations, the general-purpose script host, the four other runner families, the pi client, the text utilities, the directory tools, the deployment script, read-only repository inspection — bare and with ordinary arguments, and confirm each behaves exactly as before the change. A removal that quietly took a runner with it produces the same green suite as this spec's intended result, and only this item separates the two.
3. **The refusal has teeth.** Re-insert the private path into the pi orchestrator's grant, confirm the refusal assertions go red, restore. An absence nobody can see go red is not a check.
4. **Read it as the recipient.** With the package installed and this repository not available, read the pi orchestrator prompt end to end as a pi user with no access to any of it, and name every sentence that refers to something they do not have. The expected answer is exactly the two sentences this spec re-words — the standing directive and the shell-reach sentence — and no third.
5. **The pins.** The step-12 quality moment and the surrounding workflow steps in the pi orchestrator prompt are unchanged, byte for byte; the deployment-script grant and the invocation forms documented beside it in the suite are unchanged; the child persona and its commit exception are unchanged.
6. **The teeth are still in this repository.** The private quality harness is present, still registered, still covering the same ages, and still green. Its leak check now covers this variant's shipped orchestrator prompt, and it is shown red by putting the private name back into that prompt and green again by taking it out.
7. **The judge.** The user reads the re-worded pi directive as the recipient, with no access to this repository, and rules whether it is actionable as written — whether "run the project's own tests" is a thing this orchestrator can actually do, and whether anything in it still points outside their project.

## Open questions

1. **One sentence in AG03 is now known to be over-broad, and amending it needs the user's word.** AG03's Touchpoints record states that the pi-side leak "cannot be repaired without editing the very table the declared gap forbids touching", and prices leaving a known-broken shipped instruction in place as the cost of that gap. This spec's reading is that the declared gap forbids the *narrowing* — withdrawing a testing capability where the replacement cannot be reached — and not every edit to that table; deleting an entry that grants a file no recipient has is not a narrowing. So the price is not payable after all, and that sentence, and the sentence beside it recording the leak as deliberately left standing, should be amended in AG03 when AG03 is next touched. Proposed wording is under Technical details. AG03 is not edited by this spec. **A second, sharper consequence rides on the same amendment:** AG03's planned quality exercise must not assert, as a standing expectation, that the private path is *present* in the pi persona table, nor that the private naming is *present* in the pi copy of the directive. Either assertion is a golden that this spec invalidates by landing. What AG03's declared-gap group should assert is the absence of a tester persona and the presence of the runner families — true before and after this spec.
2. **Sequencing: AG03 lands first.** This spec is independent of AG03 technically, but AG03's own QA carries an assertion that the pi persona table is untouched, harness entry included. If this spec landed first, that assertion would fail — legitimately, since it would no longer be true. Landing AG03 first makes it true at the moment it is checked. No dependency is declared; only an order.
3. **The deployment-script grant is the same class and is deliberately left alone.** The pi package contains no deployment script — it sits at this repository's root — so the pi orchestrator's grant naming it, and the readme row describing it, have the same shape as the defect this spec repairs. The user's ruling named the frozen-fixture harness, and this spec does not widen a ruling on its own. Recorded as a deferred item; if the user wants the same treatment applied to it, that is a separate call and this spec's reasoning transfers to it unchanged.
4. **One more private path rides inside that grant, untouched for the same reason.** The shipped suite exercises this repository's own deployment-script test file as an allowed form, matched by the deployment-script grant rather than by anything this spec removes.
5. **Vocabulary: no row is required, one is proposed.** Nothing in this spec introduces a recurring working idea that lacks a name; the terms it uses are already recorded. If the user wants one — a row for the standing quality directive, or for de-advertisement as the name of this class of repair — it is proposed here and awaits confirmation, per the vocabulary record's user-confirmed-capture rule.

## Related specs

### Depends upon (if applicable)

None. Nothing here waits on another spec to begin. The one ordering constraint is with AG03 and is recorded under Touchpoints and in Open questions.

### Enables (if applicable)

None directly. What it makes possible is stated plainly: this repository's private quality machinery stops appearing in other people's installations, and the check that keeps it out becomes a standing property of both variants rather than of the two files that happened to be clean.

### Extends (if applicable)

None. It is a sibling of AG03 by ruling, not a continuation of it.

### Supersedes (if applicable)

None. It replaces no spec. Where AG03's text asserts a conclusion this spec falsifies, that text is flagged for amendment in AG03 rather than edited from here.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](../spec_organization/SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Touchpoints / constraints

- [AG03_tester_role](AG03_tester_role.md) — The tester role (AG03). **The two are deliberately separate, and the separation is the point.** AG03 owns the first variant's prompt tree and, by its declared gap, does not touch the pi variant at all; this spec owns the pi variant and changes nothing in the first variant. The gap AG03 declared — that runtime cannot dispatch a subagent, so no delegated role exists there and therefore no narrowing may land there — is untouched here: no tester appears in pi, no pi persona loses a runner, and the pi orchestrator runs the project's tests itself. The two specs' directives end up differing in exactly one clause, the delegation beat, which is the gap showing through rather than a leak. AG03's Touchpoints also record the pi leak as a separate spec and as deliberately unrepairable; Open question 1 proposes the amendment that retires the second half of that, with the user's word.
- [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — Frozen-Fixture QA (CQ05), implemented and frozen. Its harness is the mechanism whose leak check this spec extends, following the bounded-extension precedent its own owner rows established. **Its text is not edited**: the harness stays, its frozen fixtures and exercises and recorded expectations stay, and nothing in this spec weakens it by a byte. What changes is one assertion's scope, from two files to both variants' orchestrator prompts.
- [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) — Prompt Single Source of Truth (CQ04). When prompts become generated, this spec's wording is exactly the duplication that spec exists to remove — two hand-carried copies of one directive that must not drift apart on the naming again. Its wording must survive being absorbed unchanged, and the leak-free property must be asserted once over both rendered variants rather than per copy.
- [AG01_permission_content_review](AG01_permission_content_review.md) — Permission content review (AG01), implemented and frozen; the authority whose repair introduced the pi grant. One of its findings becomes false here for the pi variant and stays true for the first: its repo-script grant for the pi orchestrator covers two scripts, this spec removes one of them and keeps the other. Recorded, following the precedent AG01 set for a later spec changing what a frozen row described; the frozen text is not edited.
- [NS01_non_interactive_sessions](../non_interactive_sessions/NS01_non_interactive_sessions.md) — Non-interactive sessions (NS01), implemented. Its unattended child holds no enumerated command grants at all in this variant — it refuses a list rather than granting one, so the absence of a name is the grant — which means the private path was never *named* to the child and is never withdrawn from it. Touchpoint recorded so the child's shape is not mistaken for a missed site.
- [PI01_pi_method_parity](../pi_parity/PI01_pi_method_parity.md) — Pi method parity (PI01). It records that this runtime has no in-process role agents. That fact is why the re-worded directive here says "run the project's own tests" rather than delegating, and why the two variants' copies differ in that one clause.
- [CQ03_extension_hardening](../code_quality/CQ03_extension_hardening.md) — Extension Hardening (CQ03). The persona table this spec edits is pi's permission surface, and that runtime's unknowns park there; the readme row this spec corrects was itself recorded there as a follow-up note, so the correction lands in the file that note named.
- **Roadmap membership: none.** Un-roadmapped, following this category's precedent and AG03's. No roadmap file is edited and none is invented.

## Technical details

Anchors for the planner. Every path and line number lives here.

### The sites, verified against the working tree

| # | Site | Verified location | Change |
|---|---|---|---|
| 1 | The pi orchestrator's standing quality directive | `pi/prompts/orchestrator.md` **L50** | Re-word in place: keep every clause, drop every private name |
| 2 | The pi orchestrator's self-description of its own shell reach | `pi/prompts/orchestrator.md` **L102** | Drop the harness half of the list; keep every other entry |
| 3 | The pi orchestrator persona's private-path grant, with its explaining comment | `pi/extensions/persona-permissions.ts` **L132–134** (comment L132–133, entry L134) | Delete the entry and rewrite the comment so it describes only the deployment script |
| 4 | The shipped permission suite's assertions that the grant exists | `pi/test.cjs` **L230–231** (comment), **L233–238** (the six forms), **L246** (label) | Flip the six to refusal; re-label the block; keep the deploy forms beside them |
| 5 | The shipped readme's persona row | `pi/README.md` **L56** | Drop "harness" from the row's command list; keep the deploy script and every other entry |

**The exact current grant list at site 3**, verified at `pi/extensions/persona-permissions.ts` L115–138, so the planner can see what must survive: `git *`, `pi *`, `make *`, `npm run test *`, `npm test *`, `node *`, `pytest *`, `go test *`, `cargo test *`, `grep *`, `sed *`, `cat *`, `head *`, `tail *`, `awk *`, `echo *`, then the private-path entry at L134, then `*deployAgentSystem.sh *` at L135, then `ls *`, `find *`. The refusal set is the versioner-only class at L139. **Only L134 is removed.** Every other entry, and the refusal set, is untouched — and the removal needs no ordering care, because this matcher's semantics are allow-list-only (documented at L36–41 of the same file): a present allow list permits only what matches it, so deleting an entry can only remove reach, never add it.

**The six forms at site 4**, verified verbatim at `pi/test.cjs` L233–238, and all six currently assert *allowed*: bare path; path with `--selfcheck`; `./`-prefixed; absolute; through `bash`; through `sh`. They all become refusal assertions. They currently match only because of the leading `*` on the L134 entry — pi's bash patterns are start-anchored regular expressions, so the leading wildcard is what absorbs the `./`, absolute and shell-prefixed spellings, which is what the comment at L132–133 says.

**Confirmed unaffected, verified rather than assumed:**

- `pi/test.cjs` **L461** (`R6 scoping: harness refused for debugger`) **stays green and its ground is unchanged.** The debugger persona is defined at `pi/extensions/persona-permissions.ts` L209–233 and never held the private-path entry; its refusal comes from allow-list-only semantics over its own list, so removing the orchestrator's entry cannot touch it. L462, the deployment-script refusal beside it, is likewise untouched.
- `pi/test.cjs` L187–196, L199–213, L216–228, L250–255, L258–260 — every other orchestrator assertion is unaffected: the runners, the text utilities, the verification-command family, the versioner-only refusals and read-only inspection all rest on entries that stay.
- `pi/test.cjs` L239–244 — the deployment-script forms stay allowed, matched by the surviving L135 entry, including the repository's own deployment-script test file at L244. Recorded in Open questions 4 as a private path riding inside a grant this spec does not touch.
- `pi/extensions/persona-permissions.ts` L150–156 — the unattended child is deny-only, so it holds no enumerated command list; the private path was never named to it and is not withdrawn from it. L86–91 of the same file states the omission-is-the-grant rule that makes this true.
- `pi/prompts/builder.md` L29 — **the word "harness" here is the ordinary English one**, in the pinned red-green-refactor statement ("you never auto-build any end-to-end harness"). It is not the private quality machinery and must not be touched. Same for `pi/test.cjs` L1. Verified: these two are the only remaining "harness" hits in the pi package once the five sites are removed, and both are generic English. The discrimination rule for a grep-driven edit: the private naming is the *combination* — the CQ05 name, or the `tests/…` path, or the phrase "the repo's own harness" — never the bare English word.

### The re-worded directive: what to keep, what to drop

Target shape for `pi/prompts/orchestrator.md` L50, clause by clause, in the pi variant's idiom:

- **Keep**: the framing that it is a directive over the existing steps and not a new gate; run the project's tests before presenting work touching shipped prompts, skills or scripts as done; act on the result and fix failures instead of committing over them; automation prepares the verdict and the human approve moment discharges it; nothing blocks a write or commit; forcing a commit over a failing exercise is an explicit override path and never the normal flow.
- **Drop**: the `Frozen-fixture QA` title (it is the internal quality name, and a recipient has no such thing); the words "frozen-fixture harness"; the parenthesised script path; the `tests/…` spelling. A neutral title replaces the old one, for the same reason the old one had to go.
- **Do not add**: the delegation beat. AG03's re-worded first-variant copy delegates to a tester role; that role does not exist in this runtime and manufacturing a reference to it would be a new leak of the same shape.

At site 2, the sentence at L102 keeps "the project's test runners (each with its ordinary arguments), read-only local git inspection, read-only shell text utilities" and the versioner-only sentence entire; only "and this repo's own harness" is removed from the list, leaving the deployment script. **Do not re-word that sentence beyond the removal** — it is not a de-advertisement site beyond the one clause, and it carries the pi-idiom explanation of doing small steps in-session.

### The leak check, and the negative case

`tests/test_cq05_frozen_fixture_qa.sh` **L544–545** already asserts that no private quality language appears in the two shipped builder prompts, matching on the frozen-fixture name, the internal quality name and a retired script. This spec **extends its file list to `pi/prompts/orchestrator.md`** — the same check, one more file, no new mechanism. AG03 extends the same check to the first variant's orchestrator prompt. The two extensions compose: after both, the check covers both variants' orchestrator prompts and both builders.

The check greps the live tree by absolute path, exactly as it does today, and needs no fixture, no new exercise owner and no new golden — the right weight for a removal with no new behaviour. **The negative case is not optional**: re-inserting the private name into the pi orchestrator prompt must turn the check red, and taking it out again must turn it green. A leak check that cannot be seen to fail is the failure mode this class of defect is made of.

**No owner row and no new exercise are added, deliberately.** The behavioural claim — that the pi orchestrator still runs every runner it ran, and now refuses the private path — is asserted far better by the shipped suite running against the real runtime, because that is where the real matcher is. Duplicating it as a fixture exercise would assert the same claim through a grep instead of a matcher. Recorded as a decision, not an omission; if implementation shows the suite cannot express a case QA item 2 needs, escalate to an owner row under the existing bounded-extension mechanism rather than weakening the case.

### Deployment and packaging: no mapping change

`deployAgentSystem.sh` L127–132 copies the whole pi package into the user's environment — prompts, extension, suite and readme together — and L134–138 copies the first variant's agent tree. Both citations verified. **No mapping edit is needed and none should be made**: this repository's tests directory is never copied by either mapping, which is precisely why naming it from a shipped artifact was a leak in the first place and why removing the name from the artifacts leaves the machinery exactly where it was.

**The proposed amendment to AG03**, for the user's decision (Open question 1), in substance rather than as final wording: its Touchpoint's claim that the pi leak cannot be repaired without editing the table the declared gap forbids, and its pricing of a knowingly broken shipped instruction, are both superseded by this spec's landing — the gap forbids the narrowing, and a grant for a file no recipient has is not a narrowing. The same amendment must add the constraint that AG03's declared-gap exercise group asserts the absence of a tester persona and the presence of the runner families, and asserts nothing about the private path's presence or the private naming's presence, since this spec removes both. AG03 is a living spec and may be amended; it is not edited here, and nothing in this spec depends on that amendment landing first — only Open questions 1 and 2 note what would need re-pinning if it does not.