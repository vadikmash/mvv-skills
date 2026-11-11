---
name: split-tickets
description: Break a spec, plan, large ticket or the current discussion into several small vertical-slice tickets, each shippable on its own and sized for one agent session, with the blocking order between them recorded. Use when the user asks to split, break down or decompose work into tickets, or to plan how a spec gets built. For filing a single ticket use create-ticket; for implementing one use solve-ticket.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Split into Tickets

Turn one piece of work into **tracer-bullet** tickets: each cuts a thin path through every layer it needs and can be built, verified and merged alone.

## 1. Gather the source

Work from the spec, plan or ticket the user points at, fetched in full with its comments, or from the conversation so far. Read the code it touches, unless you already have, and use the project's own vocabulary in titles and descriptions.

Look for **prefactoring**: a change that makes the real work easy. It becomes the first ticket.

## 2. Draft the slices

Each ticket satisfies all of these:

- **Vertical**: it delivers one end-to-end behaviour through every layer involved (schema, API, UI, tests). A ticket that covers a single layer gets merged with the neighbour that makes it demonstrable.
- **Verifiable alone**: when it is merged, something new can be demonstrated or checked.
- **One session**: an agent starting fresh can finish it without running out of context. Split a slice that is too large into thinner vertical slices.
- **Blocking edges declared**: the tickets that must be done before it can start. A ticket with none can start now.

**Every acceptance criterion in the source is covered.**

- A criterion one slice can satisfy goes into that ticket.
- A criterion that needs several slices is split into parts, one per ticket, each saying which part it covers.
- A criterion that must hold throughout ("existing behaviour unchanged") is repeated in every ticket it constrains, marked as an invariant.
- A source with no criteria gets them derived from its stated behaviour, marked as derived, and shown in step 3.

A criterion left without a ticket means a slice is missing.

**A wide refactor is the exception to vertical slicing.** One mechanical change that breaks call sites across the codebase (renaming a column, retyping a shared symbol) cannot land as a thin slice. Sequence it as expand, migrate, contract:

1. **Expand**: add the new form beside the old, so nothing breaks.
2. **Migrate**: move call sites over in batches sized by how many each touches (per package or directory), one ticket each, all blocked by the expand.
3. **Contract**: remove the old form, blocked by every migrate ticket.

When the batches cannot each stay green alone, they share an integration branch and all block one final integrate-and-verify ticket.

## 3. Check the breakdown with the user

Show a numbered list. For each ticket: its title, what it delivers, and what blocks it. Then show the **frontier** (the tickets with no blockers, which can start now and in parallel) and where the tickets will be published: the tracker and project, or a directory of files.

Ask whether the granularity is right, whether each blocking edge is real, and what to merge or split. Repeat until the user approves. That approval is the go-ahead to publish.

## 4. Publish

Create the tickets in dependency order, blockers first, so each can reference the real ids of what blocks it.

- **A tracker**: one issue per ticket. Follow the `create-ticket` skill for the tracker's required fields, issue type, pitfalls and the drafting disclosure, and find those required fields before creating the first issue; the step 3 approval stands in for its preview. Use the tracker's native blocking relation where it has one. When the source was an issue, make each ticket its sub-issue and leave the source itself unedited and open.
- **Files**: one per ticket, `<NN>-<slug>.md`, numbered in dependency order, in a `tickets/` directory beside the spec file, or `docs/tickets/<feature>/` when there is no spec file.

Each ticket has these sections:

```markdown
## What to build
The end-to-end behaviour this ticket makes work, from the user's point of view.

## Context
The decisions, contracts and test seams from the source that apply to this ticket, quoted, plus a link to the source.

## Acceptance criteria
- [ ] <an observable behaviour someone could check by running the software>

## Blocked by
<ticket ids, or "Nothing: can start now">. Leave this section out when the tracker holds the blockers as native links.
```

Describe behaviour and contracts. File paths and code go stale before the ticket is picked up and stay out, except a prototype snippet that pins a decision down more exactly than prose, trimmed to the part that carries the decision.

After publishing, re-read each ticket and confirm its blockers point at real ids. Give the user the list of tickets with their links or paths, and the frontier.

**Done** when every acceptance criterion from the source is covered as above, every ticket's blockers resolve, and the user has the list.
