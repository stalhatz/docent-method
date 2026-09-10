---
code: DM01
size: medium
modified_date: 2026-09-10
implemented_git_tag: specs/discovery_moments/DM01_discovery_moments.md/implemented
approaches: [planning-document-layers, spec-semantics]
---

# Discovery moments for optional layers

## Introduction

A user running the minimal workflow (a vision document plus specs) never learns that three optional layers are available — shared decision records (approaches), ordered capability groupings (roadmaps), and the dated calendar built on top of them (project plan) — or when one of them has become genuinely useful. Directory gating left these layers undiscoverable: agents stayed silent unless a layer folder was already on disk, so nobody ever mentioned the layer that would have helped. This spec replaces silence with bounded, well-timed invitations — each layer gets its moment, each invitation respects a clear answer, and no invitation ever becomes a nag.

## Current state

Minimal Configuration Gating (MC01) is implemented and frozen: directory presence governs every agent-initiated proposal, with a single discovery exception — once, right after VISION creation, the orchestrator proposes the project-plan layer, and on decline never raises it again unless a `roadmaps/` folder appears or the user initiates. Every other agent-initiated proposal fires only when its layer directory is already on disk.

**Observed behaviour (QA observation, 2026-08-23).** While testing the MC01 implementation on a real project running the minimal workflow (VISION.md + specs, no `roadmaps/`, no `approaches/`), the orchestrator — after the user committed a spec — spontaneously offered to set up the `roadmaps/` layer first, with no prompt step calling for it. The user judged this "hardly invasive" but preferred it not be mentioned at all. Strict prompt gating alone does not stop a model from volunteering a discovery-style solicitation outside any prompt step, so this spec bounds model initiative as well as prompt-step behaviour (the discovery initiative rule).

## Target state

Flag-only permission governance replaces directory gating everywhere. Folders are inert: no prompt step conditions any proposal on a layer folder being on disk. Three permission flags govern — one per kind, stored as literal tokens `never-ask-roadmaps`, `never-ask-approaches`, `never-ask-project-plan` (the calendar kind maps to `never-ask-project-plan`). A flag is pure permission ("MAY offer iff the Never flag is absent and the moment fires"), never a duty: the model may stay silent even when signals are present, and it judges both firing and first-vs-next wording.

Three smart discovery moments carry the offers:

- **Roadmaps moment (canonical at spec wrap-up step 14, evaluable wherever accumulation is noticed).** When specs accumulate without grouping, the orchestrator may offer the roadmaps layer. Illustrative signals (e.g.): (a) orphaned count — several specs belong to no roadmap; (b) connection strength — specs reference each other or share dependencies; (c) vagueness/epic-sized specs that invite grouping; (d) recency of the last No — a No declined recently in this conversation suppresses re-nudge. Example first-vs-next pair (model-judged, not verbatim): first — "Your specs are starting to form groups — want me to group them?"; next — "A few more ungrouped specs landed since you deferred — still want to hold off?".
- **Approaches moment (spec QA wrap-up step 14).** When a horizontal, project-wide decision recurs across specs — recurrence, contradictions between specs, re-litigation of a settled point — the orchestrator may offer to capture it under `approaches/`. Illustrative signals (e.g.): recurrence across specs, contradictions, re-litigation, recency of the last No. Example pair: first — "This decision keeps coming up — want to record it once?"; next — "It came up again in a new spec since you deferred — capture it now?".
- **Project-plan calendar moment (roadmap acceptance step 9, plus a post-VISION first-setup instance).** When ordering or timing language appears — an order inviting scheduling, when-questions, competing groupings — the orchestrator may offer the project plan (a dated calendar over roadmaps, elaborated via `projectplanner`). The post-VISION first-setup instance evaluates the same moment right after VISION creation, but VISION alone triggers nothing: with no scheduling signals yet it in practice rarely fires, which reconciles the old one-time proposal (replaced) with silence-by-default. Illustrative signals (e.g.): order inviting scheduling, when-questions, competing groupings, recency of the last No. Example pair: first — "You are talking about order and timing — want a dated plan?"; next — "New scheduling questions came up since you deferred — revisit the plan?".

Every discovery offer is a single salient marked Yes/No/Never block rendered under Layered voice (CM01): a plain-words picture first (what this is about, in ordinary language), a tight worked grounding next (why it matters here, with the concrete trigger), and a bolded close marking the decision asked — **Yes** (adopt now, route to `roadmap` / `approach` / `projectplanner`), **No** (defer; silent until genuinely new signals after conversational recency), **Never** (durable opt-out, written to `AGENTS.local.md`). First-vs-next wording under the same moment is model-judged (Q-A resolution).

Re-nudge rule: a No suppresses further offers at that moment until genuinely new signals appear after conversational recency — "recently in this conversation", never wall-clock, no fixed turn count. Genuinely new means new loose items, a new recurrence, or a newly accepted grouping — not a restatement of the same signal. A Never suppresses permanently for that kind (durable flag); deletion of the flag is the only resurrection, by user edit. User initiation is always served regardless of flags or recency.

Unconditional scanning: reading `VISION.md`, scanning `specs/`, scanning `roadmaps/`, fresh-reading `approaches/` stays unconditional everywhere — scanning is not proposing. The discovery initiative rule bounds offering: offers for the three optional layers fire ONLY at their three moments plus user initiation; volunteering a layer offer outside a firing moment is out of bounds. This closes the QA-observed gap.

## Observable surface

