# mvv-skills

Agent skills by [@vadikmash](https://github.com/vadikmash) for Claude Code and Cursor (both read the same `SKILL.md` format). Together they form a pipeline for agentic development, from an idea to a merged change.

![Pipeline: eight stages, each with the skills used there](docs/pipeline.svg)

**[How the workflow runs, stage by stage →](docs/WORKFLOW.md)**

## Skills

### The pipeline

| Stage | Skill | What it does |
|---|---|---|
| Prepare | [`agent-ready`](skills/agent-ready/SKILL.md) | Audits a repo for how well an agent can work in it, and fixes what you approve. Ships a hook that blocks destructive git commands. |
| Shape | [`grilling`](skills/grilling/SKILL.md) | Stress-tests a plan in rounds of questions until every decision is settled. |
| Shape | [`research`](skills/research/SKILL.md) | Answers a question from primary sources and saves cited findings. |
| Shape | [`write-spec`](skills/write-spec/SKILL.md) | Turns a settled discussion into a spec with numbered acceptance criteria. |
| Plan | [`split-tickets`](skills/split-tickets/SKILL.md) | Breaks a spec into small end-to-end tickets with their blocking order. |
| Plan | [`create-ticket`](skills/create-ticket/SKILL.md) | Drafts one ticket for Linear, Jira or GitHub Issues, with a preview and confirmation. |
| Build | [`solve-ticket`](skills/solve-ticket/SKILL.md) | Takes a ticket from any tracker to a reviewed draft PR. |
| Build | [`tdd`](skills/tdd/SKILL.md) | Test-first loop at agreed seams. |
| Build | [`diagnosing-bugs`](skills/diagnosing-bugs/SKILL.md) | Debugging that starts by building a fast, reliable way to reproduce the bug. |
| Verify | [`verify-change`](skills/verify-change/SKILL.md) | Runs a change for real and returns a verdict with evidence for each claim. |
| Review | [`staff-review`](skills/staff-review/SKILL.md) | One review pass of a PR or local diff: correctness, repo standards, spec. |
| Review | [`review-loop`](skills/review-loop/SKILL.md) | Loops review, fixes, replies and CI until a PR comes back clean. |
| Ship | [`finish-up`](skills/finish-up/SKILL.md) | Checks, independent review, draft PR, and a follow-up on CI and reviewers. |
| Ship | [`pr-description`](skills/pr-description/SKILL.md) | A short PR body checked against the actual diff. |
| Learn | [`retro`](skills/retro/SKILL.md) | Turns what went wrong into checks, review standards and doc changes. |
| Learn | [`handoff`](skills/handoff/SKILL.md) | Compresses a session into a note a fresh session can continue from. |
| Learn | [`writing-for-agents`](skills/writing-for-agents/SKILL.md) | Principles and workflow for writing skills and agent docs. |

The pipeline skills are generic: no company, project or tracker is assumed. Commands for a specific service live in side files (`host-github.md`, `trackers.md`).

They are new. Each was reviewed once by an independent model and revised, and none has long use behind it yet, so expect rough edges and please open an issue when you hit one.

### Personal utilities

| Skill | What it does |
|---|---|
| [`dev-cleanup`](skills/dev-cleanup/SKILL.md) | Reclaims developer disk space and verifies backups before removing idle worktrees with local changes. |
| [`standup`](skills/standup/SKILL.md) | Drafts a short daily standup update from Slack, GitHub, Jira and calendar. |
| [`timesheet`](skills/timesheet/SKILL.md) | Drafts copy-paste daily timesheet lines from Slack, GitHub, Linear and Outlook calendar. |
| [`chrome-tab-groups`](skills/chrome-tab-groups/SKILL.md) | Organizes Chrome vertical tabs into named groups on macOS. |
| [`tailor-cv`](skills/tailor-cv/SKILL.md) | Picks the best CV for a job posting or builds a tailored variant from the closest one. |

## Install

```bash
git clone git@github.com:vadikmash/mvv-skills.git
cd mvv-skills
scripts/install.sh --claude          # symlinks into ~/.claude/skills
scripts/install.sh --cursor          # and/or ~/.cursor/skills
```

The script only creates symlinks and refuses to overwrite a real directory. To take a single skill, copy or symlink its folder.

## Personal configuration

Skills never hard-code personal identifiers. The few that need them (`standup`, `timesheet`, `chrome-tab-groups`, `tailor-cv`) read a `user-context.local.md` next to their `SKILL.md`; that file is gitignored. Copy the committed template and fill it in:

```bash
cp skills/standup/user-context.example.md skills/standup/user-context.local.md
```

## Layout

```
skills/<name>/SKILL.md          the skill (frontmatter: name, description)
skills/<name>/*.md              reference the skill links to
skills/<name>/scripts/          code the skill runs
skills/<name>/user-context.*    config template (committed) / private values (ignored)
docs/WORKFLOW.md                how the skills fit together
scripts/install.sh              symlink installer
```

## Credits and license

MIT. Many of these skills are adapted from MIT-licensed work by [Matt Pocock](https://github.com/mattpocock/skills) and by Embark Veterinary; [NOTICE.md](NOTICE.md) lists which skill came from where.
