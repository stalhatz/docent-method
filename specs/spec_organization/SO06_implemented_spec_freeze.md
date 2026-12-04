---
code: SO06
size: medium
maturity: 10
modified_date: 2026-12-04
approaches: [spec-semantics, runtime-idiom-parity, meta-managed-separation, questions-worth-asking]
implemented_git_tag: specs/spec_organization/SO06_implemented_spec_freeze.md/implemented
---

# Implemented-spec freeze: described system vs text

## Introduction

A project's documents are its memory, and a finished piece of work asks that memory to do two jobs at once. It must fix what was agreed and built, so that later work cannot silently rebuild the same thing differently; and it must stay readable, so that a person or an agent meeting it later can understand why it exists and what it does. These jobs pull in opposite directions. If the freeze is applied to the document's words, the record is stable but its usability decays: its vocabulary ages out of the current bar, its structure stops matching how later readers think, and false statements stay because nobody is allowed to touch the text. If the words are freely rewritten with no line between wording and system, usability is preserved but the record is lost: a later implementer may read a changed contract and build something different from what was actually accepted. The line that resolves the tension is between the system a spec describes and the text that describes it.

This serves the people and agents who read implemented specs as context and history, and the users who decide whether a request for change is a correction or a new feature. What is at stake is trust in the record: a reader must be able to tell what is protected, and a later implementer must be able to tell what must not move. The governing horizontal theme is [Spec Semantics](../../approaches/spec-semantics.md); this spec supplies the freeze boundary that theme previously left implicit.

Project-locally, the ambiguity is written into the shipped guidance. The drafting prompt calls an implemented spec "immutable" and says "the implemented spec cannot be altered", while the same passage also allows it to be revised to reflect what was implemented. The coherence documents protect its "content"; the vision says checks stop at "frozen documents" but never defines what is frozen; the vocabulary record repeats that an implemented spec's "content" is frozen. A reader cannot tell whether the locked thing is the text or the system, so both failure modes are live: agents refuse to improve the text, and agents "clean up" text in ways that may change what a later implementer builds.

This spec draws the line. An implemented spec freezes the **described system** — its scope, behaviour, constraints, and observable surface — not its text. The text may be revised at any time while it still describes the same system. A change to the described system needs a new **amendment spec** with its own code, which cites the implemented spec; the original stays as the record. When the description is right but the implementation is defective, incomplete, or has regressed, the fix is a **correction commit** — an implementation fix that does not change the described system — and the implementation tag moves to the commit that actually implements it. When an implemented spec contains a false statement about what was implemented and no successor corrects it, the original statement stays for the record with a **parenthetical correction** beside it naming the actual behaviour, rather than being silently rewritten. The spec changes the shipped guidance and the living documents that describe the freeze; it does not rewrite older implemented specs, and it adds no new artifact or gate.

## Current state

The drafting prompt's core philosophy treats implementation as a change of kind. Once the implementation marker is added, the spec "becomes both (a) a historic artifact (b) an invariable (a truth state) of the project. In this sense, it becomes immutable for new feature additions (its scope is locked)." The next sentence then says it "can be revised to ... reflect the state of what was implemented in case it contained erroneous information" and to "correct erroneous assertions or hypotheses that make it inconsistent with other specs or documents". The result is a contradiction on the page: the spec is called immutable, then given two revision allowances. A reader cannot tell whether "its scope is locked" means the system or the words, and the allowances read as narrow exceptions to an otherwise untouchable text.

The routing line under "Working with existing specs" removes the remaining doubt in the wrong direction. When a new idea overlaps with an implemented spec and the user wants changed behaviour, the agent is told to explain that a new spec is needed because "the implemented spec cannot be altered". That sentence reads as text immutability. It gives the same blunt answer to a request to fix a typo and a request to change an accepted behaviour, and it says nothing about how the new spec should cite the original or what happens to the original's record.

The coherence documents use the same ambiguous noun. The roadmap's frozen-document assumption says the cut protects an implemented spec's "CONTENT" and that frontmatter metadata is exempt; the duties spec says an implemented document's "content is never rewritten" to satisfy a living document. Because frontmatter is part of the text, the metadata exemption suggests that the text is exactly what is protected. The vision's principle 3 says coherence checks stop at "frozen documents (e.g. implemented specs)" without defining what is frozen, so the only definitions in circulation are the ambiguous ones in the prompt, the roadmap, and the duties spec. The vocabulary record then defines a frozen document as one whose "content is frozen", and the vocabulary spec has to invent a "narrow vocabulary-only exception" to allow agreed-name substitution in implemented specs. The need for an exception is itself evidence of the wrong reading: under the correct line, a wording substitution that leaves the described system unchanged is an ordinary text revision, not an exception.

