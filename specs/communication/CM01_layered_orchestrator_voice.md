---
code: CM01
size: medium
modified_date: 2026-09-09
approaches: []
implemented_git_tag: specs/communication/CM01_layered_orchestrator_voice.md/implemented
---

# Layered orchestrator voice

## Introduction

A user approves proposals and judges completions through the messages the orchestrator sends. Those messages carry the whole decision: what changed, why it matters, and what the user gives or checks next. When each message states in ordinary language first what the response is about, then offers a tighter analysis dive with detail held behind pointers, approval stays fast and judgement stays grounded.

This keeps both readability and traceability. The plain-words picture does not replace the link back to the full record; it leads into it. That is layered readability: a newcomer grasps the point after one reading, and a reviewer still reaches every source behind a pointer.

## Current state

Coordination prompts define workflow stages and the relay of subagent questions and proposals to the user. They state zero rules for message shape: order of exposition, vocabulary, or content of proposal and completion messages. The result shows in the message stream: reports open on particulars, introduce private terms with zero expansion, and leave the decision faced implicit. A reader meets detail before picture and works to reconstruct what is asked.

Correction in this amendment treats five shipped behaviours as wrong hypotheses. The prior rule let project language lead, and the stream filled with unexpanded private terms where a plain account was needed. The prior layered order set no brevity ceiling, and every message grew verbose. The prior active-voice rule went unenforced, and messages carried passive forms, participle chains, and nominalized subjects. The prior relay rule pasted subagent prose as the chat body. The prior cold-reading exercise never ran, so none of the above was caught.

## Target state

The voice rules live as a global Standing directive in the coordination prompt surface in every variant tree. The directive applies continuously across all steps. Workflow steps inherit it with zero restatement and zero duplication. Any explicit invocation uses a name reference only. The block carries a single global greppable heading phrase as its interim parity marker, set at the level its host requires. Hand-rolled deltas land now; generator absorption later preserves the rules unchanged.

### 1. Scope

The voice rules cover every message the orchestrator sends to the user. Two messages form the canonical instances: the proposal message asking approval and the completion message asking judgement of the finished exercise. Interim reports, questions, and error reports follow the same layered order at their own scale.

### 2. Layered exposition order with brevity ceilings

Each message opens with the plain-words picture: what this response is about, stated in ordinary language a newcomer follows without project terms. The next layer adds a tight analysis dive in restricted context, still largely in ordinary language: scope of change, reason it matters, and effect on the user, bringing in a project term only where the dive needs it. The message places particulars behind pointers: full text, records, and logs stay reachable through references in the message. The message brings a particular into the body in the small share of cases where the user judges on that particular itself. Each such particular arrives with decision context: the alternatives weighed, the advantages and drawbacks of each, and the design pattern applied.

Brevity ceilings bound the layers. The opening picture holds to at most three sentences. The analysis dive stays tight: only what the decision needs, with the rest behind pointers or tables. Interim reports and questions stay short at their own scale: an interim states progress and next step in a few sentences; a question states the block, the options, and the recommendation where one exists in a short scan; verbosity in every message fails the rule.

### 3. Plain-words-first vocabulary

Ordinary language leads: the message states what the response is about before any project term appears. A project term enters only where the analysis dive needs it, in its expanded plain-words form on first use, with the short form continuing where reuse follows. The message body stays legible from the page alone, so a reader with fresh eyes states what the response is about after a single reading without outside reference.

Jargon budget enforces the inversion. A message carries at most three unexpanded project terms; every further term is expanded, tabled with its plain meaning, or held behind a pointer. This rejects the false choice between readability and traceability: plain words carry the claim, pointers carry the source, and neither is spent at the cost of the other.

### 4. Proposal message shape

The proposal message states the prior assumptions it builds on and the elaborated change it asks approval for, keeping the two distinct. It states why the change matters to the user. It states the decision faced and the approval asked. It states the reason to open the full text behind the pointer.

### 5. Completion message shape

The completion message states the capability account: what the finished work enables. It states the open remainder: what stays unfinished or deferred. It suggests the exercise through which the user judges the result.

### 6. Interim, question, and error messages

Interim reports state progress and next step in the same layered order, scaled to their brevity. Questions state the point blocking progress, the options available, and the recommendation where one exists. Error reports state what halted, what stays safe, and the path forward.

