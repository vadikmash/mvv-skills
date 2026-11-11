---
name: review-loop
description: Drive a pull request to clean by looping review and resolution - run a fresh-eyes staff review, collect comments from human and bot reviewers, fix or answer every one, re-request review, get CI green - until it comes back clean several rounds in a row. Use when the user wants a PR's feedback worked through to convergence, or when another skill needs the loop. For a single review pass, use staff-review.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Review Loop

Take a PR to **clean**: nothing left that needs a code change, and required checks green. The single review pass is the `staff-review` skill; this skill owns the loop around it.

## Inputs and settings

- **PR**: the one the user gave, else the PR for the current branch. Given several, run the rounds across all of them together.
- **Clean rounds needed**: 2 in a row, unless the user says otherwise.
- **Round cap**: 6. On reaching it, stop and report what keeps reopening.
- **Bot reviewer**: an automated reviewer this repo uses. Detect it from the review authors on recently merged PRs (command in [host-github.md](host-github.md)), or take the one the user names. With none, the loop runs on `staff-review` alone; tell the user so.
- **Posting**: this loop pushes fix commits to the PR branch and posts replies on the PR. When the user or the calling skill already said how to post, follow that. Otherwise ask once before the first round: run autonomously, or show each round's replies for approval first.

## Preflight

The code host's CLI is authenticated with write access to the repo; the working tree is clean; the PR's branch is checked out; the `staff-review` skill is available. Stop and tell the user about anything missing.

## Ground rules

- **The PR is the only thing you write to.** Fix commits, replies, thread resolution, review requests and re-running failed checks are the job. Merging, deploying, force-pushing, and anything that changes shared data or another environment are the owner's. Verify fixes with read-only checks (typecheck, lint, build, tests that touch nothing shared), and read a script before running it. When a fix can only be verified by a deploy or a write elsewhere, stop and say so on the PR.
- **Fresh eyes every round.** The review comes from a new sub-agent whose only input is the PR reference. It gathers its own context from the PR and carries nothing from this conversation or from earlier rounds. That independence is the point when the same session wrote the code.
- **Triage here, edit in sub-agents.** Deciding what to take stays on this thread. Hand each accepted fix to a sub-agent with a self-contained brief: the exact change, the file, how to verify it. Where sub-agents are unavailable, make the edits yourself after triage is complete.
- **Mark what you post.** Each reply and comment ends with a short note that it was drafted by an AI assistant on the user's behalf.

## One round

1. **Request the bot review** for the current head, on the first round, unless one is already pending. Bots often do not review on their own. When the request errors, record "no bot reviewer" and carry on without one.
2. **Run the review.** Dispatch a new sub-agent with only the PR reference and this instruction: run the `staff-review` skill on the PR and return the findings in chat; post nothing and edit nothing. Meanwhile collect what other reviewers left: every unresolved thread whose last comment is not yours, and every review submitted since the previous round's push.
3. **Triage everything**, on this thread:
   - **A reviewer's thread you accept**: have the fix made and verified, reply in the thread with what changed, resolve the thread.
   - **A reviewer's thread you decline**: reply with the reason and the receipt (`file:line`, evidence). Leave it open.
   - **A staff-review finding you accept**: have the fix made and verified. It has no thread; it goes in the round's commit message and the final summary.
   - **A staff-review finding you decline, or a notable assumption you made**: collect these into one PR comment for the round, each with its reason, so the owner can weigh in.
   - **A duplicate**: handle it once and point the second thread at the first.
4. **Push once.** Wait until every fix for the round is committed and all sub-agents have returned, push, and only then re-request the bot review. One request per push.
5. **Wait for the bot's verdict** on the new head: its review whose commit is the head SHA. Check every minute or so for up to 10 minutes. With no verdict by then, treat the bot as absent for this round and say so in the summary.
6. **Check CI** once the checks finish, and handle it as below.

## Is the round clean?

All of these hold:

- the staff review raised nothing needing a code change (nits and points you declined are fine);
- the bot reviewed the current head and left no new actionable comment, or was absent;
- no reviewer thread is waiting for a fix;
- required checks have finished and passed, or the ones still failing are each named in a PR comment with the reason you cannot fix them from here.

A round that needed a code change, drew a new actionable comment, or needed a CI fix resets the count to zero. Stop when the count reaches the clean rounds needed, or at the round cap.

## CI

Wait for the checks to finish, then read the failing log before deciding what kind of failure it is.

- **Looks transient** (flaky test, runner or network trouble): re-run the failed jobs, twice at most.
- **Real failure**: make one good-faith fix, push, and let the next round recheck.
- **Blocked on something outside this PR** (a dependency in another PR that has not merged, a change that landed on the base branch): leave the check alone and say what it is waiting on.

When the re-run budget is spent or the one fix did not work, stop spending CI time. Post one PR comment naming the check, what you tried and where it stands, and tell the user the same.

## When done

Summarise for the user: what changed across rounds, threads resolved, what you declined and why, whether the bot took part, CI status, and the state each PR is in. The merge is theirs. When another skill invoked the loop, return that summary to it.

GitHub commands for every step are in [host-github.md](host-github.md); on another host, use its CLI for the same steps.