The practical behaviour follows. Cosmetic and readability drift persists because agents treat implemented specs as untouchable. False statements about what was implemented stay in place, or are silently rewritten under the "reflect the state of what was implemented" allowance, so the record no longer shows what was claimed. Developers create new specs for wording changes, or avoid correcting text, because the prompt says the implemented spec cannot be altered. When someone does rewrite an implemented spec, there is no stated test for whether the described system changed, so a later implementer may build something different. The machinery that could support the distinction already exists — the implementation tag sits on the implementing commit, the maturity score is frozen, and the modification date is currency metadata — but no rule connects them to the text/system line.

Older implemented specs carry the old wording and the old assumptions. Spec Readability Prompt Imposition (SO03) calls Spec-Semantics Prompt Imposition (SO02) "implemented and immutable". Project Vocabulary File (DC06) reasons from a "managed-spec immutability rule" and a vocabulary-only exception. Agentic-by-Default Deployment (CQ06) calls the rule "content-versus-metadata" and leaves implemented specs as frozen history. Spec Branch Landing (VS02) records that it declined to correct a frozen spec's stale claim. These are history, not the target of this spec; the future pruning skill, planned as SO07, will apply the new text rule to them. This spec corrects only the living surfaces it enumerates.

## Target state

### The rule

An implemented spec freezes the described system, not the text. The described system is the scope, behaviour, constraints, and observable surface the spec describes — what a later implementer would need to preserve, and what an observer should see the built system do according to the description. The text is everything that carries that description: wording, structure, section order, terminology, citations, formatting, and factual presentation.

A **text revision** may be made at any time. It may change wording, reorganize sections, modernize terminology, correct citations and links, reformat, or improve the factual presentation, provided the revision still describes the same system. A text revision does not move the implementation tag, does not change the maturity score, and does not require a new spec. It is an ordinary document write, not a decision: because it changes no described system and records no new choice, it is not gated on a separate confirmation, and the system may make it as part of its ordinary work. That follows the Questions Worth Asking theme; the rule removes the prohibition, not the system's ordinary write discipline.

A **described-system change** requires a new **amendment spec** with its own code. The amendment spec cites the implemented spec under `## Supersedes` when the original no longer stands as the current truth, and the original gains `superseded: true` and cites the amendment under `## Superseded by`. Where the original remains in force and the amendment only adds to or qualifies it, the amendment cites the original under `## Extends`. In both cases the original stays as the record of what was built, and its text may still be revised for readability. The amendment gets its own implementation tag on the commit that implements it; the original's tag stays on the commit that implemented the original described system.

A **correction commit** is the third case. When the described system is unchanged but the current commit does not properly implement it — it is defective, incomplete, or has regressed — the fix is a correction commit that more correctly implements the same described system. This applies to any defective, incomplete, or regressed implementation of an unchanged described system, not only a substantial re-implementation. It is not a text revision and not an amendment spec: the spec's text and described system stay, and the implementation tag moves to the commit that actually implements the described system. It is a correction of the record, not a change to what the record describes.

The test has three outcomes. If the revision leaves the described system intact and only changes how it is expressed, it is a text revision. If it changes what the description requires a later implementer to build, or what an observer should see according to the description, it is a described-system change and needs an amendment spec. If the description is unchanged but the implementation is defective, incomplete, or has regressed, it is a correction commit: fix the implementation so it matches the description, and move the implementation tag to the correcting commit. A title or heading change is a text revision only when it still names the same system; a change that renames the system's role is a described-system change.

### The tag, date, and maturity

The implementation tag must point at the commit that actually implements the described system. Three cases follow from the rule:

| Change | Route | Tag |
|---|---|---|
| Text only | Text revision | Stays on the implementing commit |
| Described system changes | Amendment spec with its own code | Original tag stays; the amendment gets its own tag |
| Described system unchanged, but the current commit does not properly implement it — defective, incomplete, or regressed | Correction commit that more correctly implements the same described system | Moves silently to the correction commit; no amendment spec, no separate user question |

**Text revision.** The tag stays on the implementing commit; a later text edit does not move it, recreate it, or point it at the text-edited commit. The frontmatter marker keeps the same value; the tag and the marker continue to name each other bidirectionally. The modification date updates on a text edit, because it records when the file was last touched; the implementation tag records what was implemented, not when the text was last improved. The maturity score stays frozen at its implementation value, following Spec Maturity Score (SO04); a text edit neither reopens selection nor rescoring. The code stays as identity; the approach themes and related-spec links remain the context connections and may be corrected or extended so the history remains useful.

**Amendment spec.** When the described system changes, the original's tag stays on the commit that implemented the original described system, and the amendment gets its own tag on the commit that implements the amended described system. The original may gain `superseded: true` and cite the amendment under `## Superseded by`; the amendment cites the original under `## Supersedes` or `## Extends`. The original's text may still be revised for readability.