### 7. Assertive voice and relay-render split

Each sentence asserts its point with one finite verb in the active form and a named actor as subject. The orchestrator owns the sentence: who did, does, or asks what stays explicit.

Banned shapes, with repairs:

- Participle openers — banned outright. Rejected: opening with a participial clause that buries the actor. Repair: start with the actor and the finite verb.
- Nominalized subjects — banned outright. Rejected: a noun made from a verb as subject, pushing the real action into a weak verb. Repair: restore the verb as the finite verb with its actor.
- Passive voice — banned except two named cases. Rejected: the acted-upon as subject with the actor missing. Repair: name the actor in active form.

The two named passive exceptions are: when the actor is genuinely unknown at send time, and when an error report states what halted while the cause is still under diagnosis. Every other sentence stays active.

Relay renders as gist-first, not paste-first. The orchestrator states the gist of any subagent question or proposal in its own plain voice first, using emphasis and tables where they aid scanning. The verbatim subagent text travels behind a pointer or collapsible reference, never as the chat body. Multi-turn sessions still pass answers back on the next invocation; what changes is only which layer the user reads first.

### 8. Formatting for scanning

Formatting aids the plain-words picture; it never decorates the dive. Bold marks the decision asked or the point judged, so a scanner finds it first. Italics mark a key term on first expanded use, once only. Tables carry options and alternatives with their advantages and drawbacks side by side where prose would blur the comparison. Analysis stays a dive in a restricted context, not a drift into jargon-heavy prose: each table row and each emphasized phrase earns its place by making the decision faster to grasp.

### 9. Enforcement, parity, and temporal scope

Enforcement is Standing-only: no per-step edits, no duplicated restatement. Parity requires the Standing block with its single `Layered voice` heading phrase in every applicable variant, set at the level its host requires; a missing variant is a failed imposition. The single-marker shape is interim: it minimizes text while keeping parity verification until a better verification shape is found. Temporal scope is forward-only: the rules govern new messages; existing history stays as-is.

## Observable surface

What changes is the message stream itself: every message opens in ordinary language stating what the response is about, followed by a tight analysis dive with project terms only where needed and within budget, with particulars and verbatim subagent text behind pointers; proposal messages state assumptions, change, reason, decision, and reason to open the full text; completion messages state capability, remainder, and suggested exercise; interim, question, and error reports follow the same order at short scale. Decisions asked appear in bold, key terms on first use appear in italics, and options appear in tables where comparison aids scanning. A reader with fresh eyes states what the response is about after a single reading on the page itself.

## QA

The exercise enabling good judgement of the surface above is a cold reading of before-and-after pairs over real material: a reader with fresh eyes reads a message drafted before the new guidance and the same message redrafted under it, then states in plain words what the response is about, what is asked or judged, and why it matters — after one reading, without outside reference. The reading also checks the formatting layer: the decision asked is found in bold, first-use terms are expanded and marked, options read side by side where a table applies, and verbatim source sits behind its pointer rather than as the body. The mechanical check beneath greps every variant tree for the single `Layered voice` heading. The grep check stays necessary yet insufficient, because phrase presence alone leaves legibility unjudged. This cold reading is required, not optional: the prior failure was that it never ran. QA artifacts stay reusable at gates, outside automatic testing.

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
- **Relay shape.** Subagents relay questions and proposals as structured output; the orchestrator states the gist in its own plain voice first in the chat body and holds the verbatim subagent text behind a pointer or collapsible reference, passing answers back on the next invocation, so multi-turn sessions survive the relay without pasting source prose as the body.
- **Observed violations corrected.** Prior messages carried unexpanded private terms where a plain account was needed, verbose layers with no ceiling, passive forms with participle chains and nominalized subjects, pasted subagent prose as body, and no cold-reading judgement. Each is corrected by §§2–3 and §7–§8 above.
- **Sequencing.** Hand-roll the deltas across the variant trees now; migrate them into the Prompt Single Source of Truth (CQ04) generator when that work lands, with the generator preserving these rules unchanged.
- **Grep verification.** The block carries a single `Layered voice` heading phrase greppable in every applicable variant at its host level; a missing variant is a failed imposition, and a present marker with an illegible prompt is a failed rule caught only by the cold-reading QA above.
- **Existing surface only.** These deltas constrain prompts and message shapes the project already ships: existing files, existing steps, existing gates.
