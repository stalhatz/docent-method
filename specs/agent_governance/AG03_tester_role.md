---
code: AG03
size: small
maturity: 8
modified_date: 2026-10-01
approaches: [spec-semantics, runtime-idiom-parity, questions-worth-asking, meta-managed-separation, versioning, opt-in-skills]
---

# The tester role

## Introduction

Any project that calls itself tested has tests, and running them is a job with its own failure modes. A test run can report success while nothing was actually checked. A runner can sit in watch mode until it is killed and be mistaken for a slow suite. A script can end in a "success" that hides the failure one line above it. And a threshold that applies only on a build server can make a green local run mean nothing at all. Every one of those produces the same outcome: a confident answer that is wrong. The person receiving it — deciding whether a piece of work is finished — has no way to tell, because the answer arrived with the authority of a machine.

Running a project's tests also has an awkward shape. A project may have several testing components at once — a suite in one language, a suite in another, shell scripts, a task-runner recipe — and each has its own invocation, so an agent that must run any of them either knows them all or guesses. And an agent asked to "run the tests", left to itself, reads the project first: it opens files, follows imports, wanders until it has formed a picture. That costs a context window on every run and produces answers shaped by whatever the agent happened to read rather than by what was asked.

This spec adds a **tester** — a role whose entire job is to run a managed project's tests and report what actually happened. Two purposes, both about shape: **abstraction over testing infrastructure**, so the role works for a project with three components or thirty without being told which; and **a single job with a small context**, so it starts, executes one thing, and reports rather than accumulating a picture of the project.

**The design decision everything else rests on is that the tester's permissions are as extensive as possible.** It can run commands broadly and read anything; its one restriction is that it holds no write or edit permission at all, which fits the job exactly since it writes nothing whatsoever.

That is not a concession. It is the enabler. The obvious alternative — give the tester a *narrow* grant naming one entry point into the project's tests — turns out to be fragile in a way that is easy to miss. A narrow grant has to be authored per project: someone must decide what the project's one entry point is, create it, and keep it true as the project's tests change. Get that wrong, or get it stale, and the project silently loses the ability to be tested, while the delegating roles have already had their own testing permissions taken away. The fragility is not in the runner, it is in the bookkeeping. **A broad tester grant dissolves the problem entirely: the tester's reach never needs per-project configuration, so removing the orchestrator's testing permissions carries no risk of a project quietly losing the ability to test.** The chokepoint is safe *because* the tester is unrestricted, not in spite of it. Everything else in this spec follows from that.

**What this is not, stated before a reader can form a security conclusion from the permission surface.** This is not a failsafe against an adversarial agent and not a containment mechanism of any kind. A permission grant filters by command *name*, not by what the command can *reach*; every test runner can execute arbitrary code, so granting a runner by name grants everything that runner can do. Across the runtimes surveyed for this work, the mechanisms that genuinely limit what a command may touch are an operating-system sandbox or a human in the loop — never a pattern list. Nothing here buys isolation, and no sentence in this spec should be read as claiming it.

## Current state

Nothing in the system runs a project's tests on someone else's behalf. Every role that needs a test result runs the test itself, with whatever grant it holds, and reads the exit status as the answer.

The interactive orchestrator holds a broad test-runner grant — five runner families with their ordinary arguments, a general-purpose script host, and a direct grant on this repository's own quality harness — and its standing directive requires it to run that harness and fix failures rather than committing over them. Directive and grant therefore live in the same role: the role that coordinates is also the role that verifies, and its reading of a green exit is the project's only signal. The unattended session's child carries the same family of grants and closes its loop with a "verify with the project's tests" beat.

Both grants were deliberate repairs. The permission review that added them recorded that a standing directive requiring a role to run something, while that same role's rules refuse it, is a contradiction the role pays for the first time it depends on the rule. Both repairs were right about the blocked need and silent about their cost: they made running tests *possible* for two roles without making it *only* theirs.

The build role is different and stays different: it writes a failing test, makes it pass, refactors, and re-runs, in a loop whose every iteration depends on the run happening inside it. The debug role's protocol is built the same way — cheap tests first, then a fix, then the full suite, with the run inside the hypothesis loop at every phase. Neither loop can be handed to another role without ceasing to be a loop.