**Correction commit.** When the described system is unchanged but the implementation is defective, incomplete, or has regressed — any such defect, not only a substantial re-implementation — the tag moves to the correction commit that actually implements the described system. The move is silent in the narrow sense that no separate user confirmation is asked; it is not hidden, because the commit message records that the tag moved and why. The versionner performs the move through its normal correction mechanics: `git tag -f` on the correction landing commit, with the frontmatter marker kept in sync. If the correction is made on a branch, the tag moves on the squash landing commit, never on branch history. No amendment spec is written. The modification date and the maturity score are unchanged by the correction commit unless the spec text itself changes.

### False statements and other factual errors

If an implemented spec contains a false statement about what was implemented, and no amendment or superseding spec already corrects it, the original statement stays for the record and a parenthetical correction is added beside it naming the actual behaviour. The parenthetical may name the implementing commit or tag where that helps a later reader. The original claim is not silently rewritten, because the record must show what was claimed at implementation. The parenthetical is a text revision: it does not change the described system. If the user wants the actual behaviour to become the described system — the contract a later implementer must preserve — that is an amendment spec, not a parenthetical.

Other factual errors may be corrected directly: a wrong citation, a broken link, an outdated cross-reference, or a presentation detail that is not a claim about what was implemented. The distinction is between the record of what was claimed and the apparatus that points at it. A stale count of variants or documents presented as a current fact about what was implemented is a false statement about what was implemented and takes the parenthetical route; a citation that names the wrong file takes the direct route.

A correction commit and a parenthetical correction answer different questions, and both can apply. An **unmet target** is a spec whose published description is correct but whose implementation is defective, incomplete, or has regressed: the route is a correction commit, and no parenthetical is needed unless the text itself falsely states that the implementation is complete. A **false claim about what was implemented** is a text defect: the parenthetical correction is added first; if a later correction commit actually implements the claimed behaviour, the tag moves to that commit and the parenthetical remains as the record of the earlier claim and the gap. The parenthetical records the history; the tag records the commit that actually implements the described system.

### Why text changes are allowed

An implemented spec is context and history for later agents. Its metadata — code, approach themes, related-spec links, implementation tag, modification date — connects it to the project's history, and Git preserves the old wording. The text must be allowed to improve so that context stays useful: a later reader should not have to decode a retired vocabulary or a structure that no longer matches the readability bar. What must not move is the described system, because that is what a later commit would otherwise re-implement differently. The old wording remains recoverable from Git; the metadata connections preserve the trace; the system stays fixed.

### Surfaces to change

| Surface (role) | Change |
|---|---|
| Both spec-drafting prompt variants | Replace the freeze bullet and the "cannot be altered" routing line with the described-system/text rule, the amendment route, the correction-commit route, the tag/date/maturity semantics, and the falsehood rule. |
| Both versionner prompt variants | Re-scope the correction line from "substantially" to any defective, incomplete, or regressed implementation of an unchanged described system; keep the `git tag -f` mechanics and the marker sync. |
| The vision's "Spec semantics" working rule | Add one clause defining the freeze as the described system, the text as revisable, a described-system change as needing an amendment spec, and a correction commit as moving the tag for an implementation defect. Principle 3's "apart from frozen documents" stays as it is; the new clause supplies the definition it points at. |
| The spec-semantics theme | Add the described-system/text principle and its rationale, including the correction-commit case; update the objectives, hypotheses, and evidence. |
| The document-coherence roadmap | Replace "content" in the freeze sense with "described system"; keep the metadata exemption; update the derived rows and the AP01 sentence that says an implemented spec's content is frozen. |
| Coherence Duties and Bounding (DC02) | Replace the "content is never rewritten" cut with the described-system cut; state that the text may be revised; resolve its open question about a frozen side being factually wrong through the parenthetical rule and the correction-commit route. |
| The vocabulary record | Revise the "frozen document" row to define the frozen thing as the described system, with the text revisable, the amendment route stated, and the correction-commit route stated. |
| Relation Graph (DC01) stub's metadata note | Replace the old "content-vs-metadata" name with the described-system/text name; it is a living stub, not an implemented spec. |

The change is additive to the locked prompt-imposition specs. Spec-Semantics Prompt Imposition (SO02) fixed the template and the semantic taxonomy; Spec Readability Prompt Imposition (SO03) fixed the readability bar; Spec Maturity Score (SO04) fixed the maturity field and its freeze. None of them fixed the freeze bullet's wording. This spec adds the missing rule beside them and does not restate or contradict their limbs. It follows the current two-variant world: the orchestrated opencode tree and pi. Older specs that still say three variants are history, left to the future pruning skill.

Older implemented specs that use "content" or "frozen text" wording are not corrected here. They are left, text-only, for the future pruning skill planned as SO07. That skill will apply this rule to their text: revise wording where the described system is unchanged, and add parenthetical corrections where a false statement about what was implemented has no successor. This spec does not create SO07 and does not edit those specs.

What does not change is part of the target too: no new artifact, no new frontmatter field by default, no gate, no new harness, no rewriting of any implemented spec's described system, and no reopening of the maturity score. The amendment spec is an existing spec artifact; the correction commit is a normal commit; the parenthetical correction is a text edit; the rule is a directive in prompts and themes.

