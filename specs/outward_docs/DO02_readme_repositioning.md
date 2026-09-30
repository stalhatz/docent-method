---
code: DO02
size: small
maturity: 10
modified_date: 2026-09-29
approaches: [spec-semantics]
implemented_git_tag: specs/outward_docs/DO02_readme_repositioning.md/implemented
---

# Root README repositioning

## Introduction

Any repository's README must advertise honestly what the product actually is, because a stranger decides within minutes, from the claims on that page, whether the project is for them. This repositioning re-centred the README on what motivates the method itself: the fundamental tradeoff in LLM-based development between automation and design — the more we qualify what we want to create, the less we can automate its creation, and design must be expressed because intention cannot be inferred. The method's answer is presented plainly: document-driven development is where the user and team meet the automated system halfway. The README then states the method's six principles, its document types, and the two situations that call for it, replacing an earlier README that advertised a finished, install-nothing product the project had since outgrown (that earlier record is specified by Root front-door record as honest advertisement (DO01), its frozen title).

## Current state

The README now reads as one short advertisement: title, tagline, the tradeoff argument, the bridge sentence, six principles, document types, two use cases, three guiding ideas, the disclaimer, and the closing line. It deliberately does NOT compare itself with neighbouring methods and makes no runtime or installation claims — no differentiation and no operational claims stand on the page. That silence is a deliberate sovereign decision, not an omission: the differentiation work is deferred to a future version of the README, to be written after study of the neighbouring methods; the material it would reuse stays recorded in DO01's history.

## Target state

The record, in its repositioned form, reads in this order:

- **(a) Tradeoff opening.** It opens, in the author's voice, with the tradeoff argument as a blockquote: automation versus design, illustrated by the four-word "reddit clone" prompt against any innovation that must express how it affects every part of the program, closing on design must be expressed; intention cannot be inferred. A bridge sentence follows outside the quote: document-driven development is an answer where the user and team meet the automated system halfway.
- **(b) Six principles** of document-driven development as bold bullets: documents carry structured context; documents are part of the repository, versioned just like code; documents hold relations (dependency, supersession) expressed in metadata; documents carry a prescriptive and a descriptive role; documents use a familiar hierarchy with explicit semantics (project plan → roadmaps → specs); document meaning is explicit, not a retrieval or memory system.
- **(c) Document types.** Spec, roadmap, project plan, horizontal rules, project vocabulary — the vocabulary record serving both as a human-readable glossary and as a constraint on vocabulary drift — and a VISION.md holding vision, scope, and guiding principles. A hyperlinking-and-metadata paragraph states how hyperlinks and glanceable file metadata quiet the structure in place.
- **(d) Two use cases** grounding who it is for: needing a document trail (audit, handover, reconstruction — git provides it for free) and wanting code and design in one history (LLM-based development forces the two together, so decisions, done, and remaining read at one version).
- **(e) Three guiding ideas** — user sovereignty, horizontal-vertical separation, use-what-you-need — with the most opinionated idea named after them: documents, not chat history, drive the work, differentiating explicit context creation via user decisions from methods that try to create context automatically.
- **(f) Disclaimer.** One applied-exploration line: the project is worked on in the open, and is itself bootstrapped and developed using the Docent Method.
- **(g) Closing.** The document discipline is eased into at the reader's own pace — a structure to grow into, not a wall to climb first.

As a statement of current authority, this repositioning supersedes the corresponding frozen decisions of DO01: the tagline's companion clause, the comparison-table presentation requirement, and the citation requirement. Those choices remain recorded in DO01 as reusable history; the page here is the authority.

## Observable surface

A cold reader meets, in reading order: the frozen title; a simplified bold tagline naming a method for document-driven agentic development; the tradeoff blockquote ending on expression over inference; the halfway bridge; six bold principles ending on explicit meaning; the document types with vocabulary-as-drift-constraint and the metadata paragraph; the two use cases with the closing line about documents the reader already writes; the three guiding ideas and the documents-not-chat-history paragraph; the bootstrapping disclaimer; and the closing invitation to grow into the structure. Nothing on the page names a runtime, a command, an installation step, or a neighbouring project.

## QA

This is a documentation change: per the Spec Semantics theme's verdict, closure is explicit precise agreement on the wording — given through the user's own hand-edited final text, which is the authority for this record. The informing exercise is a cold reading by a reader with no project contact, reporting in their own words what the method is, who it is for, and why it exists, plus any sentence that oversells or undersells. Mechanical checks the cold reading accompanies (necessary, insufficient on their own): the title is verbatim DO01-frozen; the three guiding-idea bullets are verbatim; no inward links (the authorial VISION.md document-type bullet names a document kind, not a path); no commands; no comparison table; plain-language register.

## Open questions

None. All decisions are closed; the wording is the user's hand-edited final text. Maturity is set to 10 on that same ground: the deliverable is implemented and nothing remains to decide.

## Related specs

### Extends

- [DO01_root_readme](./DO01_root_readme.md) — the deliverable remains the README record DO01 opened, repositioned above DO01's own supersession clause.

### Depends upon

None held. CQ06 was at this spec's origin the supplier of the two-runtime product fact that motivated the original drafting, but the repositioned page names no runtimes and makes no installation claims, so the dependency no longer holds for this spec's present content; CQ06 matters here only as history.

### Constrained by

- [Spec Semantics](../../approaches/spec-semantics.md) — supplies the documentation verdict: explicit precise agreement on wording.

### Deferred successor (stub mention)

A future spec, to be elaborated, will carry the README's differentiation against neighbouring methods, once the user studies them; its design is not recorded here.

## Technical details

- **Deliverable.** The root `README.md`, 48 lines, as delivered.
- **Superseded DO01 elements.** Tagline companion clause (`— a person guides, the paper carries.`); the five-column comparison table with its two added lenses; the at-least-one-citation requirement; the one-flowing-line-per-paragraph formatting (now bullets and bold, the old line ceiling gone with the shape).
- **Deferral.** Differentiation, runtime mention, and installation mention are deliberately absent pending a future spec; the reusable wording (table design and rows, comparison passages) stays recorded in DO01's history.