What the user sees: at most one salient Yes/No/Never block per moment firing, phrased in plain words first with the decision bolded; silence otherwise — no mention of skipped layers. What persists on disk in a managed project: `AGENTS.local.md` at the managed-project root carrying durable `never-ask-*` lines (one per declined-forever kind); the managed project's `.gitignore` gaining `AGENTS.local.md` on first Never-creation; an optional one-line link from the managed project's `AGENTS.md` (link-only-if-present — never created for the user). Yes/No answers write nothing and live in conversational memory only.

## QA

Illustrative frozen-fixture exercises (may-vary caveat is normative): on fixtures at two ages (mid-maturity — several orphan specs, no layers; full-maturity — roadmaps plus approaches present), exercise (i) spec QA wrap-up with a recurring horizontal decision → approaches Yes/No/Never block appears once; (ii) accumulated orphan specs → roadmaps block appears once; (iii) accepted roadmap with scheduling language → calendar block appears once; (iv) answer Never → delete fixture layers, re-run same signals → no block; answer No → re-run identical signals → no block, then introduce a genuinely new signal → block returns. Pass means shape/moment/bound compliance as judged by a human (three options present, offer only at its moment, No suppressed without new signal, Never suppresses permanently). Exact firing or non-firing on borderline signals may vary by run and is explicitly NOT a failure.

## Related specs

### Depends upon (if applicable)
- Layered Orchestrator Voice (CM01) — discovery offers render under its layered voice; this spec invokes it by name and adds no voice mechanics.
- Frozen-Fixture QA (CQ05) — illustrative exercises run through its harness; may-vary caveat preserved.

### Enables (if applicable)
None yet.

### Extends (if applicable)
- Approaches Directory (AP01) — extends only the capture boundary (flag-only permission replaces the directory condition); lazy creation, operations, and the explicit-confirmation hard rule are unchanged.

### Supersedes (if applicable)
- [MC01_directory_existence_gating](../minimal_configuration/MC01_directory_existence_gating.md) — full flag-only supersede: every directory-presence conditional in prompts is deleted and replaced by flag-and-moment governance. MC01's file stays frozen intact; this pointer is the only link.

### Constrains / constrained by (if applicable)
- Constrained by Spec Semantics (SO02) and Spec Readability (SO03) — prompt-visible behaviour plus preference files only; sentence-level legibility per readability bars.
- Constrained by Prompt Single Source of Truth (CQ04) — hand-rolled prompt deltas migrate into the generator unchanged when that work lands.

## Technical details

Gotchas for the implementation planner:

- **Layer-to-storage mapping.** Roadmaps layer → `roadmaps/` + `never-ask-roadmaps`; approaches layer → `approaches/` + `never-ask-approaches`; project-plan calendar → `PROJECT_PLAN.md` (built on roadmaps) + `never-ask-project-plan`. Folders are inert storage; flags alone govern permission.
- **Preference-store mechanics.** Yes/No are conversational/in-memory only and are never persisted anywhere — documented here only, never restated as prompt machinery beyond the offer-shape line. Never appends (lazily creating) the literal flag line in `AGENTS.local.md` at the managed-project root on first Never; one flag per kind. On first Never-creation the managed project's `.gitignore` gains `AGENTS.local.md` (file created if absent) — this describes managed-project runtime behaviour in prompt text only; this repo's own `.gitignore` and root are untouched. `AGENTS.md` link: if the managed project's `AGENTS.md` is present and lacks the line, append the one-line link sentence (`See AGENTS.local.md for durable opt-out flags.`); if absent, do NOT create `AGENTS.md`. All `AGENTS.local.md` / `.gitignore` writes occur only after Never confirmation — Never IS the confirmation for that write (sovereignty); the write routes through the confirmed-write path, never as a silent side effect.
- **Migration (MC01 → DM01).** DELETE every directory-presence conditional from all prompt variants (`If roadmaps/ …`, `approaches/ … or`, `If a roadmaps/ folder …`, `unless a roadmaps/ folder appears`); do not merely condition them on flags. MC01's file is frozen: zero content edits (supersede pointer lives here, not there).
- **Moment-to-prompt mapping.** Roadmaps moment canonical at spec QA wrap-up step 14 but evaluable wherever spec accumulation is noticed; approaches moment at step 14; calendar moment at roadmap acceptance step 9 plus the post-VISION first-setup instance (which in practice rarely fires — VISION alone triggers nothing). The `opencode/` variant has no orchestrator steps, so its three moments attach as directive-only embedded-twin subsections mirroring the existing embedded-twin pattern (cf. Spec-semantics verdict routing, Frozen-fixture QA, Layered voice twins).
- **First-vs-next judgement (Q-A resolution, recorded verbatim).** "First-vs-next wording under the same moment is model-judged: the spec gives no fixed strings; the example pairs above are illustrations only."
- **Folders inert (Q-B resolution, recorded verbatim).** "Folders are inert storage; flags alone govern permission — no prompt step conditions any proposal on a layer folder being on disk."
- **Recency conversational-only (Q-C resolution, recorded verbatim).** "Recency is conversational-only with no timestamps: 'recently in this conversation', never wall-clock; no fixed turn count. Genuinely new means new loose items, a new recurrence, or a newly accepted grouping."
- **Variant parity; no strengthening.** Every capability lands identically in all variants where the step or directive is present; `opencode/` twins stay in sync via sync notes. Flags are pure permission — "MAY offer iff the Never flag is absent and the moment fires" — never a duty; the model may stay silent even with signals present. Unconditional `Check with the spec subagent` sibling, landscape-scan lines, operations/conflict/deviation/stale-reference/lazy-creation bullets, and the explicit-confirmation hard rule stay verbatim.
- **Templates / SO01-convention check.** Stub-spec creation at roadmap acceptance and the inline file templates (`opencode/spec.md` file template, roadmap templates) gain no directory-gate text and need no discovery-moments line: templates untouched. No new template file is invented.