Two facts shape what follows. Running a project's tests is a *workflow act* when someone wants a verdict on finished work and an *internal act* when the asking role is mid-iteration and cannot proceed without the answer now. And no shared place records "how do I run this project's tests", so each role invents or recalls an invocation and nothing knows what the project actually has.

A third fact is why the delegation goes into the permission surface rather than into prompt wording. The permission review recorded, from observed behaviour, that a model with weak adherence to its rules has repeatedly reached the repository's history by skipping the role that owned it. That is a statement about *organisational* enforcement — which role a workflow routes through — and it is the kind of thing a permission list can make structural and prompt text cannot.

## Target state

### The role, and the grant that makes it work

A **tester** role ships in the first runtime variant. Its whole job: take a request to run tests, establish how this project runs them, run that, read the output, and report. It writes nothing — no test, no code, no document. It never plans, never debugs, never judges whether the work is good.

Its permissions are **as extensive as possible**: broad command execution, read anything, and **zero write and zero edit permission**. That single restriction is the only one, it is the whole of the restriction, and it fits the job because the tester writes nothing at all — so the restriction costs the role no capability it needs. The tester never asks the user anything, ever.

One tension is recorded rather than resolved. The project's ruling reserves history-writing for the versioning role alone, and a broad shell grant would otherwise sweep that in. This spec reads "as extensive as possible" as *as extensive as running tests requires*: the tester's shell is open for test-running purposes while the existing history-writing refusals stay, on the grounds that the tester has no reason to touch history and this spec does not re-open that ruling. The reading is stated so it can be overruled; if it is overruled the tester's shell is simply unrestricted.

### What the grant buys, and what it costs

Three things, stated without inflation. **The delegation is structural rather than advisory**, because the roles that were running tests as a workflow act can no longer run them at all, so the routing does not depend on a model choosing to follow an instruction. **One role with one job and a deliberately small context**, running tests and nothing else. **One recorded place where how this project's tests are run is written down**, so the next run does not re-derive it.

And what the grant is **not**: a containment mechanism, a failsafe, or any safety property. A grant matches command *names*; it says nothing about what the named command reaches, and every test runner executes arbitrary code. Across the runtimes surveyed, what genuinely limits a command's reach is an OS sandbox or a person deciding — never a pattern list. Read what follows with that in mind.

Two costs, stated because they are real. **Every quality gate now costs a delegation**, which makes the orchestrator slower at its most frequent moment — and the standing quality-harness directive in this very repository runs at exactly that moment, so this repository feels the cost first. **The tester's discipline is adherence, not containment**: the three-verdict rule below is a discipline the role must follow, and nothing enforces it. A tester that reported every green exit as a pass would be perfectly permitted to do so.

### How the tester finds what to run

A cascade, never a project-wide search.

1. **Read the standard configuration documents in the usual order** — the agents' instruction file first, then the contributing guide, then whatever those two point at.
2. **If the invocation is documented there, run it.** That is the whole happy path.
3. **If it is not documented anywhere, find it out by running.** The tester has broad permissions precisely so this is possible: it tries the project's actual runners until one works, then **reports the invocation that worked**.

**The documents are read, never overridden.** If the project documents its own tests, that documentation wins and the tester runs what it says. Nothing here rewrites what a project already says about itself.

### Who records it

The **orchestrator** records, because the tester writes nothing at all. Two cases, and the distinction is the point:

- **The project already documents its tests somewhere.** The orchestrator adds **one pointer line** to the project's agents' instruction file, naming where the testing documentation lives. That is the entire intervention: no new document, no rewriting of what the project already says.
- **The project documents nothing.** The orchestrator writes a `TESTING.md` recording the invocation the tester discovered by running. It does not ask the user first.

`TESTING.md` is the record of what the tester actually ran — a companion to whatever the project already says, never a replacement for it. It is documentation and nothing more: it authorizes nothing and widens nothing. It bears a staleness risk with an unusual shape, since a stale document is worse than none — it sends a reader confidently toward an invocation that no longer works, and the failure then looks like a project fault rather than a stale line.

