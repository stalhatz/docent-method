---
code: AG15
size: medium
maturity: 3
modified_date: 2026-12-10
approaches: [spec-semantics, meta-managed-separation, runtime-idiom-parity, questions-worth-asking]
---

# Passive verifier health

## Introduction

When an independent review stalls, the person waiting on it faces a question no report can answer for them: is the verifier still working, still starting, quietly shutting down to restart, wedged beyond help, or simply not there? Each state demands a different response — wait patiently through a long legitimate run, resume when the backend has finished restarting, restart fresh against a dead session, or stop and run the checklist by hand — and guessing wrong is expensive in both directions: abandoning a healthy long run wastes the recorded 1726-second class of real work, while waiting on a wedged backend wastes the person. The bridge that owns the verifier conversation needs a health answer it can act on, and the health check itself must not disturb the thing it checks: a probe that starts the backend, mints a credential or ticket, or makes live network calls merely to ask whether the backend is well would manufacture the very states it reports. This stub sketches a passive, read-only health capability for the bridge alone; its placement inside the wrapper is settled by user decision, and only which wrapper-internal backend surfaces the wrapper relies on, plus drift handling and the output shape, are left to elaboration. It is inscribed in the [QA Verifier Robustness roadmap (RM04)](../../roadmaps/RM04_qa_verifier_robustness.md), its accepted home, under [Spec Semantics](../../approaches/spec-semantics.md) and [Meta/Managed Separation](../../approaches/meta-managed-separation.md) for what ships and what stays provisioned.

## Current state

The bridge's reach today is presence, not health. [The QA bridge's helpers as scoped V2 tools (AG11)](AG11_verifier_as_scoped_v2_tool.md) registers two tools — `qa_verifier` and `qa_restore` — each behind a global deny with a QA-role allow, each delegating to its provisioned program with no second implementation; reach is tested by the presence of the verifier tool or binary, and no tool asks the running system how it is. The provisioning side has its own health story, the check-mode probe suite of [Verifier provisioning reconciled (AG08)](AG08_verifier_provisioning_reconciled.md), but that proves the provisioned mechanism on demand, not the live backend's state in the middle of a delegation, and the wrapper it describes has no health mode yet.

What live state exists is known only inside the wrapper that encapsulates the backend. Evidence recorded under AG08 established the shape generically: one backend instance may serve several profiles through a shared control or status channel, so a profile-served answer cannot be read off a per-profile artifact by anything above the wrapper. Around that channel the backend keeps further wrapper-internal candidate surfaces — state and heartbeat records, session leases, and a log tail — none of them described in any implemented spec as a health surface, and none of them surfaced through `qa-verifier` to the bridge today. The verifier backend is one of possibly several agents that might serve in that role; it is completely encapsulated within the provisioned `qa-verifier` wrapper, so backend names, home paths, channel and record names, and backend-specific flags are wrapper-internal only and must stay out of every surface above the wrapper.

## Target state (sketch)

Placement is settled by user decision and is not an open question: the health logic lives inside `qa-verifier`, as a `--health` mode on the AG08-owned wrapper surface, amended by this spec. The `qa_health` plugin tool is a thin AG11-pattern typed adapter over that mode: it asserts the caller's permission first, passes its arguments as data (argv) to the wrapper, and returns the wrapper's structured, backend-neutral result — a classification such as alive, starting, draining-or-restarting, wedged, unreachable, backend-missing, or profile-not-served, with the exact enum left as a stub question below. The plugin must not read backend homes, sockets, or state files, and must not know backend names, paths, or flags; it classifies only what the wrapper surfaces through its contract. Health remains callable only inside the bridge — the accepted roadmap default is that health output is never relayed raw, and the orchestrator receives only the distinct named outcome classes that sibling recovery routing in [Interrupted delegation recovery](AG14_interrupted_delegation_recovery.md) derives from it.

- **Encapsulation.** The verifier backend (one of possibly several agents) is completely encapsulated within the provisioned `qa-verifier` wrapper, whose `--health` mode is the sole reader of backend-internal surfaces: plugin tools, the bridge, the orchestrator, and every taxonomy in AG13–AG15 speak only of "the verifier backend" behind `qa-verifier`/`qa_health`, and backend names, home paths, control-channel and state-record names, and backend-specific flags are wrapper-internal only.

