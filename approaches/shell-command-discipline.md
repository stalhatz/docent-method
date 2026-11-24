---
modified_date: 2026-11-24
---

# Shell Command Discipline

## Principle

Every shell tool call issues **one command**. Agents never chain commands — not with `&&`, `;`, `||`, pipes, command substitution, or redirects. This is **absolute**: there is no exception for a chain whose subcommands are all individually on the allowlist, and no exception on the grounds that the subcommands are harmless or that chaining is convenient.

### Why (rationale)

The rule exists because of how runtime shells enforce permissions. OpenCode V2's shell scanner splits a compound command into separate permission checks, so a denial on any one subcommand fails the whole command with an opaque `Permission denied: shell` error that the agent then misattributes — it cannot see which check refused, and so diagnoses the wrong subcommand or its own command construction. Under V1, the matcher saw only the whole command string and left trailing subcommands unchecked, so a chain could carry later commands past the permission surface; the rule should have held for V1 subagents from the start. Both defects are the same consequence of letting one tool call contain more than one independently-permissioned command.

The remedy costs little. An agent that needs to carry output from one command into another can use a temp file, and an agent will find its way around bash. The rule binds the tool-call boundary, not the agent's ingenuity: each call is one command whose permission outcome is attributable to the command the agent actually issued.

### Scope

A **horizontal principle** (per VISION principle 5, horizontal–vertical separation): it governs how every role in every runtime variant issues shell commands, independent of any particular spec or task.

It governs **the shape of a single tool call** — one command, no chaining — and does not govern **which commands a role may run** (that is the permission surface; the git-write class belongs to [versioning](versioning.md)) nor **how a many-step task is sequenced**: an agent may issue as many separate tool calls as the task needs. It is a meta-decision about this system's own prompt surface, consistent with [meta-managed-separation](meta-managed-separation.md)'s distinction between meta-* and managed-*; it is embodied in each shipped agent prompt and imposes no consult-and-comply duty on any prompt.

## Objectives

- Keep each shell tool call to one command: never chain with `&&`, `;`, `||`, pipes, command substitution, or redirects.
- Apply the rule absolutely: no exception for chains whose subcommands are all on the allowlist.
- Keep permission failures attributable: one command per call means a denial concerns exactly the command issued, with no opaque `Permission denied: shell` produced by a hidden subcommand check.
- Keep trailing subcommands from escaping the permission surface — the V1 failure the rule closes.
- Carry data between commands with temp files instead of pipes, substitution, or redirection.
- Embody the rule in every shipped agent prompt, in every runtime variant, keeping variant trees byte-identical where a frozen-fixture harness requires it.

## Hypotheses

- Permission failures are attributable when a tool call holds exactly one command; the opaque error arises from splitting a compound command across checks, not from any single command.
- Temp files substitute for pipes, substitution, and redirection as a way to move input between commands, so the rule costs the agent no capability — an agent will find its way around bash.
- An absolute rule is cheaper to follow and check than one with exceptions, because deciding whether every subcommand is allowlisted is itself the chain-inspection the rule exists to avoid.
- Applying the rule uniformly across variants preserves the byte-identity a frozen-fixture harness enforces; a prompt-level rule embodied in each tree keeps the variants in step.

## Evidence

- Founding decision of this theme — the user's explicit confirmation of 2026-11-24, recorded verbatim:
  > "Run one command per tool call. Do not chain with `&&`, `;`, `||`, pipes, command substitution, or redirects."

  Its absolute qualifier, from the same confirmation: no exception for chains whose subcommands are all on the allowlist.
- Rationale the user gave, recorded here as evidence only: agents can use tmp files to move input between commands, and an agent will find its way around bash; OpenCode V2's shell scanner splits compound commands into separate permission checks, so a denial on any one subcommand fails the whole command with an opaque "Permission denied: shell" error the agent misattributes; and the rule should have held for V1 subagents from the start, because V1 matched only the whole command string and left trailing subcommands unchecked.
- First application, recorded here as evidence only: the rule was added as a "Shell command discipline" section to all 12 agent prompt files in both `opencode_v2/` and `opencode_agentic/`. The V1 tree was included to preserve the byte-identity the frozen-fixture harness enforces; all four test suites pass.
