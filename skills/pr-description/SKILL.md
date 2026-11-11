---
name: pr-description
description: Write or update a pull request title and body - short, plain, and checked against the actual diff. Use before opening or editing a PR, when filling in a PR template, or when asked to draft, revise or summarize a PR.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# PR Description

The diff explains the change. The body tells a reader who hasn't seen it why the change exists, what to look at, and how risky it is to merge.

## 1. Collect the facts

- **The base**: the PR's target branch (`gh pr view --json baseRefName` once the PR exists), else the repo's default branch.
- **The branch's own diff**: `git diff <base>...HEAD --stat`, `git diff <base>...HEAD --name-only`, and the commit list. Describe that diff only; leave out intermediate states and changes inherited from the base branch.
- **The PR template**: `PULL_REQUEST_TEMPLATE.md` or `pull_request_template.md` in the root, `.github/` or `docs/`, or files under a `PULL_REQUEST_TEMPLATE/` directory in those places. With several templates, use the one that fits the change, and ask when that is unclear.
- **The ticket or issue** this work belongs to, if any.
- **The title convention**: `gh pr list --state merged --limit 5 --json title`, and match the pattern (ticket-key prefix, conventional-commit type, and so on).

## 2. Write the body

**With a template**: build on it. Keep every section and every checklist item word for word, unchecked ones included. Tick a box only for something actually done and verified. When an unchecked item looks required for this change (regenerating code after a schema change, say), do it or flag it to the user. Put the content below inside the template's sections where it fits.

**Without a template**:

1. **Opening**: the fact or motivation behind the change in plain prose ("X is deprecated in favour of Y"), then what this PR does about it. One or two short paragraphs.
2. **Risk**, directly after the opening, whenever the PR contains a migration, a data change, a deletion, a public API or contract change, or an infrastructure change. State whether merging is a **one-way door** (cannot be cheaply rolled back) or a **two-way door**, the **blast radius** (who and what breaks if it is wrong), and the rollback or backfill plan. Other PRs carry no Risk section.
3. **Changes**: a flat bullet list. Each bullet is one line starting with a plain verb in one consistent tense ("Removes...", "Updates..."). Nest a bullet only when the point genuinely nests.
4. **Ticket**: reference it the way the host links it (`Fixes #123`, or the tracker's key). For work confirmed as unticketed, write "No ticket".

Then add each of these only when it earns its place:

- **A visual**, when the change is structural (control flow, component or file layout, data flow). One view, the smallest that makes the point, placed beside the sentence it supports. The menu is in [visuals.md](visuals.md). A single-file or behaviour-only fix gets none.
- **Evidence**, when there is a before and after to show. A screenshot for a visual change; otherwise the test or command that failed before and passes now, with its output trimmed to the lines that matter. A `verify-change` report, when there is one, is the source.

## 3. Style

- Short. The opening and the changes list together run to about 100 words; a visual, evidence and risk come on top and stay brief. To get shorter, say fewer things and keep the sentences natural.
- Plain language a newcomer can follow. Spell out the actual effect ("wrong or negative elapsed times") wherever you are tempted by a phrase that only makes sense with the internals in your head. Use the project's own vocabulary (its `GLOSSARY.md`, if it has one).
- Link references inline, inside ordinary sentences.
- Bullets carry no invented bold category labels and no stacked parentheticals.

## 4. Check it against the diff

Done when every one of these holds:

- Each file, feature, tool, hook, CI step and number the body mentions is in the diff. Spot-check counts and names against the code.
- Each significant change in the diff is mentioned.
- Each verification step the body describes can actually verify what it claims.
- Every template checklist item is still present.
- Anything described that is not visible in the diff has a note saying why.

Fix the draft before opening the PR; edits afterwards churn the reviewers.
