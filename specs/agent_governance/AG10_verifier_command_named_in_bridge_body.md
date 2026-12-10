---
code: AG10
size: small
maturity: 8
modified_date: 2026-12-04
approaches: [spec-semantics, runtime-idiom-parity, meta-managed-separation, questions-worth-asking]
implemented_git_tag: specs/agent_governance/AG10_verifier_command_named_in_bridge_body.md/implemented
---

# Verifier command named in the QA bridge prompt body

## Introduction

An independent reviewer helps only if the person delegating the review can actually reach it. A bridge told to invoke a tool but never told the tool's name is asked to do something it cannot phrase: in a real delegation on the trial runtime, the bridge declared the verifier unavailable even though its configuration already permitted the command, and it reached the verifier only when the literal name was written into its model-visible instructions. The person waiting for a trustworthy quality-assurance result loses the whole exercise to one missing word. This serves the user who depends on an autonomous quality-assurance close, and the owner whose work was to be judged and never was.

Project-locally, the QA bridge role (AG05) owns communication with one external verifier, and Active QA interpretation (AG06) settled that the bridge reaches it by invoking a command-line tool. What AG06's described system did not fix was the name as the bridge sees it: the role's model-visible body — the text a runtime installs as the assistant's standing instructions — says to invoke the verifier CLI but never writes the literal command name. The name exists only as a narrowly scoped permission in frontmatter, which the current runtime treats as configuration rather than as instructions. The two shipped bridge prompt trees carry the same body byte for byte, so the gap is shared: it is a model-visible naming gap, not a missing permission and not a runtime defect. Provisioning specs Verifier provisioning (AG07), Verifier provisioning reconciled (AG08), and Verifier containment without the permission floor (AG09) govern the verifier's environment and the bridge's post-call cleanup; none of them names the command in the body, and all of their text stays frozen here.

This spec is a described-system amendment to Active QA interpretation (AG06), routed under Implemented-spec freeze (SO06): the bridge's own instructions now name the verifier command literally, so it can name and invoke the tool its grant already permits. Nothing else changes — not the grant, not the role's duties, not the verifier's environment. The governing QA-realism floor is [Spec Semantics](../../approaches/spec-semantics.md); the body-versus-configuration boundary follows [Meta/Managed Separation](../../approaches/meta-managed-separation.md); the requirement that both shipped trees change in lockstep follows [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md); and implementation choices are settled internally rather than put to the user, following [Questions Worth Asking](../../approaches/questions-worth-asking.md).

## Current state

The bridge role's model-visible body, in each shipped tree, has a dedicated verifier-command section. That section states the transport contract — one-shot invocation with approvals bypassed under a pinned profile, the deny-list floor in the verifier's own configuration, resume within one delegation, reach as the presence of the tool or binary, and the orchestrator's exclusion from the command and its grant — but its one line about calling the tool says only that the verifier CLI is invoked. No literal command name appears anywhere in the body. The same body does name the cleanup helper literally in its post-call cleanup section, so the omission is specific to the verifier command.

The literal command name occurs only in the frontmatter permission block, where it is granted with a wildcard argument alongside the cleanup helper and a deny-all default. In the current runtime the Markdown body becomes the assistant's system prompt while the frontmatter is configuration; a first-track-shaped permission block is translated by the second runtime, so the grant does take effect. Direct empirical testing confirmed the split: when the literal names were supplied in the conversation, the deployed bridge ran both the verifier command and the cleanup helper with their help flags successfully, while an ordinary shell presence probe for the verifier command was refused by the narrow grant, as expected. When the literal name was absent from the body, the bridge instead emitted its named unavailable declaration and carried the exercise no further. Permission was never the problem; the name was.

It is tempting to conclude that an earlier deployment conveyed the name through the permission block's translation. That is a **working hypothesis, not documented fact**: no shipped body version in the repository's history contains the literal name, and the only occurrence on record is the frontmatter grant. This spec does not depend on how an earlier runtime learned the name; it records the uncertainty rather than asserting a mechanism that was never established.

The two shipped bridge prompt bodies are byte-identical today, and the frozen systems around them — the bridge's active-interpreter duties, the deny-list floor, the pinned output contract, the cleanup duty, and the regression harnesses that guard them — are all in force and are not reopened here. (History: CQ08 deleted the V1 tree and promoted V2 as the sole OpenCode variant; the byte-parallelism of two bridge prompt bodies is now historical.)