### The user is asked nothing

Two rulings, and together they are this spec's posture.

**User sovereignty is over decisions, not over file writes.** The system already writes specs, plans, and tests without stopping to ask. Writing a `TESTING.md` in a managed project is the same kind of act and is **not** gated on confirmation. There is no standing pre-authorization to record, because none is needed: the system's normal behaviour is simply to write the document.

**The system never asks the user about its own implementation.** The user chooses their process; the system chooses how it works. So there is no "would you like testing in a separate agent?" question, and no question about how wide the tester's permissions should be. Both were questions about the system's own workings, and the system does not put those to the user.

### The three-verdict discipline

Exit status is necessary, never sufficient. The tester records the exit status and then reads the output against it. A zero status with evidence that tests ran and passed is a **pass**. A zero status with no evidence that any test ran is **not established** — reported as such, not as a clean result. Real failures are a **fail**.

Four cases must be caught, because each produces a confident wrong answer: a test script whose final status is forced to success regardless of what it printed; a runner left in a mode that waits for input until it is killed; a runner that discovers no tests and exits successfully; and a threshold that applies only in the build-server environment and so silently does not apply to the run in front of the tester. In each case the tester says what it observed and does not resolve it.

The report carries, in order: what was requested, how it was run, the exit status, what the output actually showed, and the verdict with the evidence it rests on. "Not established" is a first-class verdict, not a soft pass.

### What the tester reports when it cannot answer

Three conditions, each producing a report the orchestrator can act on.

- **The invocation could not be established** — nothing documented it, and running did not establish it either. The tester says what it tried and what it found, so the orchestrator can record something real or ask the person running the project.
- **The verdict is not established**, with the evidence that made it so. A verdict without its evidence is not actionable.
- **The recorded invocation no longer works**, so the orchestrator can correct the record.

### Which duties move, and which stay

Moves: the interactive orchestrator's own test runs, including the standing quality-harness duty, and **every testing permission it holds** — the delegation becomes mechanical, not advisory, which is the user's ruling. The unattended session child's verification beat, and the testing permissions it holds.

Stays: the build role's red-green-refactor loop in full, with the reach that loop needs, because a loop that hands off its run and waits is not the loop that made the code pass. The debug role's protocol likewise, at every phase, with its runner permissions intact. The child keeps every other beat of its loop, including its commit grant. The person at the interactive quality moment keeps running the project's behaviour themselves.

The dividing question is unchanged: does this run sit inside a loop the role is iterating on right now, or is it a verdict requested about work that has stopped moving? Inside a loop stays with the role; a requested verdict goes to the tester. So the chokepoint is against the workflow acts, not a universal one.

### Declared gap: not available in the second runtime variant

**Parity is not claimed here, and pretending otherwise has stopped.** The second variant has no in-process subagent dispatch. A role whose entire purpose is to be delegated to therefore cannot be reached there. The consequence is plain and is not mitigated, deferred, or worked around:

- **The tester role is not available in that variant.**
- **The narrowing of the orchestrator cannot land there**, because taking the orchestrator's testing permissions away in a runtime where the replacement cannot be reached would take that runtime's ability to run tests with it. So the orchestrator and child keep their current testing permissions in that variant, unchanged.

This is a present, declared gap rather than an open question or a risk to be mitigated later. It sits against the project's strongest working rule — a capability counts as existing only when present in all variants — and the honest reading is that this spec lands deliberately incomplete against that rule, because the alternative is landing it complete and broken. The question of *why* that runtime cannot dispatch a role agent, and what follows if the answer is unfavourable, is carried by Extension Hardening (CQ03) as its open question 5. Under this architecture that question has escalated from a nice-to-have to load-bearing: **if it does not resolve favourably, that variant has no tester and no route to one.** This spec does not answer it and does not own it.

### A note: runtime configuration or plugin

