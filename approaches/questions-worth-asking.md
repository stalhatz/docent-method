---
modified_date: 2026-10-02
---

# Questions Worth Asking

## Principle

**User sovereignty is over decisions, not over file writes.** The system already writes specs, plans, and tests without stopping to ask, so writing a document in a managed project is the same kind of act and is **not** gated on confirmation. What is never written without confirmation is a **decision** — and a record the system produces by doing its ordinary work is not a decision. There is no standing pre-authorization to record, because none is needed: the system's normal behaviour is simply to write the document.

**The system never asks the user about its own implementation.** The distinction that carries it is ownership. The user owns their **process**, and is asked about the process — "do you want a project plan?" is a question a project owner can answer, because they chose this process and know what it is for. The system owns its **implementation**, and does not put that to the user — "do you want testing in a separate agent?", "how wide should this permission be?" are questions the user has no way to answer, which expose internal architecture as a preference and read as bad design. **An unanswerable question is answered by the system, not posed to the user.**

**The consequence for scope is that the system is opinionated about implementation, while the user chooses the process and the documentation depth.** Shipping prompts means exactly that: the arrangement is the system's to settle. The corollary that makes the ruling actionable is that **a question the recipient cannot act on is worse than no question**, so the default is to decide internally and proceed.

**This narrows VISION's user-sovereignty principle rather than contradicting it.** Sovereignty is untouched — every recorded decision still originates from the user, interactively and never through automated inference (VISION principle 1). What this theme adds is a test for *which kind of question is worth asking*, so that a principle protecting the user's authority is not spent on questions the user could not have answered anyway.

### Why (rationale)

**A decision and a file write are different acts, and only one of them is the user's.** The user is the authority on what gets built and why; they are not the authority on whether the system happens to record that in a document. Gating the write inserts an interruption at a point where the system's ordinary behaviour is already to act, and it taxes the user with a question whose answer changes nothing about the work.

**An unanswerable question is worse than no question, in both directions.** A Yes ratifies an arrangement the user has no basis to judge; a No removes something without saying what was removed or why. Either answer makes the system worse than silence, and both leave the decision where it belonged — with the system. It also reads as bad design: a system that asks its own user to settle its internals is a system that has not decided them.

**The false scruple is the specific failure this theme records, and it was corrected rather than accepted.** An earlier draft of the tester-role spec framed a routine document write as needing standing pre-authorization. The user rejected it as a false scruple — an interruption inserted where the system's normal behaviour is to write the document. The clause above is the corrected reading, and the theme exists because the correction is worth keeping: read too strictly, "nothing is written without explicit confirmation" becomes a duty to ask about acts nobody needs to be asked about.

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs which questions the system puts to the user, in every role, in every runtime variant, in every managed project, independent of any particular spec.

It governs **the test for whether a question is asked at all** — process questions are asked, implementation questions are answered internally. It does not govern **what the user is asked to decide when a question is proper**, which is VISION principle 1 and the verdict routing in [spec-semantics](spec-semantics.md), nor **how often an adopted layer is offered**, which is the discovery-moment machinery; and it does not weaken *use what you need* (VISION principle 7), since whether to adopt a process at all remains the user's own call.

## Objectives

- Keep sovereignty pointed at decisions: a document the system writes by doing its work is never gated on confirmation, and no standing pre-authorization is manufactured to permit it.
- Keep implementation questions internal: the system decides how it is built, including its role decomposition and its permission widths, and puts none of that to the user.
- Keep process questions real: what the user is asked is limited to what they can act on, so every question put to them has an answer they are positioned to give.
- Default to deciding and proceeding wherever a question would be unanswerable, rather than to asking one anyway.
- Say which questions are worth asking, without narrowing or extending what the user is asked to decide.

## Hypotheses

- Routing confirmations to decisions alone keeps the user's attention on the only moments where their answer changes the work, and leaves the rest of the exchange free of interruptions whose outcome is predetermined.
- Questions the recipient can act on are exactly the questions about process, because process is what they chose and what they know the purpose of; implementation is what the system knows and the user does not.
- An implementation question posed to the user is worse than silence, because either answer degrades the arrangement while appearing to exercise authority — and the appearance is what makes it read as bad design.
- Deciding internally by default is safe under a sovereignty principle because the sovereignty principle was never about implementation: it protects the user's decisions, not the system's.
- Keeping the test to one discriminator — who owns the thing being asked about — avoids the rule needing an enumeration of question kinds that the next unlisted kind would escape.

## Evidence

- **Founding decision of this theme — the user's rulings of 2026-10-02**, made during the tester-role work: user sovereignty is over decisions, not over file writes, so writing a document in a managed project is not gated on confirmation and no standing pre-authorization is needed; the system never asks the user about its own implementation, so there is no question about whether a role exists as a separate agent and none about how wide a permission should be; the user is the owner of their process and is asked about the process, while the system answers for its own workings; and a question the recipient cannot act on is worse than no question, so the default is to decide internally and proceed.
- **The correction this theme carries, recorded as evidence only.** An earlier draft of the tester-role spec framed the routine document write as requiring standing pre-authorization, and the user rejected that framing as a false scruple. This theme's first clause is the corrected reading, kept so the rejected framing is not reintroduced by a later strict reading of VISION principle 1.
- **Instance, recorded as evidence only.** The tester-role spec (AG03) applies both rulings in its own surface: the recording of a discovered test invocation is written without asking, the tester is never given a question to relay, and the role's existence and permission width are settled internally. It is a draft rather than a landed spec.
