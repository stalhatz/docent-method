---
code: DO01
size: small
modified_date: 2026-09-10
implemented_git_tag: specs/outward_docs/DO01_root_readme.md/implemented
approaches: [spec-semantics, planning-document-layers]
---

# Root front-door record as honest advertisement

## Introduction

A newcomer arriving at a public repository decides within minutes whether to keep reading: what is this system, who is it for, why was it built, and what separates it from neighbouring efforts. Without a short honest answer at the front door, that stranger must reconstruct the picture from internal deliberation records written for contributors, not for adopters — slow, misleading, and easy to abandon.

Project-locally, this repository already holds a preliminary internal vision record and a single-variant usage guide, but no root-level front door. Prior overlap review returned a no-overlap verdict: nothing existing serves the adopter-first advertisement job. This proposal fixes that gap with the smallest possible unit of change: one compact self-contained front-door record for the newcomer of today.

## Current state

There is no front-door record at the repository root: an external observer opening the project meets working trees, configuration, and variant material with no orienting advertisement.

An internal vision record exists, but it deliberates among alternatives and records working rules for contributors; it does not advertise to a stranger and is explicitly a draft for discussion rather than a promise.

A single-variant guide exists, but it serves an operator of one runtime only, describing installation, invocation aliases, permission shaping, and verification for that runtime. It answers how to run one variant, not what the whole system is or why it exists.

## Target state

A single living front-door record at the repository root serves the new adopter at this point in time. Its job is honest advertisement only, answering four questions in plain expanded words: what this system is, who it is for, why it was built, and what separates it from similar projects.

The record opens under a resolved product name with a resolved tagline directly beneath it: the name tells the stranger what the system is called, and the tagline tells in plain expanded words that this is a method for document-driven agentic development in which a person guides and the paper carries. Both wordings are sovereign user decisions dated 2026-09-10 and are fixed; later revisions keep them exactly unless a new sovereign decision supersedes them.

The record carries a resolved compact subset of three guiding ideas only — user sovereignty (the end user remains the final judge), horizontal-vertical separation (shared rules stay separate from project-specific detail), and use-what-you-need (adopt only what the task requires) — stated in compact wording that conveys character without teaching method. Selection is closed at these three; depth stays in the deliberation layers where it belongs.

The record holds to a short-screenful ceiling of about seventy lines, tolerance to seventy-five, readable end to end in about three minutes. Its presentation always includes at least a comparison table alongside bold emphasis and at least one citation to neighbouring work, so structure, stress, and provenance are visible on the page itself.

Its tone is confident but generous: it names neighbouring efforts, states the difference plainly, and never disparages. It advertises honestly what this system does differently rather than what others lack. Its center is document-driven development: documents are the main artifact, tracked in version history, defining in a structured, notional, human-understandable manner the history, state, and envisageable future of the project — via internal structure, spec and epic dependence, document hyperlinking, and rich metadata — in the opinionated shape of spec, epic/capability grouping, and project plan plus horizontal shared rules. The comparison names the same four neighbours only, with all further names kept as prose mentions, and gives the comparison teeth through two added lenses — what the document carries and how opinionated the shape is — stated as honest contrasts without disparagement. Continuity across sessions appears only as a secondary effect of well-kept documents, never as the center.

What stays out is everything operational and everything inward: stepwise installation, verification commands, per-role permission detail, capability-grouping detail, the full guiding-idea catalogue, and any pointer sending the reader into the internal document layers. The reader discovers deeper records on their own; the front door never routes them there.

The front door stays living and outside the coherence machinery: it is revised continuously as the project's public character evolves, carries no relation or freshness metadata, declares no dependency edges, and triggers no coherence checks in either direction. Minimal overlap governs throughout — the front door links to nothing inward and duplicates nothing inward; it restates only what an advertisement must restate to be intelligible alone.

No capability grouping hosts this work; the coherence effort is a constraint touchpoint only, recording the exclusion above. The unit stops at notional conciseness and independent legibility: one record, readable end to end, answering the four questions without leaving the page.

The record is formatted as standard flowing markdown: one flowing line per paragraph and per list row, with each table row kept to a single line. The reflow changes line breaks only; the rendered reading stays equivalent.

## Observable surface

What an external observer can see change is the front door itself: opening the repository, the observer finds the resolved product name as the title with its resolved tagline directly beneath as the opening emphasis, then a short advertisement of about seventy lines answering what the system is, who it serves, why it was built, and how it differs from named neighbouring efforts, followed by a compact statement of three guiding ideas — end-user final judgement, separation of shared rules from project detail, and adopting only what is needed.

The observer also sees the required presentation on the page: the document-driven center stated plainly — documents as the main artifact carrying history, state, and envisageable future in the opinionated spec, epic/capability, and plan shape plus horizontal shared rules — plus a comparison table over the same four neighbours with two added contrast lenses — what the document carries and how opinionated the shape is — alongside bold emphasis marking the key claims and at least one citation acknowledging neighbouring work, all in a confident but generous voice that states difference without disparagement. Continuity, where mentioned, appears only as a secondary effect, never as the center. Further names appear as prose mentions only, never as new table rows.

