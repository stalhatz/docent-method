---
code: CM01
size: medium
modified_date: 2026-09-09
approaches: []
implemented_git_tag: specs/communication/CM01_layered_orchestrator_voice.md/implemented
---

# Layered orchestrator voice

## Introduction

A user approves proposals and judges completions through the messages the coordinator sends. Those messages carry the whole decision: what changed, why it matters, and what the user gives or checks next. When each message states that decision in shared language first and holds detail behind pointers, approval stays fast and judgement stays grounded.

## Current state

Coordination prompts define workflow stages and the relay of subagent questions and proposals to the user. They state zero rules for message shape: order of exposition, vocabulary, or content of proposal and completion messages. The result shows in the message stream: reports open on particulars, introduce private terms with zero expansion, and leave the decision faced implicit. A reader meets detail before picture and works to reconstruct what is asked.

## Target state

The voice rules live as a global Standing directive in the coordination prompt surface in every variant tree. The directive applies continuously across all steps. Workflow steps inherit it with zero restatement and zero duplication. Any explicit invocation uses a name reference only. The block carries a single global greppable heading phrase as its interim parity marker, set at the level its host requires. Hand-rolled deltas land now; generator absorption later preserves the rules unchanged.

### 1. Scope

The voice rules cover every message the coordinator sends to the user. Two messages form the canonical instances: the proposal message asking approval and the completion message asking judgement of the finished exercise. Interim reports, questions, and error reports follow the same layered order at their own scale.

### 2. Layered exposition order

Each message opens with the shared high-level picture: what happened or what is asked, stated in project language. The next layer adds the specific account, still in notional terms: scope of change, reason it matters, and effect on the user. The message places particulars behind pointers: full text, records, and logs stay reachable through references in the message. The message brings a particular into the body in the small share of cases where the user judges on that particular itself. Each such particular arrives with decision context: the alternatives weighed, the advantages and drawbacks of each, and the design pattern applied.

### 3. Shared vocabulary

Project language leads: the message uses terms the project already ratified. Each new term enters through its expanded form on first use, with the short form continuing where reuse follows. The message body stays legible from the page alone, so a reader with fresh eyes follows every term without outside reference.

### 4. Proposal message shape

The proposal message states the prior assumptions it builds on and the elaborated change it asks approval for, keeping the two distinct. It states why the change matters to the user. It states the decision faced and the approval asked. It states the reason to open the full text behind the pointer.

### 5. Completion message shape

The completion message states the capability account: what the finished work enables. It states the open remainder: what stays unfinished or deferred. It suggests the exercise through which the user judges the result.

### 6. Interim, question, and error messages

Interim reports state progress and next step in the same layered order, scaled to their brevity. Questions state the point blocking progress, the options available, and the recommendation where one exists. Error reports state what halted, what stays safe, and the path forward.

### 7. Assertive voice

Each sentence asserts its point in the active form. Each message carries its claim in sentences that read clearly from the page alone. The coordinator relays subagent questions and proposals word for word, preserving their source across multi-turn exchanges.

### 8. Enforcement, parity, and temporal scope

Enforcement is Standing-only: no per-step edits, no duplicated restatement. Parity requires the Standing block with its single `Layered voice` heading phrase in every applicable variant, set at the level its host requires; a missing variant is a failed imposition. The single-marker shape is interim: it minimizes text while keeping parity verification until a better verification shape is found. Temporal scope is forward-only: the rules govern new messages; existing history stays as-is.

## Observable surface

What changes is the message stream itself: proposal messages open with the shared picture and state assumptions, change, reason, decision, and reason to open the full text; completion messages open with the shared picture and state capability, remainder, and suggested exercise; interim, question, and error reports follow the same order at their scale. A reader states the decision faced after a single reading on the page itself.

## QA

The exercise enabling good judgement of the surface above is a cold reading of before-and-after pairs over real material: a reader with fresh eyes reads a message drafted before the new guidance and the same message redrafted under it, then states the decision faced and the reason it matters. The mechanical check beneath greps every variant tree for the single `Layered voice` heading. The grep check stays necessary yet insufficient, because phrase presence alone leaves legibility unjudged. QA artifacts stay reusable at gates, outside automatic testing.

## Open questions

1. **Marker phrase set?** Decided — single global marker for the whole voice block: one `Layered voice` heading greppable in every variant. Interim shape; per-rule markers rejected as text cost.
2. **Enforcement scope?** Decided — global Standing directive applying continuously, not per-step. Workflow steps inherit it; any explicit invocation uses a name reference with zero restatement. No per-step edits, no duplication.
3. **Existing history?** Decided — new messages only. History stays as-is with no revision.

## Related specs

### Depends upon (if applicable)

None — the vision and approach sources this spec builds on are settled decisions, not pending work.

### Enables (if applicable)

None yet.

### Extends (if applicable)

None.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [Prompt Single Source of Truth (CQ04)](../code_quality/CQ04_prompt_single_source_of_truth.md) – sequencing constraint only: its generator absorbs the hand-rolled deltas preserving them unchanged.
- [Spec-Semantics Prompt Imposition (SO02)](../spec_organization/SO02_spec_semantics_prompt_imposition.md) – locked boundary; this spec adds voice rules beside its limbs.
- [Spec Readability Prompt Imposition (SO03)](../spec_organization/SO03_spec_readability_prompt_imposition.md) – locked boundary; this spec carries the same legibility standard into the message stream.
- [Approaches Directory (AP01)](../approaches/AP01_approaches_directory.md) – relay pattern precedent; sequencing constraint only.
- [Directory Existence Gating (MC01)](../minimal_configuration/MC01_directory_existence_gating.md) – locked touchpoint on the same prompt files; this spec preserves its gating unchanged.

## Technical details

- **Parity map.** The deltas land in the two orchestrator-bearing variants (`opencode_agentic/orchestrator.md`, `pi/prompts/orchestrator.md`) plus embedded twins inside the existing embedded directives of `opencode/spec.md` and `opencode/roadmap.md`, kept mutually in sync. A rule exists only when present in all applicable variants.
- **Relay shape.** Subagents relay questions and proposals as structured output; the coordinator renders them word for word to the user and passes answers back on the next invocation, so multi-turn sessions survive the relay.
- **Sequencing.** Hand-roll the deltas across the variant trees now; migrate them into the Prompt Single Source of Truth (CQ04) generator when that work lands, with the generator preserving these rules unchanged.
- **Grep verification.** The block carries a single `Layered voice` heading phrase greppable in every applicable variant at its host level; a missing variant is a failed imposition, and a present marker with an illegible prompt is a failed rule caught only by the cold-reading QA above.
- **Existing surface only.** These deltas constrain prompts and message shapes the project already ships: existing files, existing steps, existing gates.
