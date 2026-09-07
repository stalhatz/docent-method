# To-do toy (Mature age)

Full-maturity moment: CLI code plus specs plus roadmaps plus plans plus
approaches (storage-format approach) plus full docs. Approaches appear
only here: creation/plan moments don't need them; the spec-from-rich
moment does.

Usage:

  node todo.js add <title> [--tag <t>] [--due <date>]
  node todo.js list [--tag <t>]
  node todo.js done <id>

State lives in `./todo.json` next to where you run it.
See `docs/usage.md` and `docs/storage.md` for examples.
