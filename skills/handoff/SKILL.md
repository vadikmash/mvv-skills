---
name: handoff
description: Compress the current session into a handoff note that a fresh agent or a later session can continue from - goal, state, decisions, dead ends, next steps, pointers. Use when the user asks to hand off, save progress for later, or continue in a new session. In a long unfinished conversation, suggest it in one line and let the user decide.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Handoff

Write the note a fresh agent needs to continue this work with nothing else from this conversation. When the user says what the next session is for, shape the note around that; otherwise assume the same goal continues.

## What goes in

```markdown
# Handoff: <task in a few words>

## Goal
What we are trying to achieve, and what "done" means.

## State
- Done: <what is finished and verified>
- In progress: <what is half-done, and exactly where it stands>
- Not started: <what remains>

## Decisions
Each decision made here that is recorded nowhere else, with its reason.

## Dead ends
Every approach, hypothesis or fix that was tried and failed, with the evidence that ruled it out. "None" when there were none.

## Next steps
1. <the first action: a named file, command or decision, specific enough to start on immediately>
2. <...>

## Pointers
The branch, PR, tickets, specs and key files, by path or URL. Uncommitted and untracked files. The commands that run, test and verify this work.

## Open questions
What only the user can answer.

## Suggested skills
The skills the next session should load, and for which step. Leave the section out when there are none.
```

## Rules

- **One page of bullets.** Organise by section; the order things happened in and the code, diffs and output that went by stay in the conversation.
- **Point; keep copies out.** Anything already captured in a spec, ticket, commit, diff or doc is referenced by path or URL. The note holds only what lives nowhere else.
- **State facts as observed.** Mark what you verified apart from what you assume ("tests pass" versus "should pass").
- **Describe the working tree, and leave it as it is.** Run a status check and list what is uncommitted. When the user wants the work saved, offer to commit or stash and wait for a yes.
- **Redact.** Keys, tokens, passwords, connection strings and personal data are replaced by the name of the variable or secret store that holds them. Re-read the note for them before saving.

## Where it goes

Save the note outside the repo, so it is never committed: the path the user names, else `~/.agent-handoffs/<project>-<date>-<task>.md`, creating the directory when needed. Fall back to the OS temp directory only when that cannot be written, and say the note may be deleted there.

Give the user the full path and a one-line prompt to paste into the next session ("Read <path> and continue from Next steps"). Start that session yourself only when they ask and your tool can.

**Done** when the file exists at the stated path, the first next step names a concrete action, every item under State has a pointer, Dead ends is filled in, and the note holds no secret.