The observer also sees what is absent: no installation recipes, no verification commands, no permission tables, no capability-grouping detail, no full catalogue of guiding ideas, and no inward pointers of any kind. The record reads end to end in minutes, with each sentence legible from the page alone.

## QA

The exercise enabling good user judgement is a cold reading over the real record: a reader with no prior project contact reads the front door once in about three minutes and states in their own words what the system is, who it is for, why it exists, and how it differs — and reports any sentence that required outside context, any missing answer among the four, any missing presentation element among table, bold emphasis, and citation, any guiding idea beyond the resolved three, any table row beyond the resolved four neighbours, or any disparaging note in the generous comparison.

Closure follows the documentation verdict: explicit precise agreement on the wording itself, never an interactive product walkthrough. The cold-reading exercise informs that agreement but does not substitute for it; mechanical presence checks beneath are necessary but explicitly insufficient, because no listing judges legibility.

## Open questions

All resolved by user decisions on 2026-09-10 (sovereign, honoured exactly):

1. **Principles subset — resolved as Option A.** User sovereignty, horizontal-vertical separation, use-what-you-need, in compact wording. No further selection open.
2. **Length ceiling — resolved as Option A, revised sovereign 2026-09-10 (A1).** Short screenful of about seventy lines, tolerance to seventy-five, readable in about three minutes. Deliverable must include at least a table plus bold emphasis and at least one citation.
3. **Tone of separation — resolved as Option A.** Confident but generous: name neighbours, state difference without disparaging, honest advertisement.
4. **Product name and tagline — resolved sovereign 2026-09-10.** Product name is Docent Method; tagline is "A method for document-driven agentic development" with the companion clause "a person guides, the paper carries." No further naming open.
5. **Comparison-table enrichment — resolved sovereign 2026-09-10 (A1, revised sovereign correction 2026-09-10).** Same four neighbours only, with two added contrast lenses giving the comparison teeth: what the document carries and how opinionated the shape is. No new rows; further names stay as prose mentions only. Generous tone holds: honest contrasts, no disparagement. Memory-persistence framing is purged from the table; continuity may appear in prose only as a secondary effect, never as the center.
6. **Deliverable formatting — resolved sovereign 2026-09-10 (B).** Whole file reflows to one flowing line per paragraph and per list row in standard markdown, with each table row kept to a single line. Rendered output stays equivalent; this one change shows as a full-file rewrite in the diff.

## Related specs

### Depends upon (if applicable)

None — the internal vision deliberation and the no-overlap verdict are prior user decisions, not pending work.

### Enables (if applicable)

None yet — future outward-facing records would extend the category this spec opens.

### Extends (if applicable)

- [SO01_spec_directory_organization](../spec_organization/SO01_spec_directory_organization.md) – Spec Directory Organization (SO01) fixed where specs live by category; this spec opens a new outward-facing category under that convention.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [SO02_spec_semantics_prompt_imposition](../spec_organization/SO02_spec_semantics_prompt_imposition.md) – Spec-Semantics Prompt Imposition (SO02) supplies the documentation verdict governing closure here: explicit precise agreement only.
- [SO03_spec_readability_prompt_imposition](../spec_organization/SO03_spec_readability_prompt_imposition.md) – Spec Readability Prompt Imposition (SO03) supplies the readability bar this front door must meet: low-context opening, notional prose, expanded plain words, self-contained claim.
- [DC01_relation_graph](../document_coherence/DC01_relation_graph.md) – Relation Graph (DC01) is a constraint only: the deliverable stays outside its edge and freshness machinery by explicit exclusion, partially answering its managed-document question; no hosting, no duplication.

## Technical details

