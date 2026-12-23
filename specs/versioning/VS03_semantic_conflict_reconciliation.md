---
code: VS03
size: medium
maturity: 2
modified_date: 2026-12-23
approaches: [spec-semantics, versioning, escalation-and-delegation, runtime-idiom-parity, opt-in-skills, meta-managed-separation]
---

# Semantic conflict reconciliation by document-owning subagents

## Introduction

When two diverging lines of work edit the same living document, landing today only detects the conflict and hands the user two orders to choose from; this spec proposes that the document's owning subagent reads both sides and produces one unified document that preserves both intents, so parallel work can land without the user manually merging document semantics.

Roadmap: none demands it yet — un-roadmapped at creation; the document-coherence roadmap (`roadmaps/RM02_document_coherence.md`) is the nearest thematic home if adopted.

## Current state

Spec Branch Landing (VS02) owns the landing path: when the shared branch has moved since a spec branch was cut, the versioning role surfaces the conflict and never forces a merge, offering two orders — incorporate the landed commit into the spec branch then land, or land then resolve. The versioning role owns git operations and commits (VS01, AG02); no subagent participates in deciding what two diverging edits to the same document mean. Conflict-surfacing-to-the-user is an established principle (AP01, DC02): conflicts are surfaced with sign-off and never silently resolved. This pitch targets the gap between those positions: surfacing stays as the fallback, while semantic unification by the owning agent replaces manual merging as the normal path.

## Open questions

The first group decides the spec's shape and needs an answer before planning:

1. **When does reconciliation run?** At landing conflict detection, as a pre-step to the two orders (the user still picks the order), or replacing them entirely? *(needs an answer)*
2. **Does the user review the unified document before it commits?** This settles the tension with AP01/DC02's surface-with-sign-off principle: is reconciliation a proposal the user signs off, or an automatic resolution reported afterwards? *(needs an answer)*
3. **How are the diffs handed to the owning subagent?** Conflicted files only, or each side's diff against the merge base (plus the merge base itself)? *(needs an answer)*
4. **What is the fallback when semantic unification fails or the intents genuinely contradict?** Presumably today's surfacing path with the two orders; confirm it stays unchanged. *(needs an answer)*
5. **Which documents and owners are in scope?** The pitch names specs (`spec`), roadmaps (`roadmap`), PROJECT_PLAN.md (`projectplanner`), approaches theme documents (`approach`); is the list closed, and what happens for a document with no owning subagent? *(needs an answer)*
6. **Does it apply outside landing?** e.g. rebasing a spec branch, two parallel spec branches before landing, or non-interactive sessions.
7. **Parity:** which shipped prompt trees carry the workflow (`opencode_v2/`, `pi/prompts/`), and does it live in prompts or a shared skill?
8. **Handoff mechanics:** how does the git-owning versionner hand semantic resolution to the subagent and back without splitting the write path? Per [versioning](../../approaches/versioning.md) the versionner alone writes history; the subagent must never commit.

## Related specs

- [VS02_spec_branch_landing](../versioning/VS02_spec_branch_landing.md) — owns the landing path and its conflict-surfacing clause; this spec would extend or amend that path (exact relationship open).
- [VS01_versionner_commit_contract](../versioning/VS01_versionner_commit_contract.md) and [AG02_versioner_git_gateway](../agent_governance/AG02_versioner_git_gateway.md) — the versionner's ownership of commits and git operations that the handoff must preserve.
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) and [DC02_coherence_duties_and_bounding](../document_coherence/DC02_coherence_duties_and_bounding.md) — the conflict-surface-not-silence principle this pitch must reconcile with.
- [DC03_coherence_subagent](../document_coherence/DC03_coherence_subagent.md) — read-only detector, never resolver; distinct from this pitch's resolving document owners.
- [SO06_implemented_spec_freeze](../spec_organization/SO06_implemented_spec_freeze.md) — if a reconciled document is an implemented spec, the text/described-system line governs what a unified document may do.

## Technical details

- **Code and location.** `specs/versioning/VS03_semantic_conflict_reconciliation.md`, code `VS03` — next free identifier in `specs/versioning/` after VS01 and VS02 in the visible corpus. The sibling pitch in flight (landing-time refresh of roadmaps/project plan) may claim a nearby code in the same category; recheck both drafts at landing and renumber the later one if needed.
- **Category rationale.** The subject is the landing path and the versionner's conflict step, established in `specs/versioning/` by VS01 and VS02.
