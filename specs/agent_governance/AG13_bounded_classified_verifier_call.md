---
code: AG13
size: medium
maturity: 2
modified_date: 2026-12-10
approaches: [spec-semantics, atomic-state-changes, meta-managed-separation, questions-worth-asking]
---

# Bounded, classified verifier call

## Introduction

An independent review is only useful if it ends. When a person waits on an autonomous quality-assurance close, a verifier call that hangs in silence gives them the worst of every outcome: no report to act on, no honest failure to route around, and the whole close blocked behind a process nobody can classify. The stake is plain for anyone relying on the result — time passes, nothing is learned, and the tempted shortcut is to trust the builder's own account because the independent check never came back. A verifier call therefore needs the same honesty at its edges that it has at its centre: a bound beyond which it stops waiting, and a named classification of how the call ended, so the next decision (resume, restart fresh, or hand the checklist to a person) rests on evidence rather than on guessing why the silence happened. This stub sketches that bounded, classified call and leaves the exact bound, the exact taxonomy, and the layering to elaboration. It is inscribed in the [QA Verifier Robustness roadmap (RM04)](../../roadmaps/RM04_qa_verifier_robustness.md), its accepted home, and is governed by [Spec Semantics](../../approaches/spec-semantics.md) for the described-system freeze and the realism floor for its exercises.

## Current state

The bridge reaches the verifier through the scoped tool in [The QA bridge's helpers as scoped V2 tools (AG11)](AG11_verifier_as_scoped_v2_tool.md), whose executor delegates to the provisioned wrapper from [Verifier provisioning reconciled (AG08)](AG08_verifier_provisioning_reconciled.md) and returns a structured outcome that separates a verifier report from an unavailable or failed transport; the wrapper enforces the quoted-only approvals pin, delivers the request by file, keeps standard output report-only with transport lines (including the session identifier) on standard error, and supports resume and a project directory. The verifier backend — one of possibly several agents that might serve in that role — is completely encapsulated inside that wrapper: everything above it (plugin tools, the bridge, the orchestrator, and this spec's taxonomy) speaks only of "the verifier backend" behind `qa-verifier`, and backend-internal detail never surfaces above the wrapper.

That outcome is too coarse for everything that actually goes wrong. A missing wrapper, a missing verifier backend (recorded exit 127), a refused pin (recorded exit 3), an unreachable backend, a backend restarting or draining, a wedged verifier, a signalled call, a timed-out call, and a dead session all arrive at the bridge wearing roughly the same "failed transport" face, so no caller can route them differently and nobody can tell a provisioning defect from a transient backend state. The wrapper handles its own interrupt and terminate signals by exiting through its cleanup path, and [Verifier containment without the permission floor (AG09)](AG09_verifier_containment_without_the_floor.md) makes every call termination a cleanup trigger on the bridge side, but nothing in the described system forwards a signal onward to the backend child, imposes a watchdog bound, or gives the tool a timeout of its own.

Two pieces of recorded evidence bound any future design. A legitimate verifier run has been recorded at 1726 seconds, so a short naive wall-clock limit would kill real quality-assurance work mid-observation; and the session identifier is reported on standard error when the transport reports it, so a call that hangs or is killed before that report leaves the bridge with no identifier to resume from, even though any backend-side session evidence is known only inside the wrapper and no current mechanism surfaces it early enough for the bridge to use in recovery.

## Target state (sketch)

A verifier call ends, one way or another, inside a stated bound and under a stated name. The sketch has five limbs, none of them settled in detail:

- **Encapsulation.** The verifier backend is completely encapsulated within the provisioned `qa-verifier` wrapper: plugin tools, the bridge, the orchestrator, and every taxonomy in AG13–AG15 speak only of "the verifier backend" behind `qa-verifier`/`qa_health`, and backend names, home paths, control-channel and state-record names, and backend-specific flags are wrapper-internal only, never appearing above the wrapper.
- **Signal forwarding.** An interrupt or terminate received by the wrapper is forwarded to the backend child pid, so asking for a call to stop actually stops the work, not only the intermediary waiting on it; grace, escalation, and process-group ownership are open (see Open questions).
- **A watchdog bound, layered.** The call carries a bound enforced at one or both of two layers — a watchdog bound in the wrapper, possibly invoking a backend-side budget facility through the wrapper's own backend knowledge, and a plugin timeout with an abort signal where the host provides one — with per-tool bounds so the verifier call, a resume call, and other tools are not governed by one blunt number; which layer owns what, and what happens when the host kills the tool call outright, is open.
- **Early session recovery, wrapper-side only.** The wrapper, using its own backend knowledge alone, emits or records the session identifier early enough (early standard-error emission or a wrapper-owned status file, under a streamed contract with the plugin) that a later hang, kill, or timeout still leaves the bridge able to consider resume; neither the plugin nor the bridge reads backend session records directly, and both learn the identifier only through the wrapper's contract.
- **An exit and signal taxonomy, with partial output labelled.** Termination is classified, by the plugin from `qa-verifier`'s exit, signal, and output contract only, into named backend-neutral classes — at minimum the candidate classes wrapper-missing, backend-missing (127), pin-refused (3), backend-unreachable, backend-restarting-or-draining, wedged-versus-busy, signalled, timeout, and dead-session — and any partial standard output is preserved but labelled as partial, never presented as a verifier report; the exact classes and their consequences are open.

Two roadmap-intake defaults are recorded here as leanings, not settlements: bounding leans toward evidence of being wedged over a pure wall-clock ceiling, with the basis itself as Open question 1 below; and whatever classification this spec lands is consumed by the recovery routing in [Interrupted delegation recovery](AG14_interrupted_delegation_recovery.md) rather than decided here. One acceptance constraint is sketched now: the bound and the classifier add no second pin guard and no second restoration logic — the wrapper's pin stays the pin (AG08) and the bridge's post-call cleanup stays the cleanup (AG09), the plugin classifies only `qa-verifier`'s observable contract and never backend-internal state directly, and a probe that finds either logic duplicated fails the exercise.

## Open questions

1. **Timeout basis and values (top question).** Is the bound a pure wall-clock ceiling, a staleness bound on heartbeat or log evidence as surfaced through the wrapper, a backend-side budget facility invoked by the wrapper through its own backend knowledge, or a hybrid in which wall-clock is only the outer ceiling and evidence of wedgedness ends the call sooner — and what values does each basis take, given a recorded legitimate run of 1726 seconds? Does the first call and a resume call share a bound?
2. **Kill escalation and process-group ownership.** After a signal is forwarded, what grace period precedes a harder kill, who owns the process group (wrapper, plugin, or host), is the backend child signalled alone or as a group, and what reaps the child when the host kills the tool call itself?
3. **Taxonomy: exact classes and their consequences.** What is the final backend-neutral class list, which exit codes and signals of the wrapper contract map to which class, what structured fields accompany each class (session identifier present or not, partial output present or not, evidence ages), and which consequences belong here versus in the recovery routing of AG14?
4. **Early session mechanism and status-file shape, wrapper-side only.** By what wrapper-internal means does the wrapper emit or record the session identifier early from its own backend knowledge (early standard-error emission, a wrapper-owned status file, or a streamed contract with the plugin), where does any status file live inside the wrapper's own territory, what is its time-to-live and cleanup rule, how are concurrent calls and projects kept from colliding, and how much of that wrapper-surfaced evidence may the bridge trust — the plugin and bridge never reading backend session records themselves?
5. **Resume-call bounding.** A 180-second probe precedent is recorded for resume-style calls: does a resume get that probe bound, the first call's full bound, or a bound of its own, and what class results when the probe itself wedges?
6. **Plugin versus wrapper layering.** If the plugin can impose a timeout and abort signal, what does the wrapper watchdog still own, how do the two timers avoid fighting, and who bounds and reaps the backend child in the host-killed case where the plugin layer is gone but the wrapper and backend child may live?
7. **Wedged versus busy evidence.** Which evidence, as surfaced through the wrapper, distinguishes a wedged backend from a merely busy one (heartbeat and state-record staleness, session-lease evidence, log tail), what thresholds apply inside the wrapper, and how is a legitimately long tool execution protected from a false wedged verdict?
8. **Partial output handling.** Where is partial standard output preserved, for how long, under what label and truncation limits, and what wording or field guarantees the bridge and orchestrator can never relay it as a verifier report?
9. **Stub fixtures for every class.** Which faithful stubs (sleeping, signal-accepting, partial-then-hanging, backend-failure-shaped) extend the AG11 stub suite so each taxonomy class has a negative proof, without a canned "all good" stub that AG11 already voids?
10. **No-second-logic acceptance.** How is it demonstrated that the watchdog and classifier contain no second pin guard, no second restore logic, and no direct backend reading in the plugin — inspection, grep, the AG08 pin probe run through the new path, or all three?