Whether this system's capabilities should be delivered as runtime **configuration** or as a **plugin** is an open question with its own consequences, raised here because this spec is the first capability to run into the difference — a new role plus a grant plus a rewired orchestrator is a different kind of artifact from a prompt edit. **A note, not a design:** no mechanism is proposed, no approach is developed, and no spec is created for it. It is recorded so the next capability author knows the question is open and where it first surfaced.

## Observable surface

An observer running the shipped roles sees each of the following.

- A **tester** role exists and can be asked to run a project's tests. It writes nothing: an attempt to write or edit a file through it is refused. Its commands are otherwise broadly permitted.
- **The interactive orchestrator can no longer run a test at all.** Its five runner families, its general-purpose script host, and its direct grant on this repository's quality harness are refused, and it asks the tester instead — so the delegation holds because the orchestrator is unable to do it itself, not because it was told to.
- The unattended session child's verification step is carried by the tester, and its testing permissions are refused.
- A project with three testing components is run without anything enumerating them: the tester establishes how to run them and runs them.
- **A run is answered with a report naming what was requested, how it was run, the exit status, what the output showed, and one of three verdicts** — pass, fail, or *not established*.
- A run reporting success while its output shows no test ever ran comes back *not established*, not pass. So does a script whose status is forced to success regardless of what it printed, a runner left waiting until killed, and a threshold that applies only in the build-server environment — each named in the report as what was observed.
- **The tester reports, rather than guessing:** that the invocation could not be established, that the verdict is not established with its evidence, or that the recorded invocation no longer works.
- **When the project already documents its tests, the intervention is one pointer line** in the project's agents' instruction file naming where the documentation lives. Nothing else is written, and what the project already says is untouched.
- **When the project documents nothing, the orchestrator writes a `TESTING.md`** recording the invocation the tester discovered by running. The user is not asked first.
- The user is asked nothing about any of this — not whether to add the role, not how wide its permissions are, not whether the document may be written.
- The build role's red-green-refactor loop is unchanged, including its statement that it never builds an end-to-end harness and the runner reach its loop needs; the debug role's protocol and permissions are unchanged.
- **In the second runtime variant, none of the above happens.** There is no tester role, and the orchestrator and child keep their testing permissions. The gap is visible as an absence.

What does not happen is part of the surface, and one item in it needs stating plainly rather than by omission: the tester never writes a test or a line of code, never asks the user anything, and never treats a green exit as a verdict by itself; the orchestrator can no longer run a project's tests however it phrases the request. **None of this makes the system resistant to a hostile agent.** The tester can run anything any test runner can run; what is refused is a set of command names, which is a statement about focus and workflow, not about containment. And in the variant with no tester, testing continues exactly as it does today.

## QA

The exercise runs against a real deployment with real commands and real project material — void checks prove nothing here, and a fake project cannot show whether the cascade works.

1. **The delegation actually routes.** From the deployed interactive orchestrator and the unattended child: a bare runner command, a runner command with arguments, and the general-purpose script host are all refused; asking the tester returns a verdict for a run the delegating role could previously have performed itself. Then confirm the route landed before the strip — every removed capability is reachable again through the tester.
2. **The cascade finds a documented invocation.** Against a real project whose agents' instruction file and contributing guide document how to run its tests, confirm the tester reads them in order, runs what they say, and does not go looking. Confirm it did not search the project.
3. **Discovery by running.** Against a real project that documents nothing anywhere, confirm the tester tries the project's actual runners until one works, and reports the invocation that worked — and that the orchestrator then writes the recording itself, since the tester writes nothing.
4. **The pointer-line intervention.** Against a real project that already documents its tests elsewhere, confirm the orchestrator adds exactly one line to the agents' instruction file, that nothing else in the project is touched, and that what the project already says still governs.
5. **The `TESTING.md` intervention.** Confirm it is written without asking, that it records the discovered invocation rather than a description of the project, and that the user is not consulted.
6. **The three reporting conditions, each producing an actionable report.** The invocation could not be established — nothing documented it and running did not settle it. The verdict not established, carrying its evidence. The recorded invocation no longer works, so the record can be corrected.
7. **The three-verdict discipline with its confusers.** Against a real project with a deliberately treacherous test script, walk all four: a script whose status is forced to success while a test inside it fails; a runner that discovers no tests and exits successfully; a runner left waiting until killed; and a threshold applying only in the build-server environment. Each must come back *not established* with the observation named, and none may come back as a pass.
8. **This repository's own quality harness: green expected**, with the new exercise registered. Every expectation this change legitimately flips is updated here with its reason recorded — never a golden rewritten to make a run green. And **the pins verified still present, not merely still passing**: the interactive quality-moment line in both orchestrators, and the build role's red-green-refactor statement in both builder prompts, byte-identical.
9. **The second variant is confirmed untouched**, as the declared gap requires: no tester persona, no permission change to the orchestrator or child, no directive re-point. This is the beat that proves the gap is declared rather than accidental — if the orchestrator's permissions change in that variant, the beat goes red.
10. Confirm the delegation moved and nothing else did: the orchestrator's standing quality-harness directive names the tester and no longer names a command for itself to run; the child's verification beat names the tester. And unchanged: the build role's loop and its pinned statement, the debug role's protocol, the child's commit grant, and the interactive quality moment itself.