## Target state

### The body names the verifier command

The verifier-command section of the bridge's model-visible body, in both shipped trees, names the verifier command literally as the tool the bridge invokes and resumes. The name is presented as the transport the bridge owns; the rest of the section's contract stays as it is. The heading, the frontmatter grant block, the narrow permission shape, the named outcomes, the cleanup instructions, and every other assertion in the role remain unchanged. The exact wording that introduces the name is a planner choice; the behaviour is not — the body must let a reader of the instructions identify the command without consulting configuration.

Because the two trees' bodies are byte-identical, the same text is inserted in both, and they remain byte-identical after the change. (History: only the V2 tree remains after CQ08.) Permission is neither widened nor re-issued: the grant already permits this command, and this amendment only makes the permitted name visible to the assistant that must use it. No conversion of the frontmatter's permission syntax belongs here; that is a separate follow-up under OpenCode V2 deployment (CQ07), and converting only one tree would break the byte-parallelism this amendment is required to preserve.

### What changes for the bridge and what does not

The bridge can now name and invoke the verifier command described in its own instructions, including the resume invocation, and can check reach by the presence of that tool. Its named unavailable declaration keeps its meaning and its no-fabrication semantics exactly as before: it still fires when the tool or binary is genuinely absent. What ends is the case where a bridge that could have reached the verifier stopped short because its instructions never said what to call. No duty, prohibition, grant, or verifier-side policy moves.

### Testable assertions

| Assertion | Testable claim |
|---|---|
| A1 | Each shipped bridge body contains the literal verifier command name inside its verifier-command section. |
| A2 | The two shipped bridge prompt files are byte-identical after the change, differing from their baseline only inside that section. |
| A3 | The frontmatter grant block is byte-identical to the baseline and no permission is widened. |
| A4 | The frozen-fixture harness and the AG03 permission suite stay green at both prompt roots. |
| A5 | Against a deployed landing, a delegated bridge names and invokes the verifier command; in a scratch copy with the name removed from the body, the bridge emits the named unavailable declaration even though the grant still permits the command. |
| H1 | *Hypothesis, not asserted:* an earlier runtime learned the command name through the permission block's translation. It is unverified and does not gate this amendment. |

```mermaid
flowchart LR
    B["Bridge body names the verifier command literally"] --> R["Bridge recognises the tool its grant already permits"]
    R --> I["Invoke and resume the verifier; check reach by the tool's presence"]
    I --> O["Relay the verifier's report unchanged"]
    B -.->|"scratch copy with the name removed"| U["Named unavailable declaration despite a valid grant"]
```

## Observable surface

An observer of the shipped bridge roles sees the following.

- In each shipped tree, the bridge's model-visible verifier-command section now contains the literal name of the verifier command; the sentence that previously said only that the verifier CLI is invoked is the place where the name becomes visible. Both trees show the same text.
- The bridge can name and invoke the verifier described in its instructions, including the resume call; when the tool is present, it no longer stops at its unavailable declaration merely because the name was missing from its body.
- The unavailable declaration still means what it meant before: the verifier tool or binary is absent, and the bridge hands back its checklist with no fabricated finding. Nothing about that outcome's wording or consequences changes.
- The frontmatter permission block is exactly as it was: the same narrow command grants, the same denies, no new permission. The literal name's new presence is in the instructions, not in an expanded grant.
- The verifier-command heading, every other section, the post-call cleanup instructions, and all frozen assertions stay byte-stable; the only body difference from the baseline is the naming of the command.
- The two shipped bridge prompt files remain byte-identical to each other, and the second runtime's native permission syntax is not introduced into either tree.

## QA

The exercise is run on the real shipped prompt trees and real regression suites, with one leg that needs a deployed runtime. Automation prepares the evidence; a person judges the result. A canned "all good" stub is not evidence for any leg.

