---
code: AG14
size: medium
maturity: 2
modified_date: 2026-12-10
approaches: [spec-semantics, atomic-state-changes, escalation-and-delegation, runtime-idiom-parity]
---

# Interrupted delegation recovery

## Introduction

A quality-assurance delegation is a promise made to a person who is not in the room: hand an independent verifier a checklist, and bring back what it actually found. Interruption breaks that promise in a particular way. If the call is killed, the backend restarts, or the verifier session dies midway, the bridge is left holding a half-finished review, a possibly orphaned snapshot of the project, and a person still waiting for an answer. The failure modes are all bad in different directions: resuming a session that no longer exists wastes a long wait, restarting blindly repeats work that took a recorded 1726 seconds, declaring a generic failure throws away a recoverable review, and skipping the project cleanup leaves whatever the verifier touched still touched. The stake is that recovery from an interrupted delegation must be a decision taken on named evidence — resume this session, restart that checklist fresh, or hand the work to a person — with the project restored first, every time. This stub sketches those recovery semantics and leaves the judgement criteria, budgets, and orphan ownership to elaboration. It is inscribed in the [QA Verifier Robustness roadmap (RM04)](../../roadmaps/RM04_qa_verifier_robustness.md), its accepted home, and follows [Delegation and escalation](../../approaches/escalation-and-delegation.md): when the bridge cannot finish on its own authority, it hands the level above options and a clear call to action.

## Current state

