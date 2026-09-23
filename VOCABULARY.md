# Project vocabulary

This file is the normative record of one agreed name per recurring working idea; it is a consistency anchor, not a language replacement — everyday prose stays the default, and each agreed name is used only where that recurring idea is meant, expanded in plain words on first use.

Each idea earns one row holding its canonical term, a definition of one to three sentences stating what the idea is and when the term applies, and an optional single definition link where an authoritative definition already exists, else none; rows accrue only through user-confirmed capture where only the orchestrator proposes and only the user confirms, one-off terms and ordinary prose never earn rows, and there is no cross-project import.

Upkeep defaults to incremental upkeep as documents are touched, maintaining agreed names plus enriching rows on a best-effort basis with no completeness claim, versus an evoked pass on explicit user invocation in which the orchestrator works through all project documents proposing new rows plus agreed-name substitution, each user-confirmed per row and per edit with no silent sweep; agreed-name substitution with no meaning change is permitted in every document including already-implemented specs, user-confirmed per edit, with history in version control.

The evoked full-revision and interactive-normalization pass lives in the `project-vocabulary` skill, run by the orchestrator only on explicit invocation.

| Canonical term | Definition | Definition link |
|---|---|---|
| roadmap | A roadmap groups and orders the specs that enable one internally coherent capability, making their dependencies and order explicit and justified; specs may belong to several roadmaps. The same grouping was also called an "epic" or a "capability grouping". | ./VISION.md |
| managed project | A project whose approaches, specs, roadmaps, and plans are produced and maintained by the shipped agent prompts. Documents of this repository itself are "meta-*"; documents of such projects are "managed-*". | ./approaches/meta-managed-separation.md |
| variant | A variant is one complete encoding of the same method — same roles, workflows, and artifacts — in a runtime's native idiom (today: the orchestrated opencode tree and pi). The redundant phrase "variant tree" and bare "trees" where the encoding is meant collapse to "variant". | ./approaches/runtime-idiom-parity.md |
| capability sourcing ladder | Source every capability in strict order: (a) what the runtime already provides, (b) a popular well-maintained plugin, (c) shipped code; descend a rung only when the rung above cannot serve. The outlier "capability ladder" folds in. | ./VISION.md |
| orchestrator | The only role allowed to talk to the user; all other agents relay questions and proposals through it. The variant name "coordinator" retires. | ./VISION.md |
| variant parity | A capability counts as existing only when present in all variants, each implementing it in its runtime's native idiom; parity covers the method's roles, workflows, and artifacts, never a runtime's feature list. "Method parity" is an alternate name — "method-level" stays legitimate where contrasted with feature-list parity. | ./VISION.md |
| cross-variant rollout tax | Every capability must be hand-carried and hand-synced across all variant prompt trees; that recurring extra cost is what CQ04's single-sourcing eliminates. Formerly named "variant-parity tax", "sync tax", "copy tax", "2-copy sync tax". | ./roadmaps/RM01_code_quality.md |
| frozen document | An implemented spec's content is frozen: never rewritten to satisfy a living document, never retrofitted; frontmatter/indexing metadata may still be updated, and coherence propagation stops at it. | ./VISION.md |
| branch-commit mode | The versionner mode for commits made on a spec's branch before landing: they carry no version bump and no freeze, while ordinary commit formatting and staging rules still apply — covering all pre-landing branch work, interactive or CI-authored. Formerly named "session-commit mode", now retired to history with the generalisation to all branch work. | ./specs/versioning/VS02_spec_branch_landing.md |
