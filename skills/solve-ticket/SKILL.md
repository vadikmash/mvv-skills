---
name: solve-ticket
description: Take a ticket or spec from any tracker (Linear, Jira, GitHub Issues, a spec file) and drive it to a pull request ready for the owner's review - understand it, find the right repo and layer, implement and verify the smallest correct change, open the PR, and run the review loop. Use when the user hands over a ticket key, issue URL or spec and wants it implemented and shipped to a PR. For reviewing, filing tickets, or discussing an approach first, use other skills.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Solve a Ticket

Drive one ticket from "assigned" to **ready for the owner's review**: a PR that implements it, has converged in the review loop, and has green checks. "Ticket" below means an issue in any tracker, or a spec file.

## Ground rules

- **Write only to the work branch, the PR and the ticket.** Branching, committing, pushing the work branch, opening the PR, commenting on and moving the ticket are the job. Deploys, writes to shared data, migrations against real databases, pushes to the default branch, force-pushes and rewriting pushed history are the owner's. Read a script, test or build definition before running it, and prefer static verification (typecheck, lint, build, reading code). When verifying the change truly needs a deploy or an outside write, stop and flag it.
- **Stop at ready for review.** Marking the PR ready, the human review and the merge belong to the owner.
- **Keep moving.** Ask the user up front when the ticket reference is ambiguous, or when the definition of done is unclear in a way that changes the solution. After that, make the calls yourself and record each notable assumption on the PR.
- **Posting.** The hand-over of the ticket covers commits, the PR, ticket status moves and review-loop replies. When the user asked to approve outward posts first, draft the ticket comment and the hand-off comment and wait for a yes.
- **Plan here, edit in sub-agents.** Investigation, planning, triage and everything posted stay on this thread. Hand the mechanical work (edits, verification, commits) to sub-agents with self-contained briefs. Where sub-agents are unavailable, do it inline.

## 1. Preflight

- `git` and the code host's CLI are installed and authenticated with write access. Stop when they are not.
- The ticket is readable through a connected tracker tool, or is a spec file.
- The `staff-review`, `review-loop`, `pr-description`, `tdd` and `verify-change` skills are available. Tell the user which are missing.

## 2. Understand the ticket

Read the ticket, its comments, its parent and its linked tickets, and state its title back. When it points at more context (an error report, a trace, a dashboard, a design, a prior PR) and a matching tool is connected, open it.

Done when you can state in two or three sentences what is wrong or wanted, where, and what "done" means.

## 3. Locate the work

- Start with the current repo. When the ticket names other repos or services, map them to local clones. Find a missing one with the code host's CLI (list or search the owner's repos) and clone it beside the current repo.
- Find the **right layer** by evidence: where the request is actually served or the behaviour actually originates. The same fix can belong in app code, a shared package, infrastructure config, or several of them. For broad discovery, fan out read-only sub-agents that return `file:line` receipts. For user-facing behaviour, probe the live surface read-only (DNS, headers, responses).
- A ticket that spans repos gets one PR per repo, cross-linked.

When you cannot determine where the work belongs, comment on the ticket with what you examined, the candidates, and what would settle it. Then stop; a PR goes only into a repo the evidence points to.

Once the repo is known, claim the ticket: assign it to the user and move it to its in-progress state, where the tracker has those.

## 4. Plan

Design the smallest correct change that fully satisfies the ticket. When the work is too large for one session or one reviewable PR, stop and offer the `split-tickets` skill. Check library, API and infrastructure specifics against the installed versions. Write down, per repo: the files and changes, how each will be verified safely, and the **seams** the tests will sit at (the public boundaries where behaviour is observable).

## 5. Implement

For each repo:

- Start from a clean tree on a new branch off the default branch, named by the repo's convention (read recent branch names and the contributing docs).
- Read the repo's `AGENTS.md` / `CLAUDE.md` and match the surrounding code.
- Where the change carries logic worth locking down, work test-first with the `tdd` skill in its autonomous mode: the planned seams stand as agreed, and they are listed in the PR.
- Run the typecheck and single test files as you go, and the full suite once at the end.
- Prove the change by running it, with the `verify-change` skill, within this skill's ground rules. Its report goes into the PR as evidence, and the path of any screenshots goes in the hand-off.
- Commit in logical units in the repo's commit-message style, then push the branch.

**Hooks.** A hook failing because of your change means fix the change. `--no-verify` skips every hook, so use it only for a failure you have reproduced on the base branch without your change; first run by hand the checks that cover your change, and record the bypass and its reason in the PR. A lint, type or test failure in a file you touched is never bypassed.

## 6. Open the PR

Write the title and body with the `pr-description` skill. Link the ticket, cross-link sibling PRs, and list the assumptions and test seams. Open it as a **draft**, unless the user or the repo's convention says otherwise.

## 7. Update the ticket

Move it to its in-review state and add a short plain-prose comment: what the fix is and the PR links.

## 8. Run the review loop

Invoke the `review-loop` skill on the PR(s) with this instruction: run autonomously; pushing fixes, replying, resolving threads and requesting reviews on this PR are approved, so skip the question about posting.

## 9. Hand off

**Done** means the review loop converged and required checks are green, or a check is red for a reason outside this PR that you have named on the PR.

Post one PR comment for the owner, and give the user the same with the PR links and the ticket's status:

- it is ready for their review, still a draft, and `gh pr ready` is theirs to run;
- the assumptions made, any hook bypass, CI status, and manual follow-ups;
- where the change includes something PR checks never exercise (deploy-only workflows, infrastructure, native dependencies, runtime behaviour without tests), a recommendation to test the branch in a non-production environment before merge. Changes already covered by tests, docs, and config with no runtime effect get no such note.
