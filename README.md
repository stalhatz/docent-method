# Docent Method

**A method for document-driven agentic development** — a person guides, the paper carries.

This repository holds a portable agentic development system that turns a general-purpose LLM assistant into a disciplined team. Role-separated prompts and small analysis skills carry one shared methodology, encoded the same way for several different runtimes, so the way you work stays familiar wherever you choose to run it.

Documents are the main artifact here, tracked in git, defining in a structured, notional, human-understandable manner the history, state, and envisageable future of the project. Each document carries internal structure, declares dependence on its spec and epic, links to its neighbours through plain hyperlinks, and records rich metadata about what it is and where it stands.

The shape is opinionated on purpose: a spec states intent, an epic or capability grouping gathers related specs, and a project plan plus horizontal shared rules hold direction and common ground. Shared rules stay apart from project detail, so principles stay stable while the work itself changes.

A spec holds intent in words a newcomer can read without running anything, while its history shows how that intent changed and why. An epic or capability grouping gathers the specs that belong together, so related intent stays findable as one body rather than scattered notes.

Hyperlinking does the quiet work of holding the whole together, letting each document point to the spec it refines, the epic it belongs to, and the plan it advances. Rich metadata names status and place in a glanceable form, so state is visible without opening every file.

You read the document to know where things stand, you write the document to move things forward, and the assistant does the same beside you. The method stays small by choice, with a handful of document kinds, a few clear roles, and conventions you can adopt piecemeal.

Each record states what came before and what comes next, so history and envisageable future sit beside present state on the same page. Internal structure, dependence, links, and metadata keep that picture navigable without tribal knowledge.

Horizontal shared rules record the approaches every document may reuse, without repeating them in each project file. Vertical project detail then stays local, versioned, and free to evolve while the shared ground holds steady.

## Who it is for, and why it exists

It is for developers and small teams who hand work across sessions, tools, or teammates and want the thread of intent to survive each handoff without retelling the whole story. It suits people who would rather read a short decision record than replay a long conversation to find what was agreed.

It also welcomes newcomers who join a project midstream and need a quick honest entry point that explains what matters without demanding they absorb everything at once. A new reader can trace history, current state, and envisageable next steps from the documents alone, following structure, links, and metadata rather than asking for a tour.

It fits solo builders who want their future selves to inherit a legible trail, and reviewers who want to judge a decision from the page alone. It fits teams that prefer small habits over heavyweight process, adopting one record at a time and letting the collection grow.

Conversational building forgets, scope creeps silently, and quality rests on prompt luck. Versioned documents answer that with traceability to working code, explicit structure and dependencies, and consistency from shared rules applied everywhere.

Decisions stay readable, reviewable, and reusable long after the chat that produced them has closed, because the record itself is the work. Plans written this way stay honest because each document declares what it depends on and what it points toward.

When intent shifts, the edit lands in the document where everyone can see it, diff it, and discuss it. The future stays envisageable rather than speculative, because each step names its predecessors and its successors.

Continuity across sessions follows as a secondary effect of well-kept documents, never as the goal itself. The result is calmer collaboration: less re-explaining, fewer lost choices, and a record that lets each session start from understanding instead of from scratch.

The paper carries what the chat cannot.

## What makes it different

It shares its premise with the recent wave of document-first efforts, and learns from them openly. Its emphasis is its own: what each document means comes first, carried through structure, dependencies, links, and metadata in the opinionated shape of spec, epic or capability grouping, and plan plus horizontal rules.

There is nothing to install beyond prompts and conventions you can adopt piecemeal, and the comparison below makes the contrast concrete across four neighbours. The two lenses in the table give the comparison its teeth: what each document carries, and how opinionated its shape is.

| Neighbour | Its focus | What the document carries | How opinionated the shape is | What we emphasise instead |
|---|---|---|---|---|
| GitHub Spec Kit | constitution plus staged workflow | constitution plus staged briefs carrying stepwise intent and phase state | strongly shaped sequence with fixed constitution plus staged phases | document meaning first, not phase scaffolding |
| BMAD-METHOD | role simulation with file handoffs | role records plus handoff files carrying agent-to-agent task state | strongly shaped role files with prescribed handoffs | shared principles kept apart from project detail |
| Kiro | spec-native workspace with hooks | workspace specs plus steering notes carrying workspace state and hook context | workspace-bound shape tied to integrated workspace and hooks | portable git-tracked documents travelling across runtimes |
| OpenSpec | change proposals for codebases | change proposals carrying proposed delta plus archived history | lightly shaped proposal centred on a single change | whole history, state, and envisageable future, not a single change alone |

Each of these is a serious effort worth studying; this system simply chooses documents, separation, and optionality as its centre, as surveyed in works such as [GitHub Spec Kit](https://github.com/github/spec-kit) alongside BMAD-METHOD, Kiro, and OpenSpec. Where others bundle tooling, workspaces, or proposal machinery, this method stays with prose, principles, and small habits that leave your setup untouched.

Neighbours such as Tessl and the agents.md format solve adjacent problems well, and this method borrows their lessons while holding its own line. Some neighbours carry stepwise intent and phase state, role records and handoffs, workspace state and hook context, or a single proposed delta with its archive.

This method carries instead the whole history, state, and envisageable future of the project, in documents that know their place through internal structure and explicit dependence. Attention stays on meaning first, and the sense of picking up where you left off arrives on its own.

Borrowed lessons stay welcome here, whether they come from staged workflows, role files, workspace hooks, or change proposals. What stays constant is the paper in front of you, carrying history, state, and envisageable future in words anyone can read.

Open a spec to declare intent, gather related specs under an epic when the shape emerges, and let the plan name what the future should hold. Keep shared rules apart, link generously, and let git version what you decided.

## Three guiding ideas

- **User sovereignty:** the end user remains the final judge. Agents research, propose, and execute, but only the user decides.
- **Horizontal-vertical separation:** shared rules stay apart from project detail, so principles stay stable while the work itself changes.
- **Use-what-you-need:** adopt only what the task requires, from a single decision record to the fuller methodology, at your own pace.

Together these ideas keep authority with the person, stability with shared rules, and effort proportional to the task at hand. **Documents, not chat history, drive the work** — and you are invited to take what is useful, compare freely with neighbours such as Tessl and the agents.md format, and keep whatever earns its place.

There is no lock-in to argue with and no ceremony to learn first; attention stays on the document in front of you and the decision it needs. If that sounds like enough, open a record and begin; the method meets you where you are and grows only as far as you ask it to.