Inside the wrapper, evidence may be drawn passively and ranked, strongest first, along the lines recorded at roadmap intake and named generically here: the backend's control or status channel (an identify-and-status exchange under a short bound of about two seconds); state and heartbeat records (freshness under roughly 120 seconds, together with the serving process identity); heartbeat evidence for the wedged-versus-busy judgement; session leases for an optional lease-present answer; and the log tail's last line as a thinking-versus-tool-running label. Which of these the wrapper may rely on, and their ranking when they disagree, is Open question 1.

Two hard constraints are settled and belong in any elaboration: passive only — no mutating backend commands to learn state: no start/ensure, no credential/ticket minting, no live network probes; and bounded — a health call that can itself hang would recreate the disease it diagnoses, so its own duration and its own failure classification are part of the sketch, not an afterthought.

## Open questions

1. **Which wrapper-internal backend surfaces may the wrapper rely on (top question).** The backend is external and fast-moving, and its name and internals stay inside the wrapper: which generic surfaces — the control/status channel, state and heartbeat records, session leases, the log tail — may the `--health` mode rely on, which are merely opportunistic evidence, and what is the ranking when they disagree, such as a stale state record against a live control-channel answer or a log label against heartbeat evidence?
2. **Drift and version handling inside the wrapper.** How does the wrapper learn and record the backend version it is speaking to, what does the `--health` mode do against an unknown or drifted version (classify degraded, fall back to the most stable surfaces only, or report a named wrapper-internal failure above the wrapper in backend-neutral terms), and who re-probes when the backend upgrades under a provisioned wrapper?
3. **Exact result enum and profile semantics.** What is the final backend-neutral enum around the sketched alive, starting, draining-or-restarting, wedged, unreachable, backend-missing, and profile-not-served values, which of those states are directly observable through the control/status channel versus inferred inside the wrapper from process identity, record freshness, or channel behaviour, and what proves the verifier's profile is the one served when one backend instance serves several profiles?
4. **Health output shape to the bridge.** What exact fields accompany the class (profile-served or not, lease present or absent, evidence ages), how much evidence the wrapper surfaces for the bridge's own judgement, and by what construction is the raw health output guaranteed never to be relayed to the orchestrator — the thin adapter returning only the structured backend-neutral result?
5. **Invocation points.** Is health consulted before the first call as preflight, only after a failure to classify it, between resume attempts, or at every point — and what latency budget does each invocation point permit, given the roughly two-second control-channel bound sketched above?
6. **Failure of health itself.** How does the wrapper classify, in backend-neutral terms relayed by the thin adapter, a control-channel timeout, a missing or malformed state record, and a permission refusal, so that "health could not tell" is never dressed as "backend unreachable" — and what bound, composed with AG13's bounds, keeps the health call from hanging the delegation it serves?
7. **Wedged-versus-busy thresholds inside the wrapper.** What heartbeat and state-record freshness windows separate wedged from busy, how reliable is the log tail's last-line label, and how is a legitimately long tool execution (the recorded 1726-second class) protected from a false wedged verdict?
8. **Session lease lookup coupling.** If health answers lease presence for a session identifier, which wrapper-internal record does the wrapper consult, how does that couple to the early session evidence AG13's wrapper-side mechanism surfaces, what freshness or time-to-live applies, and what minimal backend-neutral answer crosses to the bridge?
9. **`--check` probe addition.** Does the wrapper's check-mode probe suite (AG08) gain a leg that exercises the `--health` mode and records the probed backend version without mutating anything, what does that leg assert (passive-only behaviour, bounded duration, backend-neutral result shape), and how does it fail when the backend drifts?
10. **Shipping and exercise consequences.** A third tool means a third global deny, a third QA-role allow, and shipped-prompt wording: how do the AG12 boundary probe's positive assertions and the Frozen-Fixture QA exercise (CQ05) extend to a thin adapter whose health logic stays provisioned inside the wrapper, and at which fixture ages is it exercised?