1. **Literal name and byte-parallel body.** In each shipped bridge prompt, confirm the literal verifier command name appears in the verifier-command section of the body, not only in frontmatter, and that the second tree's body carries the same text. Confirm the two files are byte-identical and that their only difference from the pre-change baseline sits inside that section. **Negative proof:** in a scratch copy, remove the name from the body of one tree and confirm this check goes red even though the frontmatter grant is untouched.
2. **Grant block unchanged.** Confirm the frontmatter permission block is byte-identical to the baseline in both trees: the same narrow command grants, the same deny-all defaults, the same cleanup grant, and no new or widened permission. **Negative proof:** add a permission entry in a scratch copy and confirm the check goes red.
3. **Regression gates stay green.** Run the Frozen-Fixture QA (CQ05) harness and confirm its shipped-prompt assertions and cross-variant identical-outcome checks stay green, with no golden weakened. Run the AG03 permission suite (AG03) at both prompt roots and confirm it passes unchanged, proving the narrowed permission surface and the tester role still behave as before. **Negative proof:** mutate a shipped prompt root in a scratch copy and confirm the relevant check goes red; a green result over an unmoved tree must be distinguishable from a green result over a broken one.
4. **Conversion boundary.** Confirm neither tree has had its first-track-shaped permission syntax converted to the second runtime's native form; the two files remain byte-parallel and the conversion is left to the follow-up assigned by OpenCode V2 deployment (CQ07). **Negative proof:** convert only the second tree in a scratch copy and confirm the byte-parallelism check goes red.
5. **Real delegation of the named command.** Against a deployed landing, delegate a QA exercise to the bridge and confirm it names and invokes the verifier command from its instructions, including a resume where the exercise calls for one, and relays a real report. **Negative proof:** in a scratch copy with the literal name removed from the body, confirm the bridge emits the named unavailable declaration even though the grant still permits the command. This leg cannot be fully mechanical at drafting time: it needs a deployed runtime and a provisioned verifier, so it is evidence prepared for the landing rather than a check that can be discharged while drafting. The already-observed empirical result — the deployed bridge ran the verifier and cleanup commands successfully when their literal names were supplied, and stopped at the unavailable declaration without the verifier name — is the real data behind this assertion, not a substitute for the shipped exercise.

The human rules on the whole surface — especially whether a body visible to the assistant, rather than a configuration grant alone, is now sufficient for the autonomous quality-assurance close to proceed. QA artifacts may be reused at gates but are not automatic testing.

## Open questions

None blocking. The uncertainties below are recorded so planning does not re-litigate them.

1. **How an earlier runtime learned the name (hypothesis, not fact).** No body version in the repository's history names the command; the only occurrence on record is the frontmatter grant. Whether an earlier deployment conveyed the name through permission translation or by some other means is unverified. This amendment does not depend on the answer and asserts no mechanism.
2. **Real-delegation timing.** Case 5 needs a deployed landing with a provisioned verifier and cannot be fully mechanical at drafting time; it is prepared as landing evidence, not a drafting gate.
3. **Exact sentence wording and placement inside the section.** The behaviour — a literal, model-visible command name in the verifier-command section of both trees — is settled; the sentence that carries it is a planner pin.

Resolved working assumptions (not open):

- **Body only.** The change is confined to the model-visible body of the verifier-command section in both trees. The grant block, headings, markers, named outcomes, and frozen assertions are untouched.
- **Native second-runtime permission syntax is out of scope.** The conversion from the first-track-shaped permission block to the second runtime's native syntax belongs to a separate follow-up assigned by OpenCode V2 deployment (CQ07). Converting only the second tree here would break byte-parallelism; converting neither leaves both trees identical and the grant effective by translation.

## Related specs

### Depends upon (if applicable)

None new. This amendment inherits the dependency context of Active QA interpretation (AG06) and changes no precondition.

### Enables (if applicable)

- The follow-up second-runtime-native permission-syntax conversion assigned by OpenCode V2 deployment (CQ07). This amendment keeps the two trees byte-parallel while the bridge gains a model-visible command name, so that follow-up can convert both trees in one change rather than in a half-converted state. No spec is created for it here.

### Extends (if applicable)

- [AG06_active_qa_interpretation](AG06_active_qa_interpretation.md) — Active QA interpretation (AG06), implemented and frozen. This is the primary described system this amendment extends: AG06 fixed the command-invocation transport and the reach check but not the command's model-visible name. The original stays current truth for everything else and keeps its implementation tag; this amendment gets its own tag on its landing commit. The citation is `## Extends`, not `## Supersedes`, because no AG06 described system is replaced wholesale and no AG06 text is rewritten.

