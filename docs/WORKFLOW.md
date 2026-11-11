# The workflow

How the skills in this repo fit together into one pipeline, from an idea to a merged change and back into better tooling.

![Pipeline: eight stages, each with the skills used there](pipeline.svg)

## Two rules

**Every stage ends in an artifact.** A spec, a set of tickets, a pull request, a retro table. The next stage starts in a fresh session from that artifact, so context stays small and any stage can be rerun on its own.

**Your attention goes to three points.** You decide what to build (Shape), approve the breakdown (Plan), and merge (Ship). Everything between runs without you.

## The stages

| Stage | Who decides | Skills | What comes out |
|---|---|---|---|
| Prepare | You, once per repo | [`agent-ready`](../skills/agent-ready/SKILL.md) | A repo an agent can find its way in, check its work in, and not break |
| Shape | You | [`grilling`](../skills/grilling/SKILL.md), [`research`](../skills/research/SKILL.md), [`write-spec`](../skills/write-spec/SKILL.md) | A spec with numbered acceptance criteria |
| Plan | You approve | [`split-tickets`](../skills/split-tickets/SKILL.md), [`create-ticket`](../skills/create-ticket/SKILL.md) | Small end-to-end tickets with their blocking order |
| Build | The agent | [`solve-ticket`](../skills/solve-ticket/SKILL.md), [`tdd`](../skills/tdd/SKILL.md), [`diagnosing-bugs`](../skills/diagnosing-bugs/SKILL.md) | A branch with the change and its tests |
| Verify | The agent | [`verify-change`](../skills/verify-change/SKILL.md), Claude Code's built-in `security-review` | A verdict with evidence for each acceptance criterion |
| Review | The agent | [`staff-review`](../skills/staff-review/SKILL.md), [`review-loop`](../skills/review-loop/SKILL.md) | A draft PR that has come back clean twice in a row |
| Ship | You | [`finish-up`](../skills/finish-up/SKILL.md), [`pr-description`](../skills/pr-description/SKILL.md) | A merged PR |
| Learn | You approve | [`retro`](../skills/retro/SKILL.md), [`handoff`](../skills/handoff/SKILL.md), [`writing-for-agents`](../skills/writing-for-agents/SKILL.md) | Better checks, standards, docs and skills for the next cycle |

## Walking through it

Each step shows what to say. The skills trigger on ordinary requests; naming one works too.

### 0. Prepare the repo (once)

> Is this repo agent-ready?

`agent-ready` runs the install, check, test and start commands, scores the repo with evidence, and proposes fixes in order of payoff. A slow or broken test loop is worth fixing before anything else here, because every later stage leans on it.

### 1. Shape the work

> Grill me on this idea: ...

`grilling` asks every open question in rounds, each with a recommended answer, until nothing is left assumed. It looks facts up itself; when a fact needs real digging, `research` reads primary sources and saves cited findings.

> Write that up as a spec.

`write-spec` turns the settled discussion into a spec. It invents nothing: a gap becomes an open question. The acceptance criteria are numbered and each is checkable by running the software, because every later stage refers back to them.

### 2. Plan it

> Split the spec into tickets.

`split-tickets` cuts the spec into thin slices, each delivering one end-to-end behaviour and small enough for one agent session. It shows you the breakdown, the blocking order, and the **frontier**: the tickets that can start now. Your approval publishes them, to the tracker or as files beside the spec.

For a single ticket with no spec behind it, `create-ticket` drafts one and waits for your yes.

### 3. Build

> Solve ABC-123.

`solve-ticket` reads the ticket, finds the right repo and layer, plans the smallest correct change, and implements it on a branch. It works test-first through `tdd` where the logic deserves it, and reaches for `diagnosing-bugs` when something fails for a reason that is not obvious.

Tickets on the frontier are independent, so each can run in its own session or worktree at the same time.

### 4. Verify

`solve-ticket` calls `verify-change`, which runs the change through its real surface (browser, API, command line, job) and returns verified, failed or not verified for each acceptance criterion, with evidence someone could re-run. It stops at logins and certificate prompts and hands them to you.

You can run it alone:

> Verify this change actually works.

### 5. Review

`solve-ticket` opens a draft PR and hands it to `review-loop`. Each round, a fresh sub-agent with no knowledge of how the code was written runs `staff-review` (correctness, repo standards, spec), other reviewers' comments are collected, and every point is fixed or answered. The loop ends when the PR comes back clean twice in a row and checks are green.

Alone:

> Review PR 123.
> Run the review loop on this PR.

### 6. Ship

The agent stops at "ready for your review". You read the PR, mark it ready, and merge.

When you did the coding yourself in a session, `finish-up` covers stages 4 to 6 in one go: checks, an independent review, a PR written by `pr-description`, and a follow-up on CI and reviewer comments.

> Finish up.

### 7. Learn

> Run a retro on that PR.

`retro` reads what actually went wrong (your corrections, review findings, CI failures, time sinks) and proposes the strongest remedy for each: an automated check first, then a review standard, then a doc or skill, and a line in `AGENTS.md` only as a last resort. You approve; it applies. Doc and skill changes follow `writing-for-agents`.

When work has to continue in another session:

> Hand this off.

`handoff` writes a one-page note with the goal, state, decisions, dead ends and next steps, saved outside the repo.

## What is deliberately not here

- **Deploy and release.** Too specific to each project's infrastructure; it belongs in the project's own docs.
- **Running sessions in parallel.** That is a feature of the tool (sessions and worktrees), and the tickets are already shaped for it.
- **Ticket triage.** Worth adding once tickets arrive faster than you can read them.

## Safety

The unattended stages write only to the work branch, the PR and the ticket. Merging, deploying, force-pushing and anything touching shared data stay with you. `agent-ready` ships a [hook](../skills/agent-ready/guardrails.md) that blocks destructive git commands before they run.
