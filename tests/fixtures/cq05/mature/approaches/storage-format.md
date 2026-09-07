# Storage format

`todo.json` holds a plain array. Each item:

- `id` — number, assigned in order from 1.
- `title` — string.
- `tags` — array of strings (may be empty).
- `due` — date string or null.
- `done` — boolean.

Readers ignore fields they don't know, so older copies stay readable.