The human judge rules whether the tester's reports can be trusted at the moment a verdict is needed: a real run against real material, with the treacherous cases visibly caught. Because this change edits shipped prompts, this repository's quality harness runs as the gate: it prepares the verdict, the user approves it, and a failing exercise is fixed rather than committed over. The gate is not a block — an explicit override remains possible and is never the normal flow.

## Open questions

None blocking. Every question that required a user decision before planning was ruled, and the rulings are recorded below so they are not re-opened:

- **The tester holds broad permissions and zero write/edit.** As extensive as possible, with that single restriction, which fits a role that writes nothing.
- **The orchestrator loses its testing permissions entirely**, so the delegation is mechanical rather than advisory.
- **The narrow-grant design is withdrawn entirely** — no gateway script, no per-project entry point, no per-project grant authoring. The broad grant removes the fragility that made the narrow one unsafe.
- **The tester reports its own inability** in three conditions: the invocation could not be established; the verdict is not established; the recorded invocation no longer works.
- **The user is asked nothing.** Sovereignty is over decisions, not file writes, so `TESTING.md` is written without confirmation; and the system never asks the user about its own implementation, so there is no question about the role existing or about its permission width.
- **The documents are read, never overridden.** A project's own testing documentation governs; `TESTING.md` records what the tester ran, as a companion.
- **Parity with the second runtime variant is not claimed.** The role is unavailable there and the narrowing does not land there. This is a declared gap, not an open question, and the underlying runtime question is carried by CQ03.
- **Vocabulary: the tester role earns a row.** No script or entry-point term is recorded, since none exists.
- **The cross-check protocol stays in the role prompt**, following the coherence role's precedent. The consequence is accepted rather than solved: the protocol is cross-variant content and therefore one more copy to hand-sync, which is the cost the prompt single-source-of-truth spec exists to remove. Cross-fed to it as a duplication seam rather than extracted now.
- **The vision document's working rule stops enumerating roles**, replaced by a handoff principle. The exact wording awaits the user's approval and is proposed in Technical details; `VISION.md` is not edited here.

## Related specs

### Depends upon (if applicable)
None. Nothing here waits on another spec to begin. It touches surfaces other specs own, and those touchpoints are recorded below rather than as dependencies.

### Enables (if applicable)
None directly. It makes one thing reachable that was informal: whatever invocation the tester settles on is written down once, and something other than a person can act on that record.