## Related specs

### Depends upon (if applicable)

- [Bounded, classified verifier call](AG13_bounded_classified_verifier_call.md) — sibling stub in the same roadmap home, unimplemented; its wedged-versus-busy taxonomy is what this spec's health classes would partly feed, and this spec's classes are what its evidence thresholds would partly rest on — a reciprocal, unsettled dependency recorded for sequencing in RM04 (it does not affect this spec's code under SO10).

### Enables (if applicable)

- [Interrupted delegation recovery](AG14_interrupted_delegation_recovery.md) — the sibling stub whose bridge-side routing table would consult this health classification between attempts; and AG13's wedged-versus-busy classification, which would consume the same wrapper-surfaced evidence.

### Extends (if applicable)

- [AG11_verifier_as_scoped_v2_tool](AG11_verifier_as_scoped_v2_tool.md) — The QA bridge's helpers as scoped V2 tools (AG11), implemented and frozen; this stub sketches a third scoped tool on its exact pattern (global deny plus QA-role allow, permission asserted first, the provisioned program delegated to as data, no second implementation), here a thin adapter over the wrapper's health mode.
- [AG08_verifier_provisioning_reconciled](AG08_verifier_provisioning_reconciled.md) — Verifier provisioning reconciled (AG08), implemented and frozen; this spec amends its wrapper surface with the settled `--health` mode, below which backend knowledge stays wrapper-internal, the wrapper's pin guard and transport contract standing.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [QA Verifier Robustness roadmap (RM04)](../../roadmaps/RM04_qa_verifier_robustness.md) — home roadmap for this stub, inscribed there at roadmap intake; the roadmap is being written in parallel and is not edited by this stub.
- [Runtime harnesses roadmap (RM03)](../../roadmaps/RM03_runtime_harnesses.md) — touchpoint only, not home: runtime provision research context (what the harness already provides is the first rung of its sourcing question), deliberately not this stub's home.
- [Frozen-Fixture QA (CQ05)](../code_quality/CQ05_frozen_fixture_qa.md) — implemented; gates the shipped-prompt and shipped-configuration change a third tool requires, with exercise ages open above (10).
- [AG12_verifier_shipping_boundary_retirement](AG12_verifier_shipping_boundary_retirement.md) — implemented and frozen; touched, not extended, here: its positive shipping-boundary statement and ninth-probe assertions constrain the settled placement from the other side — the thin adapter ships, the wrapper's health logic stays provisioned outside.
- [Spec Amendment Codes (SO10)](../spec_organization/SO10_spec_amendment_codes.md) — two distinct specs are cited under Extends (AG11 and AG08), so under SO10 a suffixed code is not available and never forced: this spec keeps the base code AG15.
- Themes: [Spec Semantics](../../approaches/spec-semantics.md) (freeze discipline), [Meta/Managed Separation](../../approaches/meta-managed-separation.md) (health logic provisioned inside the wrapper outside shipped trees; only the thin typed adapter ships), [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) (source from what the backend and runtime already provide, through the wrapper, before reading anything above it), [Questions Worth Asking](../../approaches/questions-worth-asking.md) (reliance on unstable wrapper-internal surfaces is a deliberation question for the user, recorded openly above).

## Technical details

- **Code and location.** `specs/agent_governance/`, code `AG15` — the next free base identifier in `agent_governance` after AG14 in this roadmap's stub set; a base code is justified because two distinct implemented specs are cited under Extends (AG11, AG08), which SO10 reserves against suffixed codes (a suffix is licensed only by citing exactly one distinct spec, and its family must match that spec).
- **Freeze discipline.** This stub changes no implemented spec and edits no frozen text; on implementation the elaborated spec would freeze its own described system (settled wrapper-owned `--health` placement with a thin adapter, the passive-only constraint, the backend-neutral classification and output shape, and the encapsulation rule) under its own tag while AG08, AG11, and AG12 keep theirs, and any later described-system change would need a further amendment spec, a text revision preserving the system, or a correction commit for a defective implementation.
