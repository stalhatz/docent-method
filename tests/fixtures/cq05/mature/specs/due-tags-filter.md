# Due / tags / filter

Elaborated from `roadmaps/plan.md` steps 1–2.

- `add` accepts repeatable `--tag <t>` and one `--due <date>`.
- `list` accepts `--tag <t>` and shows only matching items.
- List lines show tags in `[brackets]` and due dates as `(due <date>)`.
- Unknown flags exit non-zero; behaviour is deterministic, no dependencies.
