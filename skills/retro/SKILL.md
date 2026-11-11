---
name: retro
description: Run a retrospective on a coding session or a finished PR and turn what went wrong into lasting improvements to the agent's environment - checks, review standards, docs, skills. Use when the user asks for a retro, post-mortem or lessons learned, or asks what to change so a mistake does not happen again. Fixing the bug itself, auditing a repo with no incident (agent-ready), and noting a convention at the end of a session (finish-up) are other skills' work.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Retro

The subject is the **environment** the agent worked in. Each finding ends in a change that makes the next run go better without anyone remembering to ask.

## 1. Read what happened

Work from the record, defaulting to the current session:

- **This session**: the conversation, and where the user corrected or redirected the agent.
- **A PR**: its reviews, threads and comments, and the logs of its failed CI runs, read with the code host's CLI.
- **A past session**: its transcript. Ask for the path, or look in your tool's local transcript directory.

From the record, collect every correction, failure and time sink (a long search, repeated attempts, commands that failed before one worked). When no record can be read, say so and stop; memory is no substitute.

## 2. Find candidates

Each candidate cites the moment in the record it comes from. A one-off slip earns a change only when it was costly or looks likely to recur; otherwise it is listed with "no change". A record with nothing wrong in it produces no candidates.

| What happened | Category |
|---|---|
| A mistake a machine could have caught | **Automated checks**: a check is missing, unwired or broken. A repo with no hook and no CI job running its checks is itself a finding. |
| The reviewer missed a judgement call, or flagged noise | **Review standards** |
| The agent took long to find the right file or fact | **Navigation**: a pointer is missing |
| The agent lacked information it needed | **Information access**: logs, a read-only connection, a doc |
| A tool call was slow or flooded the context | **Tool economy** |
| An instruction made things worse, or changes nothing | **Stale or empty guidance**, in the repo's agent docs or the user's own |
| A skill misfired, did not fire, or was missing a step | **Skills** |

Sort mechanical from judgement first. Anything mechanical (a banned API, an import shape, a file location) is an automated-checks candidate, even when a reviewer could also have caught it.

## 3. Choose the remedy, strongest first

Take the first of these that can fix the candidate:

1. **A deterministic check**: a lint rule, a type, a test, a pre-commit hook or a CI job. Read the repo's existing check commands and CI first; a check that exists but is not wired in is the finding.
2. **A review standard**: a rule in the doc the reviewer reads (`CODING_STANDARDS.md` or the repo's equivalent; when there is none, propose one and make sure the reviewer is pointed at it). This is for judgement calls no check can make.
3. **A doc or skill, reached by a pointer**: knowledge needed only in some situations.
4. **A tooling or access change**: a quieter command, a log the agent can read, a read-only connection, an edit to a skill.
5. **A line in `AGENTS.md` / `CLAUDE.md`**: only what every session needs.

Removing is a remedy in every category: a stale instruction, a rule a check now enforces, a line that changes nothing.

### Where each kind of rule lives

- **`AGENTS.md` / `CLAUDE.md`** load into every session, so they stay small and hold mostly pointers to other files.
- **The review standards doc** is read at review time. The implementing agent carries the most context (exploring, writing, debugging) and the reviewer the least (it starts from a diff), so standards are enforced by the reviewer. Split the doc into linked files once it grows past about 1,000 lines.
- **Docs** are reference, reached by pointers. Search for an existing doc before writing a new one.
- **Skills** suit knowledge needed in particular situations, since only the description is always loaded.

Write any doc, standard or skill change with the `writing-for-agents` skill.

## 4. Present, then apply what is approved

Show a table of every correction, failure and time sink from the record, each with its candidate or "no change" and the reason. Then list the candidates, most valuable first: what happened and where in the record, the category, the proposed change and where it goes, and the effort.

Apply only the ones the user approves. For a new check, reproduce the original mistake in a scratch copy, show the check failing on it, and discard the copy. Any other change is shown as a diff.

When the record points at several repo-wide gaps, suggest the `agent-ready` audit.

**Done** when the table has been shown and each approved change is made and demonstrated.