### Extends (if applicable)
- [AG01_permission_content_review](AG01_permission_content_review.md) — implemented and frozen; the authority on permission content, and the source of this spec's grant findings. **This spec re-scopes two of its named rows without editing its frozen text:** its runner-repair rows, which granted the orchestrator, debugger, and child the runner families, are withdrawn for the orchestrator and child (the debugger's rows stand — its protocol needs them); and its repo-script row, which granted the orchestrator this repository's quality harness by name, is removed, because that grant is the capability the tester replaces. The finding that a denial must be ordered after a wildcard allowance or it is inert is carried forward and matters more here, since the tester's own block is broad.
- [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) — prompts become generated rather than hand-carried. A new role prompt and a re-worded directive are duplication that spec removes; this spec's wording must survive being absorbed unchanged.
- [NS01_non_interactive_sessions](../non_interactive_sessions/NS01_non_interactive_sessions.md) — implemented; owns the child's loop. Its verification beat is re-pointed and its child's permission delta is re-scoped, on the pattern AG01 used when it re-pointed two of the session procedure's beats. NS01's frozen text is not edited.
- [DC03_coherence_subagent](../document_coherence/DC03_coherence_subagent.md) — the closest role-addition precedent, and the source of the precedent this spec follows for the cross-check protocol's placement.

### Supersedes (if applicable)
None. This spec adds a role and removes permissions from two others; it replaces no other spec. Where it re-points a duty another spec's text describes, it says so and leaves that frozen text alone.