Recovery today is covered only for the happy interruption. [Active QA interpretation (AG06)](AG06_active_qa_interpretation.md) gives the bridge an inner loop — revise the request and resume the same verifier session within one delegation — and gives the orchestrator an outer loop of refeeding a fresh session or escalating to the person; both loops assume the session survived to be resumed or the report arrived to be judged, and neither states what happens when the call itself is killed, the session is dead, or the backend is mid-restart. The fresh-start rule (a refed session never carries a session identifier across delegations) is stated, but no rule routes a dead session to a fresh restart inside the same delegation. The verifier backend — one of possibly several agents that might serve in that role — is completely encapsulated inside the provisioned `qa-verifier` wrapper: everything above it (plugin tools, the bridge, the orchestrator, and this spec's routing classes) speaks only of "the verifier backend" behind `qa-verifier`/`qa_health`, and backend-internal detail never surfaces above the wrapper.

Cleanup today is covered only for a call that returns. [Verifier containment without the permission floor (AG09)](AG09_verifier_containment_without_the_floor.md) makes the bridge capture a full baseline before each call and compare, list, and restore after it, with a named incomplete outcome when restoration cannot complete; but when the bridge itself is interrupted — host kills the tool call, the delegation aborts — the baseline snapshot is left wherever it was taken, no described owner adopts it, and a later delegation has no stated duty toward the orphaned snapshot or toward a backend process that may still be alive. The scoped tools in [The QA bridge's helpers as scoped V2 tools (AG11)](AG11_verifier_as_scoped_v2_tool.md) likewise report only coarse outcomes: a verifier report versus an unavailable or failed transport, and a restore complete versus incomplete — so a pin refusal caused by broken provisioning, a dead session, and a transient backend restart all collapse toward the generic unavailable declaration of [The QA bridge role (AG05)](AG05_qa_verifier_bridge_role.md), which hands the checklist back for a fluid manual fallback.

## Target state (sketch)

Recovery is routing, and the routing table is bridge-side, driven by the named termination classes of the sibling stub [Bounded, classified verifier call](AG13_bounded_classified_verifier_call.md). The sketch:

- **Encapsulation.** Recovery routing consumes only backend-neutral named classes surfaced through `qa-verifier`/`qa_health`: the verifier backend (one of possibly several agents) stays completely encapsulated inside the provisioned wrapper, and its name, home paths, control channels, state records, and backend-specific flags never reach the bridge or the orchestrator through this spec's outcomes or taxonomies.
- **Resume only what is recoverable.** Resume the same verifier session only when wrapper-surfaced evidence says the session still exists (an identifier was captured through the wrapper contract and wrapper or health evidence surfaces a live session); a dead session routes to a fresh verifier session inside the same delegation instead — resume-if-recoverable else fresh, the roadmap-intake default recorded here without its criteria settled.
- **Backend classes route by budget, not by reflex.** Backend-unreachable, backend-restarting-or-draining, and wedged outcomes route among waiting and resuming, starting fresh through the wrapper, retrying within a stated budget, and the manual fallback — which of these attaches to which class, and with what budget, is open.
- **Provisioning defects are named as such.** A pin refusal (and its provisioning-class siblings) produces a named provisioning-defect outcome to the orchestrator, not the generic unavailable declaration, so a broken verifier environment is fixed rather than worked around as if the verifier were merely absent.
- **Cleanup before any outcome, always.** On abort as on normal return, the project-state cleanup is mandatory and completes — or is itself classified — before any recovery outcome is emitted; where the host killed the bridge before cleanup could run, the next delegation recovers the orphaned conventional snapshot at its start, and only after verifying, through wrapper-surfaced evidence, that the backend child is no longer alive.
- **Recovery budgets bound the repetition.** Resume attempts, fresh restarts, and total repeated work inside one delegation are bounded by numbers this stub does not set, so recovery can neither loop forever nor silently repeat unbounded long work.

The orchestrator side stays as the accepted defaults set it: the bridge's transport identity and internal evidence stay inside the bridge, and what crosses to the orchestrator is a distinct named outcome class plus the cleanup status, with options and a call to action where the delegation cannot finish.

## Open questions

1. **Fresh-versus-resume judgement and the repeat-work bound (top question).** What wrapper-surfaced evidence is sufficient to judge a session recoverable (captured identifier, live-session or lease evidence surfaced through the wrapper, backend health class from `qa_health`), who judges it (bridge alone, or orchestrator on a named class), and what bound — attempts, elapsed time, checklist steps repeated — caps the work a recovery may repeat before it must escalate or fall back to a person?
2. **The routing table, class by class.** For each named backend-neutral class from AG13 (wrapper-missing, backend-missing, pin-refused, backend-unreachable, backend-restarting-or-draining, wedged, signalled, timeout, dead-session): resume, fresh restart, bounded retry, manual fallback, or provisioning-defect outcome — and which classes may never auto-retry?
3. **Subject matching on a fresh restart.** How does a fresh verifier session inside the same delegation prove it is the same subject (the bounded spec-code-plus-subject identity of AG06), and how is that reconciled with AG06's rule that a session identifier never crosses a delegation boundary — is a within-delegation fresh restart a new delegation or the same one?
4. **Orphan ownership when the bridge dies.** Who owns an orphaned snapshot and a possibly orphaned backend child if the bridge or host dies mid-delegation: the next delegation, a provisioning sweep, or the orchestrator — by what conventional snapshot path does the next delegation find it, under what time-to-live, and matched to which project?
5. **Cleanup while the backend child may live.** Before any restore, what wrapper-surfaced evidence proves the backend child dead (process, session, lease, or health evidence relayed by the wrapper, whose backend reading stays inside the wrapper), what happens if it is still alive or wedged, and is waiting, signalling through the wrapper, or escalating the stated order — never restoring under a live backend child?
6. **Ordering across delegations.** When a next delegation recovers an orphan snapshot, does it restore first and then take its own baseline, what happens to project changes made between the two delegations, and when is an orphan snapshot instead declared unrecoverable with a named incomplete outcome?
7. **Retry and resume budgets.** How many attempts per class, what waiting behaviour for a draining or restarting backend (and what `qa_health` evidence from AG15 may be consulted between attempts), and how do per-attempt bounds from AG13 compose into a delegation-level bound?
8. **Outcome shape to the orchestrator.** What fields carry the distinct named class plus cleanup status (complete, incomplete, orphan-recovered, orphan-unrecoverable), which classes retain the AG05 checklist handback for the manual fallback, and which receive options with a call to action instead?
9. **Provisioning-defect handback.** For a pin refusal named as a provisioning defect: does the checklist still hand back, does the manual fallback apply before provisioning is repaired or only after, and what wording keeps it visibly distinct from "QA verifier unavailable"?
10. **Exercise ages for prompt changes.** If the shipped bridge or orchestrator prompts gain this routing, which Frozen-Fixture QA ages exercise it (the mature age only, following the AG09 precedent, or more), and which abort, kill, and orphan fixtures — extending the AG13 stub shapes — prove each route?
11. **The pi gap, stated plainly.** The pi variant has no bridge and no in-process subagent dispatch ([Pi method parity (PI01)](../pi_parity/PI01_pi_method_parity.md), AG05's declared gap): what wording declares this recovery absent there rather than silently promising it, without manufacturing a pi resume idiom?

## Related specs

### Depends upon (if applicable)

- [Bounded, classified verifier call](AG13_bounded_classified_verifier_call.md) — sibling stub in the same roadmap home, unimplemented; its named termination classes are what this spec's routing table would consume, so elaboration of this spec waits on that taxonomy being settled there (a sequencing dependency only; it does not affect this spec's code under SO10).

### Enables (if applicable)

- The orchestrator's manual-fallback and escalation decisions on interrupted work, which today receive only the generic unavailable declaration; no separate spec is created for that consumer here.

### Extends (if applicable)

- [AG06_active_qa_interpretation](AG06_active_qa_interpretation.md) — Active QA interpretation (AG06), implemented and frozen; this stub sketches extending its resume loop and orchestrator refeed loop with dead-session, backend-state, and abort routing, its request-only revision and fresh-start rules standing.
- [AG09_verifier_containment_without_the_floor](AG09_verifier_containment_without_the_floor.md) — Verifier containment without the permission floor (AG09), implemented and frozen; this stub sketches extending its cleanup duty to aborts and host kills, including orphan-snapshot recovery by the next delegation, its baseline, no-keep-set, and incomplete-outcome rules standing.
- [AG11_verifier_as_scoped_v2_tool](AG11_verifier_as_scoped_v2_tool.md) — The QA bridge's helpers as scoped V2 tools (AG11), implemented and frozen; this stub sketches the bridge consuming its named outcomes (expanded per AG13, classified from the wrapper contract only) to drive routing, its executor delegation and scoping standing.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [AG05_qa_verifier_bridge_role](AG05_qa_verifier_bridge_role.md) — The QA bridge role (AG05), implemented and frozen; touched, not extended, here: its unavailable contract and checklist handback are re-scoped by the distinct named classes (notably the provisioning-defect outcome), under the freeze discipline below.
- [QA Verifier Robustness roadmap (RM04)](../../roadmaps/RM04_qa_verifier_robustness.md) — home roadmap for this stub, inscribed there at roadmap intake; the roadmap is being written in parallel and is not edited by this stub.
- [Runtime harnesses roadmap (RM03)](../../roadmaps/RM03_runtime_harnesses.md) — touchpoint only, not home: runtime research context, with the pi declared gap carried from PI01 rather than answered here.
- [Frozen-Fixture QA (CQ05)](../code_quality/CQ05_frozen_fixture_qa.md) — implemented; gates any shipped-prompt change this spec later requires, with its exercise ages an open question above (10).
- [Spec Amendment Codes (SO10)](../spec_organization/SO10_spec_amendment_codes.md) — three distinct specs are cited under Extends, so under SO10 this spec keeps a base code (AG14), never a suffixed amendment code; the AG13 dependency and the AG05 touchpoint are not counted by that rule.
- Themes: [Spec Semantics](../../approaches/spec-semantics.md) (freeze discipline), [Atomic State Changes](../../approaches/atomic-state-changes.md) (cleanup leaves the project either exactly as before or named-incomplete, never silently partial), [Delegation and escalation](../../approaches/escalation-and-delegation.md) (options plus a call to action when the bridge's authority ends), [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) (the pi gap declared, not manufactured away).

## Technical details

- **Code and location.** `specs/agent_governance/AG14_interrupted_delegation_recovery.md`, code `AG14` — the next free base identifier in `agent_governance` after AG13 in this roadmap's stub set; a base code is justified because three distinct implemented specs are cited under Extends (AG06, AG09, AG11), which SO10 reserves for base codes, and no suffixed code is forced.
- **Freeze discipline.** This stub changes no implemented spec and edits no frozen text; on implementation the elaborated spec would freeze its own described system (routing table, budgets, orphan ownership, outcome shape, and the encapsulation rule) under its own tag while AG05, AG06, AG09, and AG11 keep theirs, and any later described-system change would need a further amendment spec, a text revision preserving the system, or a correction commit for a defective implementation.
