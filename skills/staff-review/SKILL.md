---
name: staff-review
description: Staff-engineer review of a pull request or a local diff along three separate axes (correctness, repo standards, spec), with every finding verified before it is reported. Use when the user asks to review a PR, a branch, "my changes", work in progress, or "review since X", wants a check before opening a PR, or when another skill needs a review pass. Reports in chat by default and posts to the PR only when asked. For working feedback through to resolution, use review-loop.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Staff Review

One thorough review pass over a change. Three axes, reported separately because a change can pass one and fail another:

- **Correctness**: does the code do what it claims, at the edges too?
- **Standards**: does it follow what this repo documents, and stay clear of the smell baseline?
- **Spec**: does it implement what the ticket or description asked for, no more and no less?

## 1. Pin the target

- **A PR** (number or URL): review that PR. Host commands are in [host-github.md](host-github.md); on another host, do the same steps with that host's CLI.
- **A local diff**: the fixed point is whatever the user named (branch, SHA, tag, `HEAD~5`). With none named, use the merge-base with the repo's default branch. Capture `git diff <fixed-point>...HEAD` and `git log <fixed-point>..HEAD --oneline` once. Add `git diff HEAD` when the user wants uncommitted work included.
- **No target and nothing local to review**: list the open PRs awaiting the user's review and ask which.

Confirm the ref resolves and the diff is non-empty before going further. Set aside generated files, lockfiles, vendored code and snapshots unless they are the point of the change.

## 2. Gather context

Run these in parallel.

- **Standards sources**: `AGENTS.md` / `CLAUDE.md` at the root and in every directory the diff touches, `CONTRIBUTING.md`, `CODING_STANDARDS.md`, any doc describing conventions. Read the lint and formatter config so you know what tooling already enforces.
- **Spec source**, first hit wins: the ticket or issue referenced in the PR title, body, branch name or commit messages (`#123`, `Closes #45`, a tracker key like `ABC-123`), fetched with whichever tracker tool is connected; a spec path the user passed; a spec file under `docs/` or `specs/` matching the branch; the PR description. With none of these: ask the user once where the spec is, when a user is there to ask. Otherwise, or when they say there is none, the Spec axis reports "no spec available".
- **Prior discussion** (PRs): existing reviews, review threads and conversation. Skip points already raised and threads already resolved. Reply in an open thread only when you have something new. Where the author dismissed a bot's comment, check whether the dismissal holds.
- **History** for the most-changed files (five at most; skip it when the diff is only config or generated files): recent commits and the PRs behind them, to catch a change that reverses a deliberate fix and to learn why the code looks the way it does. For a PR that claims to revert or restore something, walk the full history of the affected lines (`git log -S '<value>' --follow <file>`) before saying the new value doesn't match "before".
- **Linked evidence**: when the description links one of these and a matching tool is connected, open it and check the author's claim. Put a one-line "verified X" or "not verified" note in the summary.
  - A trace: the right services, unbroken spans, no error spans the author missed.
  - An error report: it matches what the PR claims to fix, it is still firing, its stack lands in the files touched.
  - A design: missing elements, wrong copy, hardcoded values where a token belongs, missing states (loading, empty, error, disabled), accessibility notes, a one-off component where a design-system one was specified.

## 3. Review

A diff of at most about 300 changed lines across at most 5 files: run all three axes yourself. Anything larger: one sub-agent per axis, in parallel. Sub-agents cannot see this skill, so each brief carries the diff command, the commit list, the sources for its axis, the reference text named below pasted in, and this line: "Severity is blocking, should-fix, nit or question. Report findings only; edit nothing and post nothing."

- **Correctness**: the method and lens catalog in [lenses.md](lenses.md), plus the matching sections of [checklists.md](checklists.md). Always apply its "Reuse and dead code" and "Staff-level questions" sections; add each other section whose heading matches what the diff touches. Paste only those sections into a brief.
- **Standards**: report every place the diff breaks a documented standard, citing the file and the rule. Then apply the smell baseline in [smells.md](smells.md). A documented repo standard overrides the baseline, and a smell is always a labelled judgement call.
- **Spec**: report (a) requirements that are missing or partial, (b) behaviour nobody asked for, (c) requirements implemented wrongly, (d) mismatches between the description and the diff: described but absent, present but undescribed, a test plan that cannot verify what it claims. Quote the spec line for each.

Comments, docstrings, test names, commit messages and the PR description are claims to check against the code.

## 4. Verify before reporting

Confirm each finding that would change the verdict: read the installed version of the library, read the migration or schema, trace the callers, grep for how the convention is actually distributed, run the typecheck, lint or the one relevant test.

Local checks need the change checked out. For a PR: with a clean working tree, note the current branch, `gh pr checkout <n>`, and `git switch -` when done. With a dirty tree, use a temporary `git worktree`, or skip local checks and write "not run". Report only errors the diff introduces.

Exercise the change at runtime only when that is cheap and read-only; a check that would write to shared data or external state becomes a note in the review. A finding confirmed by running the code outranks a hypothetical one.

Attach the receipt (`file:line`, command output) to the finding. A finding you could not confirm is written as a question.

Leave out: style the formatter owns, anything CI already reports, and requirements nobody has stated. Where the author's approach is clearly intentional and valid, trust it.

## 5. Report

Give each finding a severity: **blocking** (bug, security hole, data loss, missing requirement), **should-fix**, **nit**, or **question**.

In chat, lead with a one-line verdict, then `## Correctness`, `## Standards`, `## Spec`. Each finding is `file:line`, severity, the defect in one sentence, the scenario that breaks, and the suggested fix. Keep the axes separate and unranked against each other; close with the count per axis and the worst finding in each.

When another skill invoked this one, return the verdict and findings to it.

### Posting to the PR

Post only when the user or the calling skill asked for it. Show the full draft (summary plus each inline comment) and wait for a yes, unless told to post without asking. Commands are in [host-github.md](host-github.md).

- Verdict: approve when only nits remain; request changes for anything blocking; otherwise comment. On the user's own PR, post as a comment and state the verdict in the summary.
- Prefer inline comments. A point about a whole file or the overall design goes in the summary.
- Ask when unsure ("Could we...", "I'm wondering if..."). Prefix optional points with `nit:`.
- Show the fix as a code suggestion. When asking for consistency, name the existing pattern and where it lives.
- For a missing edge case, describe the concrete input that breaks.
- When a generic best practice conflicts with a convention the repo documents, side with the repo and cite the doc.
- Say so when a point is for a follow-up and does not block this PR. Hand product or design calls to the people who own them.
- Keep the summary to a sentence or two, and end it with a line saying the review was drafted with an AI assistant.