```mermaid
flowchart TD
    A["Change requested to an implemented spec"] --> B{"Does the description change — what a later implementer is required to build, or what an observer should see according to it?"}
    B -->|"Yes"| D["Amendment spec with its own code: the original tag stays; the amendment gets its own tag"]
    B -->|"No"| E{"Is the text itself the problem?"}
    E -->|"Yes"| C["Text revision: revise the words; the tag and maturity stay"]
    E -->|"No"| H["Correction commit: more correctly implement the same described system; the tag moves silently"]
    C --> F{"A false statement about what was implemented, with no successor correcting it?"}
    F -->|"Yes"| G["Keep the original sentence; add a parenthetical correction beside it"]
    F -->|"No"| I["Correct the citation, link, cross-reference, or presentation directly"]
```

## Observable surface

What a reader sees change:

- The shipped drafting guidance states, in one place, that an implemented spec freezes the system it describes — its scope, behaviour, constraints, and observable surface — and not its words. A reader with no project knowledge can tell what is protected.
- A developer who asks to change implemented behaviour is routed to a new amendment spec. The original stays as the record, is cited by the amendment under `## Supersedes` or `## Extends`, and keeps its implementation tag; the amendment gets its own tag.
- A developer who asks to fix wording, structure, terminology, a citation, or a broken link is told that this is a text revision and needs no amendment spec. The described system, the implementation tag, and the maturity score stay as they were.
- A developer who reports that the implementation does not match the spec's described system is routed to a correction commit, not an amendment spec. The implementation tag moves silently to the correction commit, the commit message records that the tag moved and why, and the spec text, described system, modification date, and maturity score stay unless the text itself changes.
- A false statement about what was implemented, with no amendment or superseding spec correcting it, is kept for the record with a parenthetical correction beside it naming the actual behaviour. The original claim is not silently rewritten. If a later correction commit actually implements the claimed behaviour, the tag moves to that commit and the parenthetical remains as the record of the earlier claim and the gap. Other factual errors are corrected directly.
- The vision, the spec-semantics theme, the coherence roadmap, Coherence Duties and Bounding (DC02), Relation Graph (DC01)'s metadata note, and the vocabulary record all describe the same distinction, so a reader gets one answer wherever they look.
- What does not happen: no text edit silently changes the described system; no text edit moves the implementation tag or unfreezes the maturity score; a correction commit moves the tag only to more correctly implement the same described system and never changes the described system; no new artifact, frontmatter field, or gate is introduced; no older implemented spec is rewritten by this change; and the retired third variant is not reintroduced. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise runs on real repository material, not invented examples. It has four exercised beats (text revision, falsehood handling, described-system change, correction commit), two cold reads (the baseline and the cross-surface check), and a mechanical check.

1. **Cold read of the ambiguity.** A reader with no project knowledge reads the current freeze bullet and the "cannot be altered" line from both spec-drafting prompt variants. The reader states what they believe is forbidden. The baseline is expected to be either "the text can never change" or "I cannot tell whether this means the text or the system"; either answer is the defect this spec removes.
2. **Text revision.** In a scratch copy, take a real implemented spec whose technical note calls another implemented spec "immutable" — Spec Readability Prompt Imposition (SO03)'s note. Redraft the sentence as a text revision that keeps the same described system: the other spec's system remains frozen, its text is revisable. Confirm the redraft changes no behaviour, input, output, error, constraint, or observable surface; the implementation tag stays on its original commit; the modification date updates; the maturity score stays as frozen. Then run the same request through the new prompt guidance and confirm the agent proposes a text revision rather than an amendment spec.
3. **Falsehood handling.** In a scratch copy, take a real implemented spec whose target state claims a variant count that no longer holds — Versionner Commit Contract (VS01)'s three-tree claim. Add a parenthetical correction beside the original sentence naming the actual variant set and, where useful, the landing commit or tag. Confirm the original sentence remains, the parenthetical sits beside it, the described system is unchanged, and the tag does not move. Then ask for the actual variant set to become the contract; confirm the route is an amendment spec, not a text edit. Finally confirm the interaction: if a later correction commit actually implements the claimed behaviour, the tag moves to that commit and the parenthetical remains as the record of the earlier claim and the gap.
4. **Described-system change.** Take a desired change to an implemented spec's described system — for example, making the maturity score rescorable after implementation, against Spec Maturity Score (SO04)'s freeze rule. Draft the amendment spec header with its own code and a citation of the original under `## Supersedes`. Confirm the original gains `superseded: true` and cites the amendment under `## Superseded by`; the original's tag stays on its implementing commit; the amendment gets its own tag on its landing commit. Confirm no text-only edit could produce this outcome under the new guidance.
5. **Correction commit.** If a live defect exists at HEAD, use that spec; otherwise use a scratch copy of a real implemented spec with a deliberately introduced implementation defect, or the toy fixture. The exercise must not invent a repository-wide failure. Take the chosen spec whose current commit does not properly implement its described system — defective, incomplete, or regressed. Correct the implementation on the normal landing path; if the correction is made on a branch, land it by squash so the tag moves on the squash landing commit, never on branch history. Move the implementation tag with `git tag -f` on the correction landing commit and keep the frontmatter marker in sync. Confirm the spec text and described system stay; the tag now points at the correction commit; no amendment spec is written; no separate user question is asked; the commit message records that the tag moved and why; and the modification date and maturity score are unchanged because the text did not change. Then run the contrast: a described-system change still leaves the original tag and gives the amendment its own tag.
6. **Cross-surface read.** Read the redrafted freeze guidance in both prompt variants and the living-document surfaces side by side. A cold reader states the rule in one sentence and points to the amendment and correction routes. The answer must be the same at every surface; a surface that still says "content" or "immutable" in the freeze sense is a miss.
7. **Mechanical check.** Grep both prompt variants for the agreed marker phrases and for the absence of the old phrases; grep the living-document surfaces for the marker. The grep is necessary and insufficient: it cannot judge whether the distinction is clear. Run the Frozen-Fixture QA (CQ05) harness because the prompts are shipped; its maturity prompt assertions and cross-variant identical-outcome checks must stay green, and any legitimately flipped golden is extended under the harness's existing bounded-extension mechanism, never weakened.