- **Deliverable location.** The record is the root file at `/home/stalhatz/Dev/agents/README.md`, delivered at 52 lines under the prior 40–60 ceiling (title `# Docent Method`, tagline as below). The A1 revision enriches its comparison table and reflows its line breaks, taking it to about seventy lines under the new ceiling below.
- **Internal sources consulted, never linked.** The preliminary vision draft at `/home/stalhatz/Dev/agents/VISION.md` (57 lines: portable agentic development system across `opencode_agentic/`, `opencode/`, `pi/prompts/`; continuity, traceability, consistency; positioning against GitHub Spec Kit, BMAD-METHOD, Kiro, OpenSpec, Tessl, `agents.md` plus PRINCE2 ancestry; 7 core principles; working rules; scope; future directions) supplies source claims. The variant guide at `/home/stalhatz/Dev/agents/pi/README.md` (93 lines: install, usage aliases, permission table, test, porting notes, skills) demonstrates what the front door must not become. Neither path, nor `PROJECT_PLAN.md`, `roadmaps/`, `specs/`, `approaches/`, `plans/`, appears in the deliverable.
- **Exclusion list (exact).** No links to `VISION.md`, `PROJECT_PLAN.md`, `roadmaps/`, `specs/`, `approaches/`, `plans/`; no install steps (`pi install …`, alias blocks); no test commands (`npm test`, `node test.cjs`); no permission tables (`PERSONAS` matrix); no roadmap detail (sequencing, groupings); no deep principle catalogue (all 7 principles verbatim, working-rules detail).
- **Category and code.** No readme or outward-docs category exists. Proposed: new category `DO` (outward docs), directory `specs/outward_docs/`, file `specs/outward_docs/DO01_root_readme.md`, code `DO01`. Justification: placing under Document Coherence (DC) would drag a living advertisement into edge and freshness duties, contradicting the living-outside decision and the user's no-inward-links stance; placing under Spec Organization (SO) would misfile an adopter advertisement as spec mechanics; placing under Communication (CM01's category) would confuse agent voice with repository presentation. A new atomic category preserves minimal overlap and leaves room for future outward records without polluting vertical categories.
- **Spec-organization registry note.** The category table in Spec Directory Organization (SO01) predates Communication (CM) and this proposal; on acceptance, its table gains the `DO → outward_docs` row alongside the missing `CM` row.
- **Roadmap hosting.** None. Candidate host `roadmaps/RM02_document_coherence.md` is explicitly rejected as host; it remains a constraint touchpoint only via Relation Graph (DC01) exclusion above.
- **Living versus frozen.** The spec follows normal managed-spec versioning (`modified_date`, git history). The deliverable does not: no frontmatter, no `modified_date`, no relation edges, no stamps, no changelog inside the file — history lives in git alone. Continuous revision of the deliverable needs no new spec; substantive repositioning does.
- **Resolved user decisions 2026-09-10 (exact checks).** Principles subset locked to three: user sovereignty, horizontal-vertical separation, use-what-you-need, compact wording. Length ceiling revised sovereign 2026-09-10 (A1): about seventy lines total for `/home/stalhatz/Dev/agents/README.md`, tolerance to seventy-five, read time about three minutes. Presentation must contain at least one Markdown table (five-column neighbour comparison per the table design below), at least one bold span, at least one citation (link or named reference to neighbouring work). Tone check: names neighbours, states difference, no disparaging language. All other constraints hold: four questions, three-principle subset, table plus bold plus citation present, confident-generous tone, zero inward links, living outside the coherence machinery.
- **Resolved product name and tagline 2026-09-10 (exact checks, sovereign).** Title at `/home/stalhatz/Dev/agents/README.md` line 1 is exactly `# Docent Method`. Tagline at line 3 is exactly `**A method for document-driven agentic development** — a person guides, the paper carries.` Prior delivered length was 52 lines under the prior 40–60 ceiling. Collision-screening rationale: alternatives Docket, Charter, Mandate, Brief, Logbook, Steward, Docugate, and Segate were all killed for same-niche swarms; Docent Method survives with only a distant-field academic homonym in health research.
- **Comparison-table design 2026-09-10 (A1, revised sovereign correction 2026-09-10, exact verbatim for the builder).** Five columns with headers exactly `| Neighbour | Its focus | What the document carries | How opinionated the shape is | What we emphasise instead |`. Four rows only, each kept to a single line in `/home/stalhatz/Dev/agents/README.md`, cell wording exactly as below. No new rows; `Tessl` and the `agents.md` format stay as prose mentions outside the table. Tone is generous throughout: honest contrasts over document roles only, no disparagement; memory-persistence framing is purged, continuity only as a secondary prose effect:
  - `| GitHub Spec Kit | constitution plus staged workflow | constitution plus staged briefs carrying stepwise intent and phase state | strongly shaped sequence with fixed constitution plus staged phases | document meaning first, not phase scaffolding |`
  - `| BMAD-METHOD | role simulation with file handoffs | role records plus handoff files carrying agent-to-agent task state | strongly shaped role files with prescribed handoffs | shared principles kept apart from project detail |`
  - `| Kiro | spec-native workspace with hooks | workspace specs plus steering notes carrying workspace state and hook context | workspace-bound shape tied to integrated workspace and hooks | portable git-tracked documents travelling across runtimes |`
  - `| OpenSpec | change proposals for codebases | change proposals carrying proposed delta plus archived history | lightly shaped proposal centred on a single change | whole history, state, and envisageable future, not a single change alone |`
- **Deliverable formatting 2026-09-10 (B, exact check).** The whole of `/home/stalhatz/Dev/agents/README.md` reflows to one flowing line per paragraph and per list row in standard markdown, with no hard-wrapped short clauses; each table row stays one line. Rendered output stays equivalent; the diff for this one change shows as a full-file rewrite.
- **Size rationale.** `size: small` — one short record, one notional unit answering what the advertisement is; minimization stops at notional conciseness (the what-is-this question stays concisely answerable) and independent legibility (readable without leaving the page).
