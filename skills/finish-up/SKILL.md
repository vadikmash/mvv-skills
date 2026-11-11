---
name: finish-up
description: Finish a set of your own code changes before ending a session - checks, an independent review, a PR, and a follow-up on CI and reviewer feedback. Use when the user says they are done coding, wants to wrap up, finalize or ship their changes, or says "finish up". For reviewing someone else's PR, use staff-review.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Finish Up

Run the steps in order. When a step fails, stop and resolve it with the user before continuing.

When an instruction here cannot be run as written (a missing tool, a command that contradicts this document), flag it the moment it happens, and end the run with a separate line for each: `SKILL PROBLEM: <step>, <command>, <what happened>`.

`<base>` is the repo's integration branch: `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`, unless the repo's docs name another.

## 0. Preflight

- **Be in the right checkout.** Everything here acts on the session's current directory. Confirm `git rev-parse --abbrev-ref HEAD` is the work branch and `git rev-parse --show-toplevel` is the checkout holding the commits. When the branch lives in a linked worktree, move the session into it first; otherwise the review runs against the wrong tree and comes back clean.
- **Confirm there is something to finish**: `git status`. With a clean tree and an already-open PR, ask what the user wants finished.
- **Get current with `<base>`**: `git fetch origin`. When behind `origin/<base>`: rebase if the branch has never been pushed, merge if it has.
- **Scan the diff for secrets** (`AKIA`, `-----BEGIN`, `password=`, `api_key=`, `secret=`, tokens). On a match, stop and confirm with the user.

## 1. Branch

The work is on its own branch, named the way recent branches in the repo are. On `<base>` or the wrong branch, create or switch to the right one before going on.

## 2. Checks

Run the project's pre-commit hooks, lint and static analysis, and the unit and integration tests covering the changed files. Note which tests you ran. Fix failures before moving on.

Where the change has runtime behaviour those tests do not exercise, run it for real with the `verify-change` skill and keep its report for the PR.

## 3. Review

Classify the diff first:

- **Trivial**: docs, comments or formatting only, with no executable, config or schema surface. Size and uniformity do not make a diff trivial.
- **Never trivial, however small**: CI or pipeline config, migrations and schema, lint or formatter rule changes and the sweeps they trigger, dependency changes.
- **High-risk**: auth, permissions, billing, data deletion or mutation, concurrency, infrastructure, cross-service behaviour, broad refactors.

A trivial diff skips the review. For everything else:

1. Commit the intended changes so `<base>...HEAD` is a stable range (a WIP commit is fine; tidy it before the PR). `git status --short` prints nothing before you go on.
2. Dispatch one fresh sub-agent with exactly this: the repo path from Step 0; the command `git diff <base>...HEAD`; the ticket reference or spec path, when there is one; whether the diff is high-risk; and the instruction to run the `staff-review` skill on that local diff and return findings in chat, posting and editing nothing. Keep your own summary of the change and your reasoning out of the brief; a reviewer that hasn't seen how the code was written is the point.
3. Triage each finding: fix it, or set it aside with a reason (Step 9 reports those).
4. After each fix, re-read the finding and confirm every part of it is addressed. Then re-read the whole data path through the edited area; a just-touched area is where the adjacent bug hides.

Where repo docs and a generic suggestion conflict, the repo docs win. Bring unresolved conflicts to the user.

Static review cannot reach defects that only show at runtime or on render. The tests in Step 2 are the backstop for those.

## 4. Re-check

Only when Step 3 changed files:

- Re-run the hooks, static analysis, and the tests covering the files Step 3 edited.
- When those fixes were non-trivial or touched a high-risk area, commit them and send a new fresh sub-agent over just the fix commits, briefed as in Step 3.

## 5. Update the agent docs

When the work surfaced something non-obvious about the project (a convention, a gotcha, a key command) that a future session would need, add it to the repo's `AGENTS.md` / `CLAUDE.md`. Keep that file around 200 lines: move detail into a linked doc and prune what is stale. Leave out anything the code already shows or that only mattered to this task. A mistake that keeps recurring, or one a machine could catch, deserves more than a line here: suggest the `retro` skill.

## 6. Write the PR description

Use the `pr-description` skill. It covers the repo's PR template, the title convention, and checking every claim against the diff.

## 7. Commit, push, open a draft PR

- Stage the relevant files, commit with a message in the repo's style, and push.
- Open a **draft** PR with the body from Step 6. Marking it ready for review is the user's call.
- When the work has a ticket and a tracker tool is connected, move the ticket to its in-review state.
- Run `gh pr checks <n>` once and mention anything already red.
- Return the PR URL.

## 8. Follow up on CI and reviewers

Wait about five minutes: one `sleep 300` run in the background where the tool supports it, and no polling loop. Skip the wait when the user asks.

Then collect, in parallel (`{owner}` and `{repo}` are filled in by `gh api` from the current repo):

- check status: `gh pr checks <n>`, naming each failing or still-pending required check;
- reviews, review threads and conversation comments, bots included;
- annotations emitted by workflow runs, which appear on the diff and not among the comments:

  ```bash
  HEAD_SHA=$(gh pr view <n> --json headRefOid --jq .headRefOid)
  gh api "repos/{owner}/{repo}/commits/$HEAD_SHA/check-runs" --paginate --jq '.check_runs[] | select(.output.annotations_count > 0) | {id, name}'
  gh api "repos/{owner}/{repo}/check-runs/<id>/annotations" --jq '.[] | {path, line: .start_line, level: .annotation_level, message}'
  ```

When the repo uses a bot reviewer and it has not posted, request it (`gh pr edit <n> --add-reviewer @copilot` for GitHub Copilot) and say that you did.

Summarise under **Failed checks**, **Review feedback**, **Inline comments**, **Workflow annotations**, saying "none" for an empty group. Then handle each item without waiting to be asked: fix what needs fixing, commit, push, and reply on every comment itself. Items that are out of scope, pre-existing or low-confidence go to Step 9.

To keep going until reviewers come back clean, hand the PR to the `review-loop` skill.

## 9. Report what was set aside

Before ending, list everything consciously left unaddressed: dismissed review findings, test or lint failures attributed to pre-existing state, CI failures and comments treated as unrelated. For each: one line on what it is, where it surfaced, and why it was set aside. Say so when there is nothing. The user decides what happens to these; start no fixes.
