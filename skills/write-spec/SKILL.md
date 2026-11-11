---
name: write-spec
description: Turn what has already been discussed and decided into a written spec - problem, solution, user stories, acceptance criteria, decisions, out of scope - saved as a file or a tracker issue. Use when the user asks to write up, capture or spec out a feature or change, typically after a grilling or design discussion and before splitting it into tickets. A change small enough for one ticket needs only create-ticket.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Write a Spec

Synthesise; the interviewing is already done. Everything in the spec comes from the conversation, the codebase, or a linked source. A gap goes under **Open questions**, where the user can see it. When more than a few open questions would block the Solution or Decisions sections, stop and offer the `grilling` skill first.

**Autonomous** below means a calling skill said to run unattended, or nobody is there to answer.

## 1. Ground it in the codebase

Read the area the work touches, unless you already have. Use the project's own vocabulary (its glossary, where it has one). Where a recorded design decision conflicts with what the conversation decided, list the conflict under Open questions.

## 2. Settle the test seams

A **seam** is a public boundary where behaviour can be observed. List the seams this feature will be tested at, ideally one, each with a line on what it catches and what it misses. Prefer existing seams; a new one goes at the highest public boundary available. Confirm the list with the user, or when autonomous record it in the spec as proposed.

## 3. Write it

Use these sections, in this order.

```markdown
# <Feature name>

## Problem
What is wrong or missing today, from the point of view of the person it affects.

## Solution
What they will be able to do afterwards, in the same terms.

## User stories
1. As a <actor>, I want <capability>, so that <benefit>. (AC1, AC2)

## Acceptance criteria
- [ ] **AC1**: <an observable behaviour someone could check by running the software>

## Decisions
Modules to build or change and their interfaces, schema and API contract changes, architectural choices, and the reason for each.

## Testing
The seams from step 2, existing tests to model new ones on, and how to run the feature: the command, the test data and the accounts needed.

## Out of scope
What this spec deliberately leaves out.

## Open questions
What nobody has decided yet, and who decides.
```

- **User stories** say who wants what and why: one per distinct pairing of actor and behaviour, the unhappy paths included. Each cites the criteria that check it.
- **Acceptance criteria** say how to check it. Each is numbered and checkable by running something; "works correctly" is rewritten until it names an observable result. Tickets and verification refer to them by number.
- **Decisions** describe modules and contracts. File paths and code go stale and stay out, except a snippet from a prototype that pins a decision down more exactly than prose (a state machine, a schema, a type), trimmed to the part that carries the decision.
- **Testing** rests on one rule: tests assert external behaviour through the seam.

## 4. Save it

Put it where this project keeps specs: the tracker, when that is where they live, else the repo's spec directory (`docs/specs/`, `specs/`, or what exists). With no convention, ask once; when autonomous, write `docs/specs/<slug>.md` and say so.

- **A file**: write it and give the path.
- **A tracker issue**: show the spec and wait for a yes before publishing. Create it with the tracker's defaults, adding only the labels, assignee or status the user named. Give the link.

**Done** when every item under Solution and Decisions traces to the conversation, the code or a linked source, every acceptance criterion is numbered and checkable, and every gap is listed under Open questions.

To break the spec into work, hand it to the `split-tickets` skill.
