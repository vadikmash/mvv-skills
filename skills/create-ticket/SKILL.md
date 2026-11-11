---
name: create-ticket
description: Draft and file a well-formed new ticket (bug, story, task, spike) in whichever tracker is connected - Linear, Jira, GitHub Issues - with a preview and explicit confirmation before anything is created. Use whenever the user wants to create, file, open or write up a new ticket or issue. Editing, commenting on or searching existing tickets is outside this skill.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Create a Ticket

## Ground rules

- **Nothing is created without a yes.** Show the preview, ask, and wait for the answer in a later turn. Skip the preview only when the user says to ("just create it").
- **Leave optional metadata alone.** Priority, parent, labels, estimate and assignee are set when the user supplied them. Ask about one only when the tracker marks it required; say nothing about the rest.
- **State only what is known.** Take facts from the conversation, the code and linked reports. Where something is missing, ask.
- **Disclose the drafting.** End the description, and any comment you post, with a line saying it was drafted with an AI assistant. Show that line in the preview.

## Workflow

### 1. Pick the tracker and project

Use the tracker the conversation is already about. With several connected and no signal, ask. Then the project or team: take it from context, or ask, offering to list them.

Read the section for that tracker in [trackers.md](trackers.md): how to find required fields, and what breaks.

### 2. Pick the type

- **Task**: small, clear scope, no unknowns.
- **Story**: larger, may carry unknowns.
- **Bug**: something is wrong and must be fixed.
- **Spike**: an investigation whose output is a writeup or decision.

When the project lacks the type, file under its nearest one (task-sized work becomes a Story where there is no Task) and say so in the preview. Keep writing the description for the type you identified.

### 3. Check required fields

Find out which fields this project and type require, and note them before drafting. Required fields come before the default sections below. Reuse the answer for the rest of the session.

### 4. Gather the content

Fill in everything you can from the conversation, linked error reports (pull in the message, stack trace and metadata), and code or logs in the session. Then ask about what is still missing, bundled into one question.

Every ticket needs context, motivation and expected outcome. Beyond that:

- **Bug**: steps to reproduce, expected and actual behaviour, environment, impact. Ask for an impact estimate when none was given.
- **Story / Task**: acceptance criteria.
- **Spike**: the questions to answer and the artifact to produce.

### 5. Preview

Print the preview as plain text in your message:

```text
TICKET PREVIEW
--------------
Tracker / project: <...>
Type:              <...>
Title:             <...>
Related:           <links, only if any>
<optional metadata, only if the user supplied it>

<description>

Drafted with an AI assistant.
--------------
```

Then ask "Create this ticket?" with the choices **Yes**, **Edit**, **Cancel**, using a structured question tool when one exists and plain text otherwise. End your turn there. On Edit, apply the changes and preview again. After Cancel, a later request to create starts again from the preview.

### 6. Create

Create the ticket with the confirmed fields. Add the parent and related-ticket links the user gave. When creating several tickets, record the dependencies between them in the tracker.

Reply with the ticket id, its link, and a one-line summary. When creation fails, show the error and stop; change fields only with the user's say.

## Writing the description

**Write for a reader who was not in the conversation.** Assume a senior engineer with none of the context. Use conventional terms; rewrite any phrase that only makes sense because of something said earlier in the chat.

**Link generously**: error reports, designs, dashboards, docs, other tickets, and code as `<host>/<owner>/<repo>/blob/<ref>/<path>#L<a>-L<b>`. Use a commit SHA as the ref when the line numbers must stay valid.

**Keep it lean.** Only what the reader needs, and no guess presented as fact.

### Sections by type

Use these section names as written, in the order numbered.

| Section | Story / Task | Bug | Spike |
|---|---|---|---|
| Context: the situation, what is already in place | 1 | 1 | 1 |
| Repositories: each repo the work touches, linked | 2 | 2 | 2 |
| Motivation: why; for a spike, the decision it unblocks | 3 | – | 3 |
| Impact: the consequence for users or operations | – | 3 | – |
| Steps to reproduce: numbered, deterministic | – | 4 | – |
| Expected vs actual behaviour | – | 5 | – |
| Affected environment | – | 6 | – |
| Questions to answer | – | – | 4 |
| In scope / Out of scope | 4 (Story always; Task when scope creep is a risk) | – | 5 |
| Acceptance criteria: verifiable; for a bug, usually the corrected behaviour | 5 | 7 | – |
| Expected output: the artifact, such as a doc or decision record | – | – | 6 |

Leave out Repositories when the work touches no code.
