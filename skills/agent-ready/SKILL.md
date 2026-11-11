---
name: agent-ready
description: Audit a repository for how well an AI coding agent can work in it - orientation docs, fast feedback loops, a runnable app, guardrails, review standards - and propose the fixes ranked by payoff. Use when the user asks whether a repo is agent-ready, wants a repo audited or set up for AI agents, or wants hooks that block destructive git commands.
metadata:
  attribution: "Adapted from MIT-licensed skills. See NOTICE.md at the repository root."
---

# Agent-Ready

An agent is as good as the loop the repo gives it: can it find its way, check its own work in seconds, run the thing, and be stopped before it breaks something. Audit those, with evidence, and fix what the user approves.

## Before auditing

The audit changes no tracked file, yet installing, testing and starting the app do write (dependencies, build output, local databases, logs) and may reach the network.

- Work in a clean checkout or a worktree.
- Read each install, test and start command before running it. When one reaches a shared database, a paid service or a real external system, ask the user first.
- Finish with `git status`, and report anything the audit left behind.

## 1. Audit

Check each item by doing it. **Pass** needs a command you ran and what it returned; reading a doc that says something works earns nothing. An item you could not run is **not checked**, with the reason.

### Orientation

- [ ] `AGENTS.md` or `CLAUDE.md` exists at the root.
- [ ] It gives the commands to install, run, lint, run static checks and test, including how to run a single test file.
- [ ] It is under about 200 lines, and points to deeper docs for the rest.
- [ ] It records what the code cannot show: conventions, gotchas, the reason behind odd choices.
- [ ] Every command it names runs.

### Feedback loops

- [ ] Dependencies install from a lockfile, with the toolchain version pinned.
- [ ] The lint, static-check (types, where the language has them) and test commands pass on a clean checkout. Record how long each takes.
- [ ] One test file can be run alone, in seconds.
- [ ] Failures print enough to act on.
- [ ] Flaky or permanently failing tests are listed somewhere, so a red run means something.

### Runnability

- [ ] A documented command starts the app locally, and it starts.
- [ ] An example env file lists every variable needed, with safe defaults.
- [ ] Migrations, seed data and a test account exist, and the docs say how to get them.
- [ ] The local URL and port can be read from config.
- [ ] The docs say how to exercise the app: which pages or endpoints, with which tool.

### Guardrails

- [ ] A pre-commit hook or a CI job runs lint, static checks and tests on every change.
- [ ] CI runs on pull requests. The default branch is protected (`gh api repos/{owner}/{repo}/branches/<default>/protection`; not checked without access).
- [ ] Build output and env files with real values are ignored by git.
- [ ] No secrets in the tree or the last 50 commits: run the secret scanner the repo uses, or one that is installed; not checked without one.
- [ ] The agent's own settings stop destructive commands. Setup is in [guardrails.md](guardrails.md).

### Review and workflow

- [ ] Coding standards a reviewer can apply are written down, apart from what the linter enforces.
- [ ] A PR template exists, and branch, commit and PR title conventions are documented or evident from history.
- [ ] The domain vocabulary is written down where the names in the code do not explain themselves.

## 2. Report

Show the scorecard: each section with its items marked pass, fail or not checked, and the evidence for each (the command, its result, its duration).

Then list the fixes, ranked by payoff. The usual order: a broken or slow feedback loop first, then runnability, then orientation, then guardrails, then the rest. For each fix: what it is, the files it touches, and the effort.

## 3. Fix what is approved

- Work on a new branch, one commit per fix.
- Write docs with the `writing-for-agents` skill.
- Before installing a hook or changing settings, show the exact diff. Settings outside the repo (the user's own agent settings) need a separate yes.
- After each fix, re-run the audit item it addresses and show that it now passes.

**Done** when the user has seen the scorecard, every audit item has a verdict with evidence, and each approved fix is applied and re-checked.
