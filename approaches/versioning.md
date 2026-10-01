---
modified_date: 2026-10-01
---

# Versioning

## Principle

**The repository's write path has one owner.** Every git operation that creates, moves, or rewrites a commit or a reference belongs to the versioning role alone. The class is **defined, not enumerated**: a command that creates, moves, or rewrites a commit or a reference is in it, and a command that is not obviously read-only inspection is not inspection. An enumeration documents the class; it never bounds it — so the next verb nobody remembered still has a home in the definition, instead of needing a fresh ruling.

**Inspection is not writing.** Read-only inspection — repository status, history, diffs, a file's contents at a past state, the identity of the current revision, branch listings — stays with every role and is never restricted. Every role's ordinary work begins by looking at the repository, and an inspection grant cannot damage the record it inspects.

**The class is stated with its exception, in the same breath.** The unattended-session child keeps its commit grant, because an unattended run has no user to route a commit through, and the child commits in the versioning role's own branch-commit mode. That is a ruling rather than a lapse — and a statement of the class that omits it is false against the child's own rules. So every statement of the class carries the exception with it.

**A rule that reads as a rule but enforces nothing is worse than no rule**, because it buys false confidence in precisely the governance the project asserts. Where a rule set's correctness depends on the *order* of its entries — because the matcher resolves by last match — order is part of the rule, and a set in that condition needs a mechanical guard that detects the ordering rather than trusting it. A guard is worth believing only once it has been seen to fail on the defect it exists to catch.

**Enforcement claims are verified against the live matcher, never inferred from reading the block.** A rule set is read as text by one reader and executed by another; only the second decides what is refused, and the two disagree exactly where a rule is silently overridden.

### Why (rationale)

**One owner, because a write path reachable from several roles is not one job.** The separation-of-roles working rule gives each agent a single job, and the versioning role's is the repository's history. Committing is the smallest case of a larger class: a rebase, a merge, a tag, and a direct reference move all rewrite or relocate the same record, and an agent reaching history by any of them has passed the same chokepoint the single-commit-path ruling existed to close. Ruling on the enumerated verb rather than on the class leaves the boundary porous at the first verb nobody thought of — and that is not hypothetical: the enumeration written from this class's first draft omitted four verbs the class plainly covered.

**The class is stated where it can be decided, because adherence is not a reliable mechanism.** The observed reason this boundary is enforced rather than advised is empirical: a model with weak adherence to the rules has repeatedly committed without routing through the versioning role. That history is the argument for expressing the boundary where it is mechanically decidable — a role's own permission surface — rather than in prompt wording, which is precisely what a weakly-adhering agent does not follow. A boundary enforced by the agent's own discipline is a boundary measured in the frequency it is ignored.

**Inspection is free of the strip, so the refusals that do matter stay credible.** An inspection grant cannot alter history, so restricting it would tax every role's ordinary first step to protect the record from nothing. Keeping the two classes visibly distinct is also what makes the narrowing legible: a reader can see that a role's git access was cut to what its duties need, rather than trimmed for reasons no one can reconstruct.

**The exception is stated because an unstated one is a contradiction.** The child genuinely must commit during an unattended run; that is the sanctioned route, not an oversight. But a class stated without it is contradicted by the child's own rule set the moment anyone reads both, and a principle that is false where it applies gets argued away at the first real conflict. Narrowing the claim to match what was actually ruled is not a weakening of it — it is what lets the claim survive contact with the documents implementing it.

**An inert rule is the worst outcome in this surface, because it is not merely absent — it is affirmatively misleading.** A denial written in a block that reads as refusing, and that enforces nothing, leaves a maintainer auditing the block to conclude the role is covered. The defect is silent, it can predate the work that would have caught it, and it is invisible to every check that asserts the presence of a string rather than the behaviour of a matcher. Two consequences follow. Where correctness depends on entry order, the order belongs to the specification and deserves a mechanical check. And a check never observed failing on the real defect is an assumption wearing a check's clothes, so the defect is restored once to confirm the guard goes red.

**The guard detects; it does not block.** A check that fails on a bad ordering is a verification, not a gate: it is fixed rather than overridden, and it never refuses a write at run time. That keeps the boundary inside the standing *directives over gates* rule, and it draws the same line the versioning contract already draws between a directive that must be reached and a block that is not.

**Verification belongs to the matcher, not to the reader.** A permission block is prose-shaped: it can be read as a specification of behaviour, and it is in fact only a set of entries handed to a resolver with its own precedence rule. Every question of the form *is this refused?* is therefore a question about the resolver, and answering it by reading the entries answers a different question. Where a live probe disagrees with a reading, the probe is the truth — as it was for a boundary one matcher's pattern syntax cannot express at all, which no amount of reading would have revealed.

### Scope

A **horizontal principle**: it governs who may write the repository's history — in every role, in every runtime variant, in every project worked through the shipped prompts, independent of any particular spec.

