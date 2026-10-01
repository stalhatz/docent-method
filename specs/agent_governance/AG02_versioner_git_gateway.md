---
code: AG02
size: medium
maturity: 4
modified_date: 2026-10-01
approaches: [spec-semantics, runtime-idiom-parity, meta-managed-separation]
---

# The versioner as the single git gateway

## Introduction

_One sentence:_ the versioning role becomes the single gateway for every git mutation — branch lifecycle and index/worktree operations included — so that no agent can write to the repository outside it.

A repository has two kinds of change to its history. Recording a piece of work as a commit is one; moving that history around — opening a line of work, staging what will be recorded, renaming a file in the index, discarding what is on disk — is the other. The project has already decided that the first kind belongs to the versioning role alone: it is the single commit path, there is no fallback route, and the freeze (implementation marker plus tag) is bound to the commit it makes. The second kind is still unrestricted, because each agent that needs it holds a blanket git grant. That asymmetry is the gap this spec closes, and the Permission content review (AG01) is its first half: AG01 removes the operations already reserved for the versioning role (commit, rebase, merge, tag, and remote transport) and defers the rest here, listed by name so nothing is left as a silent grant.

The deferral is deliberate, not a drop. The branch half cannot be stripped before a route exists: the orchestrator's spec-workflow entry beat opens a `spec/<CODE>` branch, and the unattended session's run parent pre-creates one branch per spec. Neither has a way to ask the versioning role to open a branch today, because the role's contract knows only staging, branch-commit, and landing. Until it knows how to open a branch, a strip would remove a workflow's ability to run at all — the hazard this spec is atomic against.

## Current state

_Deliberately thin: this is a stub. Only what a reader needs to judge whether to elaborate._

The boundary is decided in three classes (user-confirmed, recorded here so it is not re-litigated). Every git write operation — commit, rebase, merge, tag, cherry-pick, revert, apply, update-ref — plus remote transport (push, pull, fetch) belong to the versioning role alone; AG01 strips them from every other role. That class is closed by definition, not by enumeration: a verb that creates, moves, or rewrites a commit or a reference is in it, and a verb that is not obviously read-only inspection is not inspection. Branch lifecycle and index/worktree operations belong to the versioning role too, but only once a route exists; this spec owns that route and that strip. Read-only git inspection — status, log, diff, show, rev-parse, `branch --list` — stays with every role, never restricted.

Against that decision:

- Branch lifecycle (`git branch`, `git checkout`, `git switch`) is held by blanket `git *` grants in both variants' orchestrator and by the run parent in the unattended session.
- Index and worktree operations (`git add`, `git rm`, `git mv`, `git clean`, `git reset`, `git restore`, `git stash`) ride the same blanket grants. The versioning role's own staging rule (`git add -A` when nothing is staged) is the one legitimate index user today.
- The versioning role's contract (Versionner Commit Contract (VS01); Spec Branch Landing (VS02)) has no branch-creation operation; the opencode and pi versioner prompts are frozen and unchanged by AG01.
- Two beats of the session procedure — the parked mark and the accepted landing — describe work without naming the acting role. Once AG01's strip leaves the parent unable to commit, AG01 names the versioning role in both, so the parent's residual git duties are branch/index only.
- **A write rule that read as a rule and was not one.** The builder's block listed its commit denial *before* the wildcard allow. Under opencode's last-match-wins bash matching the wildcard overrode it, so the denial was inert and the builder could commit while its own block appeared to forbid it. The ordering defect is pre-existing, not introduced by AG01, and AG01 fixed it by placing the deny entries after the wildcard; a last-match-wins order guard now covers every shipped opencode block. It is recorded here as evidence for this spec's thesis: the repository's write path is governed by a single role, and a silently inert rule shows that governance was weaker than it looked — a boundary this spec must be able to *detect*, not merely declare.

## Target state

_To be elaborated. Sketch:_ every role but the versioning role is refused the whole branch-lifecycle and index/worktree set, read-only git inspection stays with every role, and the three contracts that today let a non-versioner role open a branch or stage a change are re-shaped to call the versioning role instead. The route lands first; the strip lands with it or not at all.

## Open questions

1. **The deferred set's completeness.** The versioner-only class and the inspection class are both closed (by enumeration and by definition respectively). What remains is the deferred class: is `git branch / checkout / switch / add / rm / mv / clean / reset / restore / stash` the final list, and where do the operations that are neither obviously read-only nor plainly writes land — `git worktree`, `git format-patch`, `git gc`, `git config`? Note that `git stash` creates commit objects and `git worktree add` creates references, so the definitional test in AG01 would place both in the versioner-only class; this spec should decide whether that is intended, or whether they stay deferred with their route.
2. **The branch-creation operation on the versioning role.** Given the role already owns branch-commit mode, what does "open a line of work" look like on it — a new named operation alongside branch-commit and landing, an extension of branch-commit mode, or a parameter on the landing beat? It must cover the orchestrator's `spec/<CODE>` entry beat and the session parent's `ns/…` pre-creation, which are two different naming grammars.
3. **The three contracts that must change before any strip lands.** (a) the orchestrator's spec-workflow entry beat (opencode + pi), which today opens the branch itself; (b) the versioning role's prompt contract (opencode + pi), which gains the branch operation; (c) the shared non-interactive-session skill's branch pre-creation and parent checkout steps. Are there others — e.g. the versionner's selective-landing routing ("route coherent strays to their own branch")? Each must be re-shaped to call the gateway *before* the matching strip lands.
4. **One landing or staged.** Does the deferred set ship as a single change (route + strip together for the whole set), or staged — e.g. branch lifecycle first (it has a clear consumer and an existing naming grammar), then index, then worktree state? Staging lowers blast radius; a single landing keeps the boundary honest as one concept.
5. **The interaction with the session child.** The child already holds an explicit branch-commit grant and a deny list covering the parent-owned branch/merge commands. Does the child stay an explicit carve-out (it commits through the versioning role's branch-commit mode), or does the gateway absorb the child's commit too? The NS01 frozen pin argues for the carve-out.
6. **Roadmap placement.** No roadmap hosts this spec or AG01. Consistent with the un-roadmapped precedent of SO02/SO03, none is invented here — but a roadmap could host this pair if the user wants one.

## Related specs

### Depends upon (if applicable)
- [AG01_permission_content_review](AG01_permission_content_review.md) — Permission content review (AG01) strips the already-reserved history-writing set and lists this spec as owner of the deferred branch-lifecycle and index/worktree half. This spec lands after it; its strip and its route are atomic.

### Enables (if applicable)
None.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

_None yet — stub._
