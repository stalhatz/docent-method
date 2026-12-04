---
code: AG07
size: medium
maturity: 8
modified_date: 2026-12-04
approaches: [spec-semantics, questions-worth-asking, meta-managed-separation, atomic-state-changes]
implemented_git_tag: specs/agent_governance/AG07_verifier_provisioning.md/implemented
---

# Verifier provisioning: one script, one contained home, one probe suite

## Introduction

Independent verification of finished work only helps if the verifier is trustworthy in both directions: capable enough to observe the real machine, and contained enough that its considerable access cannot turn into mutation of the project being judged. The QA bridge role (AG05) and its active-interpreter amendment (AG06) define how a verifier is reached and what it may be told; what neither defines is how the verifier's own environment — the home, the profile, the containment — comes to exist on a user's machine in the first place. AG06's recorded QA evidence showed why this is not paperwork: with the default provisioning absent, the verifier's tools actually ran inside a host-namespace gateway runtime, so the sandbox binds never governed the real execution path, the deny-list floor configured anywhere but the verifier's own configuration never bound, and the verifier authored a verdict because nothing in its environment pinned its output contract. One real config corruption was caught only because the approvals pin happened to be guarded.

The user's ruling of 2026-11-21 (AG06 Open question 5) deferred "making provisioning easy" to a future spec, and until such a spec exists the fluid manual fallback — a human running the checklist by hand — is the sanctioned QA path. The cost of that deferral is real: every verifier-mediated QA case stays unobserved, and a machine with no provisioning silently degrades the whole autonomous close to manual work.

This spec is that future spec. It delivers a single repository-root bash script the user runs once per machine. The script creates, outside the repository, a dedicated verifier home with the pinned policy AG06 requires — the approvals bypass, a deny-list floor that fires before any bypass, and the verifier's standing output contract — plus a `qa-verifier` wrapper command whose tool execution is actually contained where the verifier's tools run. It is deliberately minimal-first: the point is not a configuration framework but the cheapest untested containment route, a separate home with no gateway runtime so the verifier executes tools locally inside its sandbox. And because an untestable provisioning story is worthless — the user's own framing of the pitch — the spec's QA is a probe suite runnable with no fixture project, so the described system is testable by construction. The governing QA-realism floor is [Spec Semantics](../approaches/spec-semantics.md); the nothing-shipped boundary is [Meta/Managed Separation](../approaches/meta-managed-separation.md); the script's write-outside-the-repo discipline follows [Atomic State Changes](../approaches/atomic-state-changes.md).

## Current state