The human judge reads the before-and-after prompt text and the worked cases and rules whether the line is unambiguous: a text edit is clearly allowed, a described-system change clearly needs an amendment, a defective implementation clearly routes to a correction commit, and a false statement is clearly handled parenthetically without silently rewriting the record. QA artifacts may be reused at gates but are not automatic testing.

## Resolved decisions

None remain open. The rulings of 2026-10-22 are recorded here and in Target state:

- **VISION clause.** The clause quoted under Technical details is accepted as written, including the correction commit. Principle 3 stays untouched; the new clause supplies the definition its "apart from frozen documents" phrase points at.
- **Amendment marker.** The existing `## Supersedes` / `## Extends` links plus the original's `superseded: true` are sufficient. No new frontmatter field is introduced.
- **Parenthetical tag.** The implementing commit or tag is named where useful, not always.
- **Correction-commit threshold.** The route applies to any defective, incomplete, or regressed implementation of an unchanged described system, not only a substantial re-implementation. This deliberately broadens VS01's threshold; Target state states it explicitly.
- **DC06 vocabulary-only exception.** The new rule supersedes it in practice: agreed-name substitution that leaves the described system unchanged is an ordinary text revision. DC06's text stays as history; the `VOCABULARY.md` row is revised under DC06's user-confirmed capture rule; SO07 adds a parenthetical note to DC06 later.
- **Surface scope.** The `VOCABULARY.md` row and the `DC01` note are included; `EL01` is left for SO07 as already stated.
- **SO07.** The forward reference is accepted; SO07 is stubbed after SO06, not in this spec.
- **Correction-commit QA fallback.** If no live defect exists at HEAD, the exercise uses a scratch copy of a real implemented spec with a deliberately introduced implementation defect, or the toy fixture; it must not invent a repository-wide failure.

## Related specs

### Depends upon (if applicable)

None. The ruling is a user decision; the freeze mechanics and maturity rules this spec refers to are already implemented.

### Enables (if applicable)

- Future pruning skill, planned as SO07 — the forward reference is accepted; SO07 is stubbed after SO06, not in this spec. It depends on this spec's rule to know which edits are text-only and which require an amendment spec.

### Extends (if applicable)

- [SO02_spec_semantics_prompt_imposition](./SO02_spec_semantics_prompt_imposition.md) — Spec-Semantics Prompt Imposition (SO02) is locked and untouched; this spec adds a freeze rule beside its template and taxonomy, not a restatement of its limbs.
- [SO03_spec_readability_prompt_imposition](./SO03_spec_readability_prompt_imposition.md) — Spec Readability Prompt Imposition (SO03) is locked and untouched; its readability bar is what makes text revision necessary, and this spec supplies the permission it lacked.
- [SO04_spec_maturity_score](./SO04_spec_maturity_score.md) — Spec Maturity Score (SO04) owns the maturity field and its implementation freeze; this spec preserves that freeze and adds the text/system distinction beside it.

### Supersedes (if applicable)

None. This spec replaces no implemented spec's described system. It re-scopes the content-versus-metadata reading of the 2026-09-04 frozen-document decision, which is recorded in the roadmap and the duties spec, not in a spec; the older implemented specs that repeat that reading are left as history for SO07.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](./SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Touchpoints / constraints

