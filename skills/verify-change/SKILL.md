---
name: verify-change
description: Prove a code change works by running it through its real UI, API, CLI, job or library entrypoint, and report a verdict with evidence for every claim. Use when asked to verify, try out or confirm that a change works end to end, after implementing a ticket, or when another skill needs runtime evidence before a PR. Running the existing test suite, reviewing a diff (staff-review) and debugging a failure (diagnosing-bugs) are other skills' work.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Verify a Change

Review reads the code; this skill runs it. The output is a **verdict with evidence** for each thing the change claims to do.

A change with no runtime behaviour (docs, comments, formatting) needs no run: say so and stop. When the skill that invoked this one set limits on what may be run, those limits win.

## 1. List the claims

Write down what must be true if the change works, each as an observable behaviour:

- every acceptance criterion in the ticket or spec;
- every behaviour the PR description or commit messages claim;
- for a bug fix, the exact symptom that must be gone;
- every edge case a review of this change raised;
- the neighbouring behaviour that must be unchanged (the callers and screens sharing the edited code).

With no ticket or description, derive the claims from the diff, mark them "assumed" in the report, and carry on.

## 2. Find out how to run it

The repo knows; read before guessing. In order: a project skill or doc for running or verifying the app, `AGENTS.md` / `CLAUDE.md`, the README, then the scripts and compose files themselves. Take the host and port from the project's env files.

Keep a list of every process, container and worktree you start; leave alone what was already running. Start servers in the background with their output going to a log file. When the app cannot be brought up, say what blocked it and mark the affected claims "not verified".

## 3. Stay safe

- **Know what the app talks to.** Before the first write, read its env config for the database and external services it points at. When any of them is shared, staging or production, run read-only checks only and mark the claims that need a write "not verified".
- **Use test data.** Work with the seed data and test accounts the project provides. Give anything you create a recognisable marker and remove it at the end.
- **Read a script before running it.** A step that would send real messages or charge real money is described in the report and left unrun.
- **Prompts belong to the user.** At a login screen, certificate warning, CAPTCHA or permission prompt, ask the user to clear it, then continue. With no user there, mark the affected claims "not verified: blocked by <prompt>" and continue with the rest. The prompt stays in place either way: no scripted login, no certificate override, no switching tools to get past it.
- **Keep secrets out of evidence.** Capture only the lines that carry the result. Leave out env files, auth headers, cookies, tokens and other people's personal data, and check each screenshot for them.

## 4. Exercise each claim

Use the surface a real caller uses:

| The change is in | Exercise it with |
|---|---|
| A web or mobile UI | A browser or simulator tool. Navigate by reading the page structure; keep screenshots for evidence. |
| An HTTP or GraphQL API | Real requests against the running server. |
| A CLI | The command itself, with fixture input. |
| A job, worker or webhook handler | Its entrypoint, with a sample payload. |
| A library or internal module | A short script or test calling its public interface. |

For each claim, run the happy path, then the edges that apply: missing or empty input, the wrong role or a signed-out user, a repeated or concurrent call, the largest realistic input. Watch the server logs and the browser console while you do; an error there is a finding even when the screen looks right. When a design or mockup is linked, compare the result against it.

A claim is **verified** only when you observed the changed behaviour itself. A clean exit code or a 200 response shows that something ran.

For a bug fix, reproduce the symptom on the base branch first, in a second worktree on another port with the same disposable data. When it does not reproduce there, say so; the fix is then "not verified".

## 5. Report

Lead with one line: "N verified, N failed, N not verified". Then one entry per claim, with these fields:

- **Claim**
- **Verdict**: verified, failed, or not verified (with the reason)
- **How**: the command, request or click path, exact enough to repeat
- **Evidence**: the output trimmed to the lines that matter, or the path of a screenshot

Save screenshots and captured output in a scratch directory outside the repo and give its path.

A failed claim is a defect: fix it when fixing is your task and run that claim again, otherwise report it. When another skill invoked this one, return the report to it; the evidence feeds the PR description.

## 6. Clean up

Stop each process and container on your list and confirm it is gone (its port no longer answers). Remove the worktrees and the test data you created.

**Done** when every claim has a verdict, each "verified" has evidence someone could re-run, and your list of started things is empty.