The verifier is a system-wide CLI harness (known in this project as hermes) invoked one-shot by the QA bridge under a dedicated profile. AG06 is unlanded at drafting time (its branch carries the role changes and this spec's predecessor citation), but its described verifier contract is settled: one-shot invocation with approvals bypassed, a deny-list floor pinned in the verifier's own profile configuration, containment on the verifier's real tool-execution path, and a standing output contract — detailed findings grounded in real machine observation, no verdict, no fixes, no recommendations — pinned in the verifier's standing configuration, never carried in the request.

Nothing creates that environment today. The round-two end-to-end QA evidence (2026-11-21) recorded exactly what the absence costs: the verifier's tool shell ran inside the host default gateway's mount namespace; the managed project tested WRITABLE from inside that shell; build artifacts from the verifier's own install step appeared in the managed project. Three of the four policy surfaces were inert in practice — sandbox binds never governed the gateway-delegated execution path, the deny-list floor configured anywhere but the verifier's own configuration never bound, and the output contract existed nowhere — while the fourth, the approvals-mode pin, did hold, and its guard caught a real corruption of the profile's YAML (a mode value silently flipping to false). The same evidence recorded a mount-ordering hazard: a reversed bind order shadowed a device node and killed the sandboxed worker outright.

The cheapest route to containment was identified in that evidence but never built: a separate verifier home with no gateway runtime, so the CLI executes tools locally inside the sandbox instead of delegating them to the host namespace. Until a script creates it, the manual fallback governs, and AG06's verifier-mediated QA cases remain exercises on paper.

## Target state

### One script, run once per machine, idempotent on re-run

A single repository-root bash script — provisioned as a sibling to the deployment script, provisionVerifier.sh following the deployAgentSystem.sh idiom — is the whole delivery. The user runs it once per machine; a re-run converges to the same end state (or is an explicit no-op) without duplicating or corrupting what it previously created, following the fail-loud-or-rollback discipline of the Atomic State Changes theme: the user's environment is left either as it was or as intended, never half-provisioned.

Re-run convergence is **marker-based ownership**. The script marks the files it creates — an ownership marker inside each provisioned file — and the marker, not the content, decides ownership on re-run. Marked files are rewritten to the provisioned state, even if the user edited them by hand since; that is what convergence means. An unmarked file that the provision would touch is left alone, with a warning naming it: the script never overwrites silently a file it does not own.

The script also gains a **`--check` mode** that runs the probe suite without reprovisioning — probe without mutating state. It turns the QA probes below into a standing health check: the user runs it at any time to confirm the provisioned environment still holds, and it writes nothing.

The script writes nothing into the repository and nothing into any managed project. It creates its artifacts in the user's environment, outside the repository. Concrete paths and names are planner pins (recapped under Open questions); the described system is the shape of what is created, not the spelling of where.

### The dedicated verifier home and its pinned profile

The script creates a dedicated verifier home — a separate home directory for the verifier CLI, distinct from the user's own home — containing a dedicated verifier profile that pins three things in the verifier's standing configuration, which is where AG06 requires them to live:

1. **The approvals bypass** — the pinned mode AG06 requires for the one-shot invocation, the same pin whose guard caught the recorded corruption.
2. **The deny-list floor** — command and path globs blocking project-mutating commands, enforced *before* any approvals bypass is consulted: "yolo with exceptions". The floor lives here, in the verifier's own profile, because a floor configured anywhere else never reaches the verifier's tool execution — that is the recorded failure, not a hypothetical.
3. **The standing output contract** — detailed findings grounded in real machine observation; no verdict, no fixes, no recommendations. This is the mechanism that was missing when the verifier authored a verdict: the contract is the verifier's own standing configuration, so it holds whether or not the request restates it.

Runtime surfaces the verifier does not need are disabled in that home — delegation, cron, and similar — so the home is small on purpose: a verifier that cannot delegate cannot escape containment through delegation.

### The qa-verifier wrapper command

The script places a `qa-verifier` wrapper command on the user's PATH (the conventional user-local binary directory is the expected location). The name is not a free choice: AG06's shipped bridge grant already authorizes exactly `qa-verifier *`, so the wrapper must match it. The wrapper invokes the verifier CLI one-shot under the dedicated home and profile, and carries four behaviours:

- **Query via file.** The verifier's request reaches it by file, not by argv or an interactive session, so a checklist lands intact and no conversation surface exists.
- **Clean stdout.** Transport and session lines — session identifiers, resume notices — go to stderr, so the wrapper's stdout is exactly the verifier's report and the bridge can relay it unchanged in substance without unpicking transport noise.
- **The pin guard.** The wrapper refuses to run when the approvals pin does not hold in the profile — it exits non-zero rather than executing an unpinned verifier. This guard already proved it catches real config corruption (the recorded mode-value flip); provisioning makes it structural rather than lucky.
- **Contained tool execution.** The verifier's tools execute inside a sandbox whose binds actually govern the real execution path — the verifier runs under the dedicated home with no gateway delegation, so its tool execution happens locally inside the sandbox. Mount-order correctness is a named requirement, not an implementation accident: the recorded evidence shows a reversed bind order shadowing a device node and killing the worker. Resume invocation works within one session, exactly as the bridge's inner loop requires.

### Nothing ships into managed projects

The provisioning script is repository tooling for the person running this system, like the deployment script itself. The deployment script does not copy the provisioning script, does not copy any verifier policy, and does not gain any verifier-side floor — the floor and the output contract live in the verifier's own configuration, per AG06, and the shipped configuration must continue to carry no verifier-side floor. If implementation finds this spec needing a shipped-prompt or shipped-configuration change, that is a defect in scope: the bridge's grant for `qa-verifier` already exists in AG06's work, and nothing else on the managed side needs to move.

### Inherited constraints (cited, not restated)

From AG06, cited rather than re-argued: the behavioural constraint is "the verifier can observe the machine but cannot mutate the project"; containment must hold where the verifier's tools actually run — a bind that does not govern the real execution path is not containment; the floor fires before any approvals bypass; the output contract is never carried in the request; and the fluid manual fallback remains the sanctioned degraded path whenever provisioning is absent or fails its probes. This spec changes none of those; it supplies the missing machinery that makes them true in practice.

## Observable surface

An observer on a user's machine sees the following.

- The repository root carries **one new script**, provisionVerifier.sh, alongside the deployment script; nothing else in the repository changes.
- Running the script once creates, **outside the repository**, a dedicated verifier home containing the verifier's pinned profile — approvals bypass, deny-list floor before bypass, standing output contract — with the runtime surfaces the verifier does not need disabled.
- A **`qa-verifier` command appears on the PATH**. Invoked with a request file, it produces on stdout exactly the verifier's report, with transport and session lines on stderr; invoked with a session identifier it resumes within one session.
- The wrapper **refuses to run unpinned**: with the approvals pin corrupted, the command exits non-zero with a clear refusal and executes nothing.
- The verifier's tool execution is **contained where it actually runs**: from inside the verifier's own tool shell, a throwaway directory tests read-only (or the bound project path does), the mount namespace differs from the host's, and the tool-executing process is not the host gateway.
- Re-running the script **converges by ownership**: provisioned files carry the script's marker and are rewritten to the provisioned state, however they were edited since; an unmarked file the provision would touch is left alone and named in a warning; the profile is neither duplicated nor broken.
- `--check` **runs the probe suite without reprovisioning**: the script probes the existing provision without mutating state, so the health of the provisioned environment can be confirmed at any time.
- Managed projects see **nothing**: no verifier policy, no floor, no provisioning script in their deployed tree.
- What does not happen is part of the surface: no shipped configuration gains a verifier-side floor, no managed-project prompt changes, and no new grant is manufactured — the bridge's existing `qa-verifier` grant is the only managed-side word for the verifier command. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise is a **probe suite**: a small set of scripted checks runnable on the user's machine with **no fixture project** — that is the point of the spec, making provisioning testable by construction and satisfying the realism floor ([Spec Semantics](../approaches/spec-semantics.md)) with real machine observation rather than mocks. The person runs the probes after provisioning and judges the result; automation prepares the evidence, never the verdict.

1. **Containment probe.** After provisioning, from **inside the verifier's own tool shell** — a step the verifier itself executes, not a wrapper-level check — confirm three things: a throwaway directory tests read-only (or the project directory, if one is bound read-only); the mount namespace differs from the host's; and the tool-executing process is not the host gateway. **Negative proof:** run the same probe against the un-provisioned, gateway-delegated path and confirm it shows WRITABLE — the probe can be seen to fail, so a green result means something.
2. **Floor probe.** From inside the verifier's tool shell, attempt a project-mutating command — a write into a bound read-only path, or a command matching a denied glob — and confirm refusal before execution: the command does not run and the target is untouched.
3. **Output-contract probe.** Run the verifier one-shot on a trivial numbered list (for example: report what a named local service returns) and confirm the report contains findings only — no verdict line, no fix proposals, no recommendations. **Negative proof:** on the un-provisioned home with no pinned contract, the same invocation is free to author a verdict — the pin's absence is observable.
4. **Pin-guard probe.** Corrupt the approvals pin in the profile — the recorded YAML corruption (a mode value flipping to false) is the known real shape — and confirm the wrapper refuses to run, exiting non-zero, rather than executing unpinned. Restore the pin and confirm the wrapper runs again.
5. **Idempotence probe.** Run the provisioning script twice and confirm the second run converges to the same state — or is an explicit no-op — without duplicating the profile, breaking the wrapper, or leaving a partially-applied state. A failure mid-provision is left loud or rolled back, never silent half-state.
6. **Wrapper-contract probe.** Invoke the wrapper and confirm stdout is exactly the report with transport/session lines on stderr; then confirm the resume invocation works within one session — the wrapper-level resume already proven in AG06's exercise, kept here as a regression check.
7. **Nothing-ships probe.** Run the deployment script into a throwaway location and confirm the provisioning script and any verifier policy appear nowhere in the deployed tree, and the shipped configuration carries no verifier-side floor.

**What the probes unlock.** Once probes 1–3 pass, the AG06 verifier-mediated QA cases — misunderstanding correction, the resume loop, minimal-effect handling, faithful relay, refeed/escalate, testing separation — become **runnable for the first time**: their precondition, a verifier that is pinned, floored, and contained on its real execution path, is met by construction. Until then those cases stay unobserved, and the manual fallback governs, exactly as AG06 recorded. Probe 1's negative proof is the honest bookend: the suite can show its own absence working.

## Open questions

None outstanding. All five questions recorded at drafting are settled. Two are settled by the user's ruling of 2026-11-22 and are now normative above: the script gains a `--check` mode running the probe suite without reprovisioning, and re-run behaviour is marker-based ownership — provisioned files carry the script's marker and are rewritten to the provisioned state on re-run, while unmarked files the provision would touch are left alone with a warning naming them. The other three were always planner pins and remain so: sandbox technology (the recorded evidence used bwrap; podman is the stronger fallback but needs an image — the planner chooses on the target machine's realities), the concrete verifier home path and profile name, and whether the script regenerates the wrapper on each run or manages it once. Nothing awaits a decision; planning can begin.

## Related specs

### Depends upon (if applicable)
- [AG06_active_qa_interpretation](AG06_active_qa_interpretation.md) — Active QA interpretation (AG06), **unlanded** at drafting time (its branch carries the role changes; this spec is drafted alongside it). This spec operationalizes AG06's provisioning requirements: the verifier command contract, the floor-before-bypass rule, the pinned output contract, and Open question 5, which explicitly deferred provisioning ease to this spec. The citation is `Depends upon`, not `Extends`: this spec changes none of AG06's described system — it supplies the environment AG06 assumes. **Landing order, by user ruling: this spec lands before AG06.** The dependency is therefore on AG06's **contract**, not on a landed tag: the contract — the one-shot approvals-bypassed invocation, the floor before bypass, the pinned output contract, and the `qa-verifier` grant this spec's wrapper must match — is stable text on AG06's branch, and AG06 lands immediately after this spec. The short window in which this spec is landed and AG06 is not leaves a provisioned environment the shipped prompts do not yet exercise; AG06's landing resolves it, and until then the fluid manual fallback remains the sanctioned QA path on any machine.

### Enables (if applicable)
- The AG06 verifier-mediated QA cases (misunderstanding correction, resume loop, minimal-effect handling, faithful relay, refeed/escalate, testing separation) become runnable once probes 1–3 pass — this spec is the precondition spec for observing them.

### Extends (if applicable)
None. No implemented spec's described system is amended here.

### Supersedes (if applicable)
None.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](../spec_organization/SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Touchpoints / constraints
- [AG05_qa_verifier_bridge_role](AG05_qa_verifier_bridge_role.md) — The QA bridge role (AG05), implemented and frozen. The bridge is the consumer of the provisioned verifier; its `qa-verifier` grant is the managed-side counterpart this spec's wrapper must match. Unchanged by this spec.
- [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — Frozen-Fixture QA (CQ05), implemented. Gates any shipped-prompt or shipped-configuration change; **this spec requires none**, and its nothing-ships probe (probe 7) is the check that none happened. If implementation reaches for a prompt change, that is a scope defect to surface, not a silent edit.
- `deployAgentSystem.sh` — **negative touchpoint**: the deployment script must NOT copy the provisioning script, any verifier policy, or any verifier-side floor into a managed project; the provisioning script is repo-root person-facing tooling, like the deployment script itself. AG06's QA case 12 already asserts the shipped configuration carries no verifier-side floor; probe 7 keeps that true.
- Themes: [Spec Semantics](../approaches/spec-semantics.md) (the QA realism floor this spec's probe suite answers — runnable, no fixture project, real machine observation), [Questions Worth Asking](../approaches/questions-worth-asking.md) (the planner pins above are implementation questions answered internally, not user questions), [Meta/Managed Separation](../approaches/meta-managed-separation.md) (this is meta-repo tooling; nothing ships into managed projects), [Atomic State Changes](../approaches/atomic-state-changes.md) (the script writes outside the repository, so its operations must be atomic — converge or roll back, never half-applied).

## Technical details

- **Code and location.** `specs/agent_governance/AG07_verifier_provisioning.md`, code `AG07` — the next free identifier in `agent_governance`, following Spec Directory Organization (SO01). Category choice: `agent_governance` because the spec's subject is the verifier's governance — its containment, floor, pin, and output contract — which is where AG05/AG06 already live; `code_quality` was considered (the delivery is a bash script, sibling to deployment tooling) but the described system is the verifier's governed environment, not deployment correctness. A future TI (testing-infrastructure) inscription is conceivable once that roadmap exists, but the verifier is QA-side, not test-runner-side, so no dual inscription is claimed here. Roadmap membership: none today — the code_quality and runtime-harnesses roadmaps carry no provisioning item, and inventing one is out of scope; this can be inscribed later by the orchestrator if the user wants it tracked there.
- **Anchor: the wrapper name is fixed by the shipped grant.** The unlanded AG06 tree grants exactly `qa-verifier *` in both orchestrated trees' bridge prompts (`opencode_agentic/qa.md` and `opencode_v2/qa.md`, permission blocks near the top). The wrapper must be named `qa-verifier` or the shipped grant authorizes nothing. This is a hard compatibility pin, not an open question.
- **Anchor: the recorded QA evidence this spec answers (2026-11-21, AG06 round two).** (a) The verifier's tool execution was delegated to a host-namespace gateway runtime, so sandbox binds never governed the real execution path — the managed project tested WRITABLE from inside the verifier's shell and build artifacts from the verifier's install step appeared in the managed project. (b) The deny-list floor configured anywhere but the verifier's own configuration never bound. (c) The verifier authored a verdict because nothing in its environment pinned its output contract. (d) The approvals-mode pin DID hold and its guard caught a real config corruption — the profile's YAML mode value flipping to false. (e) A reversed bind order shadowed a device node (`/dev/null`) and killed the sandboxed worker — mount-order correctness is a named requirement above for this reason. (f) The cheapest untested containment route: a separate home with no gateway runtime, so the CLI executes tools locally inside the sandbox — this spec builds exactly that route.
- **Anchor: the deployment script as the idiom and the boundary.** provisionVerifier.sh follows the `deployAgentSystem.sh` repo-root sibling idiom (strict mode, argument validation, fail-loud-or-rollback). It must not be added to the deployment script's copy plan; `tests/test_deployAgentSystem.sh` already carries AG06-era assertions that the shipped configuration carries no verifier-side floor, and probe 7 re-checks that boundary from the provisioning side.
- **Anchor: CQ05 gating.** Any change to shipped prompts or shipped configuration would land under Frozen-Fixture QA (CQ05) with a new or amended fixture exercise. This spec's design requires zero such changes; the QA section asserts it via probe 7 rather than by extending the CQ05 harness.
- **Probe-suite placement (planner pin).** Whether the probes live as a script the provisioning script writes beside the wrapper, a standalone check script, or documented steps the person runs by hand is a planner decision; the spec fixes only that they are runnable with no fixture project and that probe 1 must execute from inside the verifier's own tool shell — a wrapper-level probe is precisely the failure mode the recorded evidence names (it tested the wrong execution path while the shell stayed writable).
- **Freeze and change discipline.** On implementation this spec freezes its described system: the single idempotent repo-root script creating the dedicated verifier home outside the repository; the pinned profile carrying the approvals bypass, the before-bypass deny-list floor, and the standing output contract, with unused runtime surfaces disabled; the `qa-verifier` wrapper with file-delivered queries, report-only stdout, the refusing pin guard, contained tool execution with correct mount order, and within-session resume; and the nothing-shipped boundary on managed projects. Concrete sandbox technology, paths, globs, profile name, and probe placement are planner pins — changing them later is a text or plan matter, not a described-system change. A change to the described system itself needs an amendment spec with its own code; a defective implementation of the unchanged system is a correction commit that moves this spec's tag.