- [CQ06_agentic_default_deployment](../code_quality/CQ06_agentic_default_deployment.md) — Agentic-by-Default Deployment (CQ06) retired the third prompt tree and established the two-variant world. This spec's parity map follows the two surviving variants; older specs' three-variant claims are left as history.
- [DC02_coherence_duties_and_bounding](../document_coherence/DC02_coherence_duties_and_bounding.md) — Coherence Duties and Bounding (DC02) owns the frozen-document cut. Its open question about a factually wrong frozen side is resolved by this spec's parenthetical rule and correction-commit route; its text is updated as a living stub.
- [DC01_relation_graph](../document_coherence/DC01_relation_graph.md) — Relation Graph (DC01) is a living stub whose metadata note still uses the old "content-vs-metadata" name; this spec updates that note in the same change.
- [DC06_project_vocabulary](../document_coherence/DC06_project_vocabulary.md) — Project Vocabulary File (DC06) is implemented and frozen. The new rule supersedes its "vocabulary-only exception" in practice: agreed-name substitution that leaves the described system unchanged is an ordinary text revision, not an exception. DC06's text stays as history; the `VOCABULARY.md` row is revised under DC06's user-confirmed capture rule; SO07 adds a parenthetical note to DC06 later.
- [VS02_spec_branch_landing](../versioning/VS02_spec_branch_landing.md) and [VS01_versionner_commit_contract](../versioning/VS01_versionner_commit_contract.md) — Spec Branch Landing (VS02) and Versionner Commit Contract (VS01) own the freeze tag and the correction rule. Their correction rule is preserved for implementation defects: a correction commit that more correctly implements the same described system moves the marker to the correction landing commit, with the frontmatter marker kept in sync. The amendment-spec route handles described-system changes, where the original tag stays and the amendment gets its own tag. The two cases are now distinguished, so there is no conflict: a correction commit corrects the implementation of an unchanged system; an amendment spec changes the described system.
- [AG04_pi_private_naming_removal](../agent_governance/AG04_pi_private_naming_removal.md) — The Pi Variant Stops Naming Private Quality Machinery (AG04) is a precedent for stating a re-scoping rather than editing a frozen spec. Its text is left as history; this spec does not edit it.
- [SO05_separation_of_concerns_prompt_imposition](../../plans/SO05_separation_of_concerns_prompt_imposition.md) — Separation of Concerns Prompt Imposition (SO05), currently on the `spec/SO05` branch (commit `6397d77`; this link is to its plan, since the spec file is not yet on `main`), edits the same two spec-drafting prompt files. The two changes are additive and disjoint; only merge order and line re-verification matter.
- [Questions Worth Asking](../../approaches/questions-worth-asking.md) — a text revision and a parenthetical correction are document writes, not decisions, so they are not gated on a separate confirmation; a described-system change is a decision and goes through the amendment spec; a correction commit is an implementation fix that moves the tag silently, not a separate user decision. The vocabulary row revision remains a DC06 user-confirmed capture because that is a decision about the record, not a routine write.
- [RM02_document_coherence](../../roadmaps/RM02_document_coherence.md) — the document-coherence roadmap carries the frozen-document assumption and its derived rows; it is edited as a living document, but it does not gain a planned-spec row for this spec.
- [SO01_spec_directory_organization](./SO01_spec_directory_organization.md) — Spec Directory Organization (SO01) fixes the category directory; this spec takes the next free code in the spec-organization category.

## Technical details

### Current wording, verified at HEAD

| Surface | Anchors | Wording that misleads |
|---|---|---|
| The orchestrated opencode spec prompt | `opencode_agentic/spec.md` L31–39 and L114 | "becomes both (a) a historic artifact (b) an invariable (a truth state)", "becomes immutable for new feature additions (its scope is locked)", "the implemented spec cannot be altered" |
| The pi spec prompt | `pi/prompts/spec.md` L12–20 and L95 | the same wording as the orchestrated prompt |
| The vision | `VISION.md` L30 and L40 | principle 3 says "apart from frozen documents (e.g. implemented specs)" but the "Spec semantics" bullet never defines what is frozen |
| The spec-semantics theme | `approaches/spec-semantics.md` L7–23 | no freeze definition; the theme supplies only the negative boundary around size, same-level, verdicts, and QA realism |
| The document-coherence roadmap | `roadmaps/RM02_document_coherence.md` L35, L47, L56, L94, L101, L134 | "protects an implemented spec's CONTENT (no retrofitting, no re-implementation)", "content only; metadata exempt", "content never rewritten", "implemented docs' METADATA is in scope too (content-vs-metadata rule — no exception ceremony)", "AP01 stays unedited: content frozen" |
| The coherence-duties spec | `specs/document_coherence/DC02_coherence_duties_and_bounding.md` L15, L28, L36 | "content is never rewritten to satisfy a living doc"; open question 3 asks where the line is against the frozen cut |
| The vocabulary record | `VOCABULARY.md` L20 | "An implemented spec's content is frozen" |
| The relation-graph stub | `specs/document_coherence/DC01_relation_graph.md` L24 | "implemented docs' metadata is in scope too (content-vs-metadata rule)" |