### Touchpoints / constraints
- [CQ03_extension_hardening](../code_quality/CQ03_extension_hardening.md) — carries, as its open question 5, the runtime question this spec's declared gap rests on: can a spawned session in the second variant reach a specialist role at all? Under this architecture that question is load-bearing — an unfavourable answer means that variant has no tester and no route to one. CQ03 is also where that runtime's unknowns park generally, since the user is not actively dogfooding it. No matcher work is cross-fed here any more: with the tester unrestricted there is no narrow grant whose reach needs auditing.
- [PI01_pi_method_parity](../pi_parity/PI01_pi_method_parity.md) — records that the second variant has no in-process role agents. This spec stops treating that as a handoff to be documented and states it as a gap that blocks the capability.
- [roadmaps/RM03_runtime_harnesses.md](../roadmaps/RM03_runtime_harnesses.md) — its "Session / child execution surface" research tracks the same nested-spawn limits the CQ03 question reads as hardening; the same fact, two registers. Touchpoint, not membership. Not edited here.
- [SO02_spec_semantics_prompt_imposition](../spec_organization/SO02_spec_semantics_prompt_imposition.md) and [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — the build role's unit-and-integration-only limit and the interactive quality moment are inputs here, not targets; the harness owns the mechanism and this spec owns its exercise.
- [approaches/versioning](../../approaches/versioning.md) — supplies the *organisational* warrant for putting the delegation in the permission surface rather than in prompt wording: its claim that a division of labour held only by an agent's adherence is measured in how often it is ignored is a statement about which role a workflow routes through, cited here for that and nothing more. The theme's framing is organisational, not protective — a role owning the write path is a division of labour, not a wall — so nothing here inherits a containment reading from it. It also supplies the strip-without-route discipline, which is why the tester's existing history-writing refusals stay under a broad grant.
- [approaches/runtime-idiom-parity](../../approaches/runtime-idiom-parity.md) — this spec **declares itself non-conforming** to parity's "present in all variants" rule, and says so in its own Target state and Observable surface rather than qualifying the theme. The theme supplies the standard this spec declares itself against: its declared-gap clause, its insistence that parity is a process to be run rather than an invariant to be claimed, and its rule that a partial rollout described as parity is not one.
- [approaches/questions-worth-asking](../../approaches/questions-worth-asking.md) — supplies the two rulings recorded under *The user is asked nothing*: that sovereignty is over decisions rather than file writes, and that the system never puts its own implementation to the user as a question. The spec states them as its own posture; the theme is what stops that reasoning being re-derived per spec, and it also carries the correction of the standing-pre-authorization framing this spec previously held.
- [approaches/opt-in-skills](../../approaches/opt-in-skills.md) — governs where the cross-check protocol lives; recorded in Open questions as staying in the role prompt.
- **Roadmap membership: none.** Un-roadmapped by explicit user decision, following this category's precedent. No roadmap file is edited and none is invented.

## Technical details

Anchors for the planner. Concrete paths and line numbers live here only.

### Shipped surfaces

| Surface | Location | Change |
|---|---|---|
| Role prompt | `opencode_agentic/tester.md` (new) | `mode: subagent`; `permission:` block — read allowed, write and edit denied for every path, shell broadly permitted, the history-writing refusals retained after the wildcard (see the tension noted in Target state) |
| Interactive orchestrator | `opencode_agentic/orchestrator.md` L15–21, L30, L93 | remove the five runner families, the general-purpose script host, and the harness grant; re-word the frozen-fixture directive so the orchestrator asks the tester and acts on its report, naming no command for itself |
| Unattended child | `opencode_agentic/sessionchild.md` L25–31, L47 | remove the runner families, keeping every repository entry including the commit grant; re-point the verification beat at the tester. Loop L44–51 otherwise unchanged |
| Second variant | **no change** | the declared gap. No persona, no permission edit, no directive re-point |
| Vocabulary | `VOCABULARY.md` | the `tester` row only; already present |

Two consequences the planner must not lose. The harness grant at `orchestrator.md` L30 **is** a testing grant and goes — keeping it would leave the capability this spec removes, under a name that says "harness" rather than "runner". And the standing directive must be **re-worded, not merely re-pointed**: a directive still saying "run the frozen-fixture harness" in a role now refused the harness is the exact contradiction the permission review found and repaired.

### The grant, and the order fact that matters most

The block is broad, so the one thing the planner must get right is the **ordering**: opencode's bash matcher resolves by last match, so a denial placed before a wildcard allowance is silently inert. The tester's history-writing refusals must follow the wildcard, exactly as the build role's do after the permission review fixed that defect by moving them. A broad block makes this trap more dangerous, not less, because a wildcard that shadows a refusal is invisible in the file.

Second-variant matcher facts are no longer a shaping constraint — with an open shell there is no narrow grant whose reach needs auditing — but they remain relevant to the *order guard*, which iterates every shipped block and fails if a history-writing refusal sits before a later allowance. It picks up the new file automatically, and it is the check that keeps the new block honest.

### Shipped assertions: what happens to them

The honest answer is that **they are not moot, and almost all of them are unaffected**. They were written mostly about the *delegating* roles losing their grants, which this architecture keeps. Enumerated so nothing is discovered at implementation time:

| Assertion block | Location | Becomes |
|---|---|---|
| Orchestrator opening checks | `pi/test.cjs` L189–190 | **refused**; relabel to name the narrowing |
| Orchestrator R1/R4 runner block | L198–213 | **all refused**; the five look-alike cases move to the new tester's block, where they are worth asserting since a broad grant reaches look-alikes |
| Orchestrator R5 text utilities | L215–228 | **unchanged, must stay green** — control proving the removal is scoped |
| Orchestrator R7 repo-script block | L230–247 | **splits** — harness spellings refused, deployment-script spellings stay accepted |
| Orchestrator R8 verification block | L249–255 | **all refused**; the `npm-test` look-alike refusal becomes vacuous |
| Orchestrator R10 / inspection | L257–260 | **unchanged, must stay green** — second control, repository axis |
| Child test-grant checks | L389–390 | **refused** |
| Child R16 block | L391–409 | **unchanged, must stay green** — proves the commit grant survived, and stays the sharpest regression guard |
| Builder runner checks | L303, L306–308 | **unchanged, must stay green** — control proving the removal stopped at the two delegating roles |
| Debugger runner blocks | L413–416, L422–458 | **unchanged, must stay green** |
| Order guard | L507–528 | **unchanged, and more load-bearing** — it now covers a block with a wildcard allowance, where an ordering mistake is easiest to make |

What changes is the **new tester's own block**, and its shape inverts: it asserts broad acceptance (a range of runners, a general-purpose host, arbitrary arguments) plus deny-all on write and edit — the opposite of the narrow-refusal block the previous architecture would have needed. One assertion must be added rather than changed, for the same reason as before: without it the suite proves only that the runners are gone, which is indistinguishable from a role that cannot test anything.

This work is this spec's own, on the discipline the permission review set: an expectation your legitimate edit flips is yours to update, with the reason recorded — never a suite edit that weakens a check, never a golden rewritten to make a run green.

### Frozen expectations

Re-verified against the shipped files, since the orchestrator block is being edited:

- **Step-12 line** — `opencode_agentic/orchestrator.md` L91 and `pi/prompts/orchestrator.md` L48 carry the interactive quality-moment line, asserted at `tests/test_cq05_frozen_fixture_qa.sh` L538–541 and `vs02_landing_mature.sh` L127–128. The re-worded directive is a different line and must not move this one. Byte-identical.
- **Build role's red-green-refactor statement** — `opencode_agentic/builder.md` L59 and `pi/prompts/builder.md` L29, asserted at `tests/test_cq05_frozen_fixture_qa.sh` L542–543 and `vs02_landing_mature.sh` L160–162. **This spec edits neither builder prompt at all** — not permissions, not loop, not QA-realism note — so there is nothing to re-pin.
- **Cross-variant byte-comparisons** — `vs02_landing_mature.sh` L96–97, L131–136. The re-worded directive must land **outside all four compared regions**: the entry beat is L78, the version-contract block is a later section, step 15 is L99. If a comparison turns red, this spec re-pins it with the reason recorded.
- **Child's omission of parent-owned git commands** — `ns01_session_mature.sh` L66–68, with the negative case at `tests/test_cq05_frozen_fixture_qa.sh` L748–757. Still valid: removing runner entries adds no git command.
- **One frozen document now contains a statement this spec makes false, and it is not edited.** The permission review's QA beat 5 asserts the child's commit grant and "test-runner flags still work". That is true when written and false once this lands, because the child's runner flags are exactly what this spec withdraws. The review is frozen; following the precedent the branch-landing spec set, this spec states the re-scoping and leaves the text alone. Recorded rather than quietly repaired.

### Quality-harness exercise

Registry row, executable `ag03_tester_mature.sh`, and golden `ag03_tester_mature.golden` under `tests/fixtures/cq05/exercises/`, following the `vs02_landing_mature.sh` idiom: exit 0 on match, a single `MISMATCH:` line naming the age, scratch work under a wiped `$FIXTURE_ROOT/ag03-work/`, the pinned fixture unmutated, no literal `hooks` token.

**Age coverage: mature only.** The consumer moment is a rich project with real tests and real documentation, which is the mature age. The init age has no tests to run and nothing to document, so exercising the cascade there would prove nothing.

The cascade and the discovery-by-running beats are realised as a deterministic model over real test material, as VS02 modelled its coherence step: the material is real, the judgement stays with the user. What cannot be modelled is a live agent's reading order and choice of runner, which is why the interactive QA walk carries that judgement.

### Coherence obligation: the working rule stops enumerating roles

Unchanged from the previous draft and still awaiting the user's approval; recorded here so it is not lost in the rewrite. `VISION.md` §Working rules carries a bullet that enumerates the roster and is already stale — it omits the session child, which is implemented. The proposed replacement keeps the existing title, because `approaches/runtime-idiom-parity.md` L27 cites the rule by name, and changes only the body:

> - **Separation of roles.** Every job that can be carried out without the full conversational context is carried out by a specialized agent rather than by the agent holding the conversation, and each agent has one job. A single interactive orchestrator coordinates them, mediates every exchange with the user, and is the only agent that talks to the user; subagents never do. The default answer to "should this be a new role?" is therefore yes — a job qualifies for an agent of its own unless it genuinely needs the conversation itself.

The closing clause is what makes this spec's role addition an application of the principle rather than a preference: running tests needs no conversational context. The proposal's three requirements and the cross-reference hazard are unchanged — if the title is changed to name the principle, `runtime-idiom-parity.md` L27 needs correcting in the same change, by the `approach` subagent.

### Dogfooding

This repository has three separate test entry points and documents none of them in its agents' instruction file, so on the first cycle the cascade finds nothing and the discovery-by-running path is exercised for real, followed by a `TESTING.md` written without asking. That is the honest dogfooding outcome under this architecture, and it is recorded rather than designed around.

### Deployment

No change needed. `deployAgentSystem.sh` copies the whole `opencode_agentic` tree, so the new prompt arrives on deployment without a mapping edit — the same reason the permission review needed no deployment row.