## Related specs

### Depends upon (if applicable)

None new beyond the implemented specs cited under Extends below; their dependency is already satisfied.

### Enables (if applicable)

- [Interrupted delegation recovery](AG14_interrupted_delegation_recovery.md) — the sibling stub in the same roadmap home, which would consume this spec's named classes to route resume, fresh restart, retry, or manual fallback bridge-side.
- [Passive verifier health](AG15_passive_verifier_gateway_health.md) — the sibling stub whose health evidence, surfaced through `qa_health`, a wedged-versus-busy classification would partly rest on; the dependency between the two is reciprocal and unsettled.

### Extends (if applicable)

- [AG08_verifier_provisioning_reconciled](AG08_verifier_provisioning_reconciled.md) — Verifier provisioning reconciled (AG08), implemented and frozen; this stub sketches adding signal forwarding, a watchdog bound, and early session emission to its wrapper, with the pin guard and transport contract standing.
- [AG09_verifier_containment_without_the_floor](AG09_verifier_containment_without_the_floor.md) — Verifier containment without the permission floor (AG09), implemented and frozen; this stub sketches classifying every termination path that triggers the bridge's post-call cleanup, without changing the cleanup duty itself.
- [AG11_verifier_as_scoped_v2_tool](AG11_verifier_as_scoped_v2_tool.md) — The QA bridge's helpers as scoped V2 tools (AG11), implemented and frozen; this stub sketches expanding its tool executor's outcome discriminator and adding a plugin-side timeout where the host provides one, the plugin classifying only the wrapper's contract.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [QA Verifier Robustness roadmap (RM04)](../../roadmaps/RM04_qa_verifier_robustness.md) — home roadmap for this stub, inscribed there at roadmap intake; the roadmap is being written in parallel and is not edited by this stub.
- [Runtime harnesses roadmap (RM03)](../../roadmaps/RM03_runtime_harnesses.md) — touchpoint only, not home: provisioning and runtime-surface research context; this stub is deliberately not inscribed there or in a testing-infrastructure home.
- [Frozen-Fixture QA (CQ05)](../code_quality/CQ05_frozen_fixture_qa.md) — implemented; gates any shipped-prompt or shipped-plugin change this spec later requires, with the fixture ages the exercise covers still to be stated at elaboration.
- [Spec Amendment Codes (SO10)](../spec_organization/SO10_spec_amendment_codes.md) — three distinct specs are cited under Extends, so under SO10 this spec keeps a base code (AG13), never a suffixed amendment code, and no family is claimed.
- Themes: [Spec Semantics](../../approaches/spec-semantics.md) (freeze discipline and the realism floor), [Atomic State Changes](../../approaches/atomic-state-changes.md) (terminations leave either the prior state or the intended state, never a silent partial), [Meta/Managed Separation](../../approaches/meta-managed-separation.md) (the provisioned wrapper stays outside shipped trees while the plugin ships), [Questions Worth Asking](../../approaches/questions-worth-asking.md) (the open questions are deliberation questions, not planner details smuggled into target state).

## Technical details

- **Code and location.** `specs/agent_governance/AG13_bounded_classified_verifier_call.md`, code `AG13` — the next free base identifier in `agent_governance` after AG12; a base code is justified because three distinct implemented specs are cited under Extends (AG08, AG09, AG11), which SO10 reserves for base codes, and no suffixed code is forced.
- **Freeze discipline.** This stub changes no implemented spec and edits no frozen text; on implementation the elaborated spec would freeze its own described system (bound, taxonomy, layering, preservation, and the encapsulation rule) under its own tag while AG08, AG09, and AG11 keep theirs, and any later described-system change would need a further amendment spec, a text revision preserving the system, or a correction commit for a defective implementation.