It governs **ownership of the write path**. It does not govern **how a write is performed**: whether a state-mutating operation is applied atomically is the [Atomic State Changes](atomic-state-changes.md) theme, a different question — a single unauthorized commit is perfectly atomic and is still the failure this principle exists to prevent. It does not restate the versioning role's own contract, which is frozen in the specifications and linked rather than reproduced; what this theme adds is the widening from *committing alone* to the whole history-writing class, together with the exception and the enforcement duty. It does not govern **which matcher enforces a boundary or what pattern shape expresses it** — that is per-variant detail under [Runtime Idiom Parity](runtime-idiom-parity.md), where one grant is expressed in each runtime's native idiom and the two idioms do not reach identically.

The boundary's still-deferred half is not carried here. Whether branch lifecycle and index/worktree mutation also belong to the versioning role is settled in principle but deferred in implementation until a route exists to reach them, and a refusal must never land before the route that replaces it.

## Objectives

- Keep one owner for the write path: every operation that creates, moves, or rewrites a commit or a reference belongs to the versioning role alone.
- Close the class by definition rather than by list, so an unlisted verb is classified by the definition instead of by whether someone remembered to write it down.
- Leave read-only inspection unrestricted, in every role.
- State the class together with its one exception everywhere the class is stated, so no statement of it is false where it applies.
- Express the boundary where it is mechanically decidable — a role's own permission surface — rather than in prompt wording whose enforcement depends on the agent's adherence.
- Treat rule order as part of the rule wherever the matcher resolves by last match, and back that with a mechanical guard rather than with review.
- Verify every enforcement claim against the live matcher, and watch a new guard go red on the defect it exists to catch before trusting it.

## Hypotheses

- A definitional boundary gives every future verb a home without a new round trip to the user, whereas an enumerated one leaks at the first omission — as four verbs did when this class was first written down.
- The class is decidable per role without argument: an auditor can take the git verbs a role can reach and sort each into writing or inspection by the definition alone.
- Inspection grants cost nothing to keep, so reserving them costs every role nothing and keeps the refusals that do matter credible.
- Stating the exception alongside the class is what makes the class usable everywhere it is cited; omitting it makes each citation false against the one role where it is excepted.
- Ordering defects are precisely the failures that presence-asserting checks cannot see, so a check that walks the entries is the only kind that can catch them — and one proven by restoring the defect is the only version of it worth believing.
- Probing the live matcher settles enforcement questions that reading the entries cannot, because entry order and the resolver's precedence rule can disagree with no visible symptom.

## Evidence

- **Founding decision of this theme — the user's rulings of 2026-10-01**, across the permission-content audit that produced them:
  > "Rebase and all git write/editing should go through the versioner."
  > "There have been numerous times when a low-adherence-to-rules model has committed without going through the versioner."

  The class was then bounded by a split the user confirmed, and corrected when four verbs were found sitting inside the principle but outside its first enumeration: `cherry-pick` and `revert` create commits, `apply` materialises one, and `update-ref` moves a reference directly — the most privileged of the four, since it can point any reference anywhere without touching a commit at all, which places it on the same footing as `commit` rather than beside it.

- **The commit-path ruling this theme widens** is frozen in the versioner commit contract (VS01) and the spec branch-landing contract (VS02): the versioning role is the single commit path and there is no fallback route. Both stay untouched and are linked, not restated; the widening from committing alone to the whole history-writing class is what this theme contributes.

- **The audit that produced the ruling** (AG01, permission content review) states the same class, its single exception, and the definitional test in its own decision record, and leaves open where the generalization is to be recorded. **The gateway stub that owns the deferred half** (AG02, the versioner as the single git gateway) carries the same boundary and records the finding below as evidence for its own thesis.

- **An inert deny, found by probing the live matcher** (AG01). The shipped builder permission block listed its commit denial *before* the wildcard allow. The matcher resolves by last match, so the wildcard won: the denial was inert, the builder could commit, and the block read as though it could not. Pre-existing, not introduced by the audit — and found on the one role whose commit denial was already written and already ineffective. Fixed by ordering alone: the entry's text stayed byte-identical and unquoted, only its position changed. That is what makes the order part of the rule rather than an incidental detail — the same string in the old position is a no-op.

- **The guard, and the proof that it has teeth** (AG01). The existing fixture checks assert the *presence* of the denial string, not its position, so a reordering would leave them green — the defect is invisible to every check already in place. A last-match-wins order check was therefore added: it walks every shipped permission block, finds the last wildcard allow, and fails if a class denial sits before it. It was shown to work by restoring the inert ordering and watching all eleven verbs go red. The second runtime's resolver tests denial first, so order does not affect enforcement on that surface and the guard is not needed there.

- **A case where reading the rule would have given the wrong answer** (AG01, cross-fed to the extension-hardening spec CQ03). One runtime's bash patterns are regular expressions anchored at the command's start, where a trailing wildcard compiles to an *optional* group; because the match is anchored only at the start, its empty branch always matches, so any command merely beginning with a granted name also passes. A required command-word boundary is inexpressible in that matcher, whatever the pattern's spelling. The consequence — a look-alike command name is not refused on that surface — was established by probing the running matcher, not by reading the pattern, and is carried as a known gap rather than papered over. It is the same failure of reading-a-rule-set that the ordering defect is, one level deeper: there the entries were overridden, here the syntax itself could not say what was meant.