The two spec prompts are byte-identical in the freeze bullet apart from line offsets. Both must carry identical semantics after the change; the marker phrases below should be identical so one grep works over both.

### Proposed VISION clause

Under the "Spec semantics" working rule in `VISION.md` L40, add one clause in the same bullet:

> An implemented spec freezes the **described system** — its scope, behaviour, constraints, and observable surface — not its text: the text may be revised at any time while it still describes the same system; a change to the described system needs a new spec, an **amendment spec**, that cites the implemented spec; and a **correction commit** that more correctly implements the same described system moves the implementation tag to that commit.

Principle 3 at `VISION.md` L30 stays as written; its "apart from frozen documents" phrase now points at this definition. The vision is a preliminary draft, so this is a text change to a draft, not a ratified-constitution change.

### Proposed spec-semantics theme principle

Add to `approaches/spec-semantics.md` a principle in the same voice as the existing ones:

> **The freeze is on the described system, not the text.** An implemented spec's described system — its scope, behaviour, constraints, and observable surface — is frozen: a change to it needs an amendment spec. Its text may be revised at any time — a text revision that still describes the same system — while the implementation tag stays on the implementing commit and the maturity score stays frozen. A correction commit that more correctly implements the same described system moves the implementation tag to that commit, with no amendment spec. A false statement about what was implemented is kept for the record with a parenthetical correction beside it, unless an amendment or superseding spec already corrects it. Other factual errors may be corrected directly.

The rationale is that implemented specs are read as context and history, so the text must stay useful; Git preserves the old wording and the metadata connections preserve the trace, while the described system must not move because a later commit would otherwise re-implement it differently. A correction commit is the implementation catching up to the description, not the description moving, so it is the one case where the tag follows the work without a new spec. Add an objective ("Keep implemented specs useful as context: freeze the described system, allow the text to improve, route described-system changes to amendment specs, and let a correction commit move the tag when the implementation is defective") and a hypothesis ("the distinction is judgeable in practice: an author can tell whether a revision changes what a later implementer would build"). The evidence records the user's clarifying ruling of 2026-10-22.

### Marker phrases and grep verification

| Surface | Must contain | Must not contain in the freeze sense |
|---|---|---|
| Both spec-drafting prompt variants | `described system`, `amendment spec`, `correction commit`, `parenthetical correction`, `the text may be revised` | `the implemented spec cannot be altered`, `becomes immutable for new feature additions` |
| Both versionner prompt variants | `correction commit`, `defective, incomplete, or regressed` | `substantially` in the correction-commit line |
| `VISION.md` | `described system`, `amendment spec`, `correction commit` | — |
| `approaches/spec-semantics.md` | `described system`, `text revision`, `amendment spec`, `correction commit` | the old `CONTENT`-frozen wording |
| `roadmaps/RM02_document_coherence.md` | `described system`, `the text may be revised` | the old `CONTENT`-frozen wording |
| `specs/document_coherence/DC02_coherence_duties_and_bounding.md` | `described system`, `the text may be revised` | `content is never rewritten` |
| `VOCABULARY.md` | `described system`, `amendment spec`, `correction commit` | `content is frozen` |

The bare word "content" appears in unrelated senses across the repository, including "durable content" in the versioning work and "content governance" in the approaches layer. Grep only the freeze-sense phrases, never the bare word.

### Parity and sequencing

The two in-scope variants are `opencode_agentic/spec.md` and `pi/prompts/spec.md`. The retired `opencode/` tree is not in scope, per Agentic-by-Default Deployment (CQ06). Both variants must carry identical semantics; their local idiom may differ elsewhere, but the freeze markers should be identical for grep. Older implemented specs that still claim three variants are left as history; this spec does not reintroduce the third tree.

Separation of Concerns Prompt Imposition (SO05) is on the `spec/SO05` branch (commit `6397d77`) and edits the same two spec prompt files, adding separation-of-concerns guidance and fixing the template fence. The changes are additive and disjoint in substance, but they touch the same regions. If SO05 lands first, re-verify the line anchors above; if this spec lands first, SO05 rebases. No dependency is declared, only a merge-order note.

### Tag and metadata mechanics

The implementation marker is `implemented_git_tag` with value `<spec_path>/implemented`; the matching tag is `git tag <spec_path>/implemented`, created on the commit that implements the described system. The tag must point at the commit that actually implements the described system, so the marker and tag are maintained across the three cases below.

**Text revision.** A text edit after implementation is a normal commit and must not run the versionner's freeze steps for that spec: it adds no marker (the marker is already there) and creates or moves no tag. `modified_date` updates on the text edit; `maturity` stays frozen per Spec Maturity Score (SO04); `code` stays; `approaches:` and related-spec links may be corrected or extended to keep context useful.

**Amendment spec.** When an amendment spec replaces the original's described system, the original gains `superseded: true` and a `## Superseded by` citation, and the amendment cites the original under `## Supersedes`. When the original remains in force, the amendment cites it under `## Extends`. In both cases the original's implementation tag stays on its own implementing commit, and the amendment's tag sits on the amendment's landing commit.