### Supersedes (if applicable)

None. No implemented spec's described system is replaced wholesale.

### Constrained by (if applicable)

- [SO06_implemented_spec_freeze](../spec_organization/SO06_implemented_spec_freeze.md) — Implemented-spec freeze (SO06) supplies the amendment mechanics: a described-system change gets its own code and tag, the original tag stays, and no frozen text is rewritten.
- [SO01_spec_directory_organization](../spec_organization/SO01_spec_directory_organization.md) — Spec Directory Organization (SO01) fixes the code grammar and category directory; this spec takes the next free code in `agent_governance`.
- [SO03_spec_readability_prompt_imposition](../spec_organization/SO03_spec_readability_prompt_imposition.md) — Spec Readability Prompt Imposition (SO03), implemented and frozen. Its readability bar constrains this spec's prose; concrete anchors live only under Technical details.
- [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — Frozen-Fixture QA (CQ05), implemented. Because shipped prompts change, its harness is the must-run gate; its mechanism and ownership are untouched here.
- [CQ07_opencode_v2_deployment](../code_quality/CQ07_opencode_v2_deployment.md) — OpenCode V2 deployment (CQ07), implemented. It assigns the second runtime's native permission-syntax conversion to a separate follow-up; this amendment records that conversion as out of scope and cites CQ07 for it.
- [AG05_qa_verifier_bridge_role](AG05_qa_verifier_bridge_role.md) — The QA bridge role (AG05), implemented and frozen. The named-command ability sits inside its active-interpreter and transport duties; no AG05 limb is reopened.
- [AG07_verifier_provisioning](AG07_verifier_provisioning.md) — Verifier provisioning (AG07), implemented and frozen. **Frozen-text touchpoint:** its observable surface states that the shipped grant is the only managed-side word for the verifier command. This amendment re-scopes that assertion by adding the literal name to the model-visible body; AG07's text is not edited, and as the correcting successor this spec needs no parenthetical beside that sentence.
- [AG08_verifier_provisioning_reconciled](AG08_verifier_provisioning_reconciled.md) — Verifier provisioning reconciled (AG08), implemented and frozen. Its active profile, quoted pin guard, deny-list floor, output contract, and narrow-grant compatibility stay untouched; this spec changes no verifier-side policy.
- [AG09_verifier_containment_without_the_floor](AG09_verifier_containment_without_the_floor.md) — Verifier containment without the permission floor (AG09), implemented and frozen. Its post-call cleanup duty, `qa-restore` helper, and re-scoped absolutes stay untouched; the verifier-command section's other assertions, including the declaration and resume rules, are preserved byte-for-byte.
- Themes: [Spec Semantics](../../approaches/spec-semantics.md) (QA realism floor and the described-system freeze), [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) (two byte-parallel shipped trees, no half conversion), [Meta/Managed Separation](../../approaches/meta-managed-separation.md) (body versus configuration; the provisioned verifier shell deny-list floor stays outside managed projects while the V2 typed-tool global denies ship as runtime permission rules, not that floor), [Questions Worth Asking](../../approaches/questions-worth-asking.md) (implementation and wording decisions settled internally).

## Technical details

- **Code and location.** `specs/agent_governance/AG10_verifier_command_named_in_bridge_body.md`, code `AG10` — the next free identifier in `agent_governance`: AG01–AG09 exist and no AG10 appears in the corpus. Category choice: `agent_governance`, where the verifier-governance specs AG05–AG09 live; the subject is the bridge's model-visible command contract, not deployment correctness. `size: small` — one sentence in each of two byte-parallel prompt bodies. `maturity: 8` — the mechanism, surface, and mechanical checks are clear from direct empirical evidence, and no blocking decision is left; the unproven historical mechanism is recorded as a hypothesis and the real-delegation proof is landing-stage evidence, which keeps the score below a planning-ready ten. `modified_date: 2026-12-04`. No `implemented_git_tag` at drafting time. Roadmap membership: none.
- **Amendment mechanics.** This is a described-system change routed under Implemented-spec freeze (SO06). Active QA interpretation (AG06) is implemented and frozen at its own tag and is cited under `## Extends`; AG06, the QA bridge role (AG05), Verifier provisioning (AG07), Verifier provisioning reconciled (AG08), Verifier containment without the permission floor (AG09), and Frozen-Fixture QA (CQ05) keep their text and tags untouched. No `superseded: true` is added anywhere, and no parenthetical correction is needed — this spec is the correcting successor. On landing, AG10 gets its own tag on the commit that implements the named-command body.
- **Shipped-file anchors (line numbers to be re-read at implementation time).** `opencode_agentic/qa.md` and `opencode_v2/qa.md` are byte-identical 91-line files. (History: CQ08 deleted `opencode_agentic/`; the V2 file remains.) The `## Verifier command` heading is at L44; its single body paragraph is L46, and the sentence `Invoke the verifier CLI.` is the insertion point where the literal command name is introduced. The frontmatter grant `"qa-verifier *": "allow"` is at L22, with `"qa-restore *": "allow"` at L23; `qa-verifier` occurs nowhere else in either file, while `qa-restore` is already named in the body at L50 and L54–57. The change adds the literal name in L46 only; L22/L23, the heading, all named outcomes, and every other line stay byte-stable. Exact sentence wording is a planner pin.
- **Byte-parallelism constraint.** The two files must remain byte-identical after the edit. A byte comparison of the two shipped files, plus a diff of each against its pre-change baseline confined to the verifier-command section, is the mechanical proof. Both trees keep the first-track-shaped permission block; no `permission`→`permissions`, `bash`→`shell`, `task`→`subagent`, or configuration `agent`→`agents` conversion is made in either tree, per the CQ07 follow-up split.
- **Documented runtime facts.** In the second runtime the Markdown body becomes the agent's system prompt and the frontmatter is configuration; a first-track-shaped `permission:` block is translated by that runtime. These are documented properties, not assumptions of this amendment.
- **Direct empirical evidence (drafting time, real observation).** The deployed second-runtime bridge ran `qa-verifier --help` and `qa-restore --help` successfully when the literal commands were supplied in the conversation; an ordinary `command -v qa-verifier` presence probe was denied by the narrow grant, as expected; and with the literal name absent from the body the bridge declared `QA verifier unavailable` and did not proceed. This is the evidence behind assertions A1 and A5 — real data, not a void stub.
- **Historical claim discipline.** The only recorded occurrence of the literal verifier command name before this amendment is the frontmatter grant at L22 of each file; no commit's body version names it. How an earlier runtime conveyed the name is a hypothesis (H1), not a documented fact, and is recorded as such in Open questions and the assertions table.
- **Regression commands for the planner.** Run `bash tests/test_cq05_frozen_fixture_qa.sh` for the frozen-fixture gate; its shipped-prompt assertions and cross-variant identical-outcome checks must stay green and no golden may be weakened under the bounded-extension mechanism. Run the AG03 permission suite at both roots: `AG03_PROMPT_ROOT="$PWD/opencode_agentic" node tests/test_ag03_opencode_permissions.cjs` and `AG03_PROMPT_ROOT="$PWD/opencode_v2" node tests/test_ag03_opencode_permissions.cjs` (the suite reads its prompt root from the environment and defaults to the first tree; the second-root invocation is the CQ07 seed-fidelity pattern). (History: CQ08 deleted the V1 tree; the AG03 suite now runs at the single `opencode_v2` root.) No harness mechanism, fixture, or spec text outside this amendment is edited.
- **Scope boundary.** No repository-private harness path or approach-document text leaks into the shipped prompt; no verifier policy, shell deny-list floor, wrapper, or standing identity is touched or shipped into a managed project, while the two prompt bodies this spec owns do ship the literal command name it establishes.
- **Freeze and change discipline.** On implementation this spec freezes its own described system: the literal verifier command name in the model-visible verifier-command body of both byte-parallel trees, with the heading, grant block, narrow permission shape, named outcomes, frozen assertions, and all other body text unchanged, and the second-runtime permission-syntax conversion left to CQ07. Exact wording and sentence placement are planner pins. A later change to that described system needs a further amendment spec with its own code; wording, structure, and citation improvements that preserve the same system are text revisions; a defective implementation of the unchanged described system is a correction commit that moves this amendment's tag.