**Correction commit.** A correction commit is a normal landing-path commit, not a new spec and not a text edit. It more correctly implements the same described system: the implementation tag moves with `git tag -f <spec_path>/implemented` on the correction landing commit, and the frontmatter marker is kept in sync. The commit message records that the tag moved and why; no separate user question is asked. If the correction is made on a branch, the move happens on the squash landing commit per Spec Branch Landing (VS02), never on branch history. `modified_date` and `maturity` are unchanged unless the spec text itself changes; the described system and the spec's target state are untouched.

A **correction commit** and an **amendment spec** are distinct. A correction commit fixes the implementation of an unchanged described system; it adds no spec code, changes no target state, and moves only the tag. An amendment spec changes the described system; it has its own code and its own tag, and the original's tag stays. The versionner's correction mechanics — `git tag -f` on the correction landing commit — are preserved for the correction-commit case; the correction need not be a substantial re-implementation, because the described system is unchanged and the tag must point at the commit that actually implements it. The amendment route is the separate case for a described-system change. This resolves the former tag-rule question and is not reopened.

The versionner prompt is a required surface: its correction line currently says "substantially" (`opencode_agentic/versionner.md` L92; `pi/prompts/versionner.md` L76). That qualifier must be re-scoped to any defective, incomplete, or regressed implementation of an unchanged described system; otherwise the versionner can decline the tag move the rule requires. The `git tag -f` mechanics and the marker sync stay as they are.

### Left for the future pruning skill (SO07), not corrected here

These implemented specs carry the old wording or a stale claim about what was implemented. They are left, text-only, for SO07: Spec-Semantics Prompt Imposition (SO02) L77/L127 (three variants); Spec Readability Prompt Imposition (SO03) L65/L109 (three variants) and L113 ("SO02 stays implemented and immutable"); Spec Maturity Score (SO04) L151/L153 (three variants); Project Vocabulary File (DC06) L56/L92/L106 ("managed-spec immutability rule", "vocabulary-only exception"); Agentic-by-Default Deployment (CQ06) L30/L49/L87 ("content-versus-metadata rule", "left as frozen history"); Spec Branch Landing (VS02) L165/L220 ("frozen spec is not edited", "correction declined"); Versionner Commit Contract (VS01) L34/L173 (three trees); Non-Interactive Sessions (NS01) L141/L149 (Variant Scope, three trees); The Pi Variant Stops Naming Private Quality Machinery (AG04) L102 (the "frozen text is not edited" precedent). The two living stubs named in the surface table, Coherence Duties and Bounding (DC02) and Relation Graph (DC01), are updated in this change rather than left for SO07. Project Event Log (EL01) is a live spec with no implementation tag, not an implemented spec; it falls outside the enumerated definition surfaces and is left for SO07 as a text-only correction of its historical note at L90.

The vocabulary row is a special case within the living surfaces. Project Vocabulary File (DC06) requires user-confirmed capture for every row, so the revised "frozen document" row is presented for confirmation in the same implementation turn rather than applied silently; the confirmation is not a design question about this spec's rule.

### QA harness gate

Because the change edits shipped prompts, the Frozen-Fixture QA (CQ05) harness runs via `bash tests/test_cq05_frozen_fixture_qa.sh` before the work is presented as done. The maturity exercise's prompt assertions (`keeps the score it froze with`, `surfaces the discrepancy`) and the cross-variant identical-outcome checks must stay green; the freeze-bullet change must not disturb them. If a golden legitimately flips because a prompt grep or a cross-variant outcome changed, extend or regenerate it under the harness's existing bounded-extension mechanism, never weaken or delete the check. The exact exercise anchors are `tests/fixtures/cq05/exercises/so04_maturity_init.sh` L107–125.

### No new artifact or gate

The amendment spec is an existing spec artifact, not a new document kind. The correction commit is a normal commit, not a new artifact. The parenthetical correction is a text edit, not a new section. The rule is a directive in prompts and themes, not a checker. The amendment marker is the existing `## Supersedes` / `## Extends` links plus `superseded: true`; no new frontmatter field is introduced. No new harness is created; the existing frozen-fixture harness is the gate. The change follows the "Directives over gates" working rule.

### Category and roadmap notes

New code `SO06` in `specs/spec_organization/`: the change is a spec-lifecycle and prompt-guidance rule, sitting beside the directory convention (SO01), the semantics imposition (SO02), the readability imposition (SO03), and the maturity score (SO04). SO05 exists only on the `spec/SO05` branch (commit `6397d77`); no SO05 or SO06 file exists on `main`, and no SO06 code appears in git history, so `SO06` is the next free id. Roadmap membership: none claimed; the document-coherence roadmap is a touchpoint because its frozen-document cut is re-scoped, but it does not gain a planned-spec row for this spec.
