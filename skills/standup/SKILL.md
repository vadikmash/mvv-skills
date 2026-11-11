---
name: standup
description: Generate Vadzim's daily standup update — a short, presentable bullet list of what he did since the last standup plus what he's working on next, pulled from Slack, GitHub, Jira, and Google Calendar. Use this skill whenever Vadzim asks to prep/write his standup, asks "what did I do since yesterday/the last standup", wants a daily/scrum update, or needs something to present to his team at standup. Trigger proactively whenever he mentions standup, scrum, or a daily update — even if he doesn't say the word "skill".
---

# Daily Standup Generator

Vadzim presents a short update at his team's daily standup. This skill gathers what he did since the last standup from Slack, GitHub, Jira, and Google Calendar, and distills it into a few clean bullets he can read aloud or paste into the team channel — plus what he's planning to work on next, and an optional post-scrum point when there's something he genuinely wants to raise.

The goal is a *standup update*, not a timesheet: present tense, team-facing, skimmable, and **brief** — it's spoken aloud, so fewer, sharper bullets beat an exhaustive list. Lead with what matters to the team, drop the noise.

## User context

Personal identifiers live in `user-context.local.md` next to this file (gitignored; template: `user-context.example.md`). Read it first. It defines the values referenced below as `<SLACK_USER_ID>`, `<GITHUB_USER>`, `<JIRA_SITE>`, `<CALENDAR_ID>`, `<TEAM>`, `<STANDUP_EVENT>` and the standup time zone. If the file is missing, ask the user for those values and offer to save them there — never guess them.

The standup event (`<STANDUP_EVENT>`) is the window anchor; never list it as a meeting.

## Step 1: Determine the window — "since the last standup"

A standup covers everything since the previous standup, so the window is **[last standup start → now]**.

Find the boundary from the calendar rather than assuming "yesterday":

1. List calendar events named `<STANDUP_EVENT>` over roughly the last 5 days on `<CALENDAR_ID>`.
2. Take the **most recent occurrence that started before now** — that occurrence's start time is the window start. (If you're prepping in the morning, today's standup is still in the future, so this correctly lands on yesterday — or Friday on a Monday, skipping the weekend.)
3. Fallback if no standup is found (e.g. it was deleted): use the standup's usual time on the previous business day.

Everything after this timestamp is in scope. **Filter by the actual timestamp, not just the calendar date** — work from before the last standup on the same day must be excluded.

## Step 2: Gather activity since the window start (in parallel)

Search all four sources simultaneously. **Only include an event that actually occurred inside the window — verify timestamps; don't infer the time from surrounding context.**

Connector tools are usually deferred — load them with ToolSearch first. If a source's connector is genuinely absent, skip that source and say so in one line after the update rather than inventing activity.

### Slack
Use the Slack MCP search tool (e.g. `slack_search_public_and_private`):
```
query: "from:<@<SLACK_USER_ID>> after:YYYY-MM-DD"
sort: timestamp
include_context: true
```
Use the window-start date for `after:`, then discard any message with a timestamp before the window start (Slack's `after:` is date-granular). Look for: work discussions, bug investigations, PR links, decisions, coordination with teammates, and — importantly — **open questions or blockers** Vadzim raised (these feed the post-scrum point).

### GitHub
```bash
gh api "users/<GITHUB_USER>/events?per_page=100"
```
Note the events API only covers the last ~90 days / 300 events and omits some private-repo detail; for a thin result, cross-check with `gh search prs --author <GITHUB_USER> --updated ">=YYYY-MM-DD"`.
Keep only events whose `created_at` is at or after the window start. Translate to standup-friendly phrasing:
- `PushEvent` / merged `PullRequestEvent` → "shipped/merged X"
- opened `PullRequestEvent` → "opened a PR for X" / "X is up for review"
- `PullRequestReviewEvent` → "reviewed [PR]" or "did code reviews"
- `IssueCommentEvent` / `PullRequestReviewCommentEvent` → "addressed review feedback on X"

### Jira
Use whichever Jira MCP is loaded (`searchJiraIssuesUsingJql` on the Atlassian connector, or `jira_search` on `mcp-atlassian`):
```jql
assignee = currentUser() AND updated >= "YYYY-MM-DD" ORDER BY updated DESC
```
Site / cloudId: `<JIRA_SITE>`

Use status transitions to color the update: a ticket moved to **Done** → "finished/closed out X"; moved to **In Progress** → "started X"; moved to **QA** → "X is in QA". A ticket still **In Progress** or **Blocked** is a candidate for the post-scrum point.

### Calendar
Use the calendar connector's event-listing tool (e.g. Google Calendar `list_events`) on `<CALENDAR_ID>` between the window start and now.
- Include a meeting only if Vadzim **attended** it — `responseStatus: accepted`; skip `declined`.
- **Include only special / one-off meetings** — i.e. events with **no `recurringEventId`**. Recurring ceremonies (the standup itself, grooming/planning, retro, weeklies) carry a `recurringEventId` and the team already knows about them, so leave them out. A one-off sync, interview, incident call, or ad-hoc design review is worth mentioning.

## Step 3: Synthesize the update

A standup speech has up to three parts, in this order: **what you did** since the last standup, **what's next**, and an optional **post-scrum** point. Keep it tight — it's spoken aloud, so brevity beats completeness.

### Done since last standup
**2–4 short bullets**, ordered by what the team cares about most (shipped work and decisions first). One line each by default.
- Start with a verb: "Merged…", "Finished…", "Closed out…", "Investigated…", "Reviewed…", "QA'd…".
- Reference tickets in parentheses where it adds clarity: `(PROJ-101)`. Don't lead with the ticket number.
- **Add a short detail clause only when it carries signal.** If a task has a noteworthy finding, outcome, caveat, blocker, or user-facing impact, tack on one clause that conveys it — e.g. "…confirmed entitlements arrive immediately, so no long card is needed" or "…the labeling bug turned out not to reproduce." The test: would a teammate want to know this, or act differently because of it? If the bare line already says everything, leave it bare. Never add detail just to look busy — one line, two clauses at most.
- Fold related activity into one bullet rather than spreading it thin — e.g. roll "tested in prod" into the investigation it supported, and group small reviews/fixes ("Reviews + small fixes across the hub").
- Mention a **special meeting** only if it produced a decision or follow-up worth sharing. Never list recurring ceremonies.
- Don't pad. If the window was quiet, two bullets is honest and fine.

### Next — what you're planning to work on
**Always include a one-line `Next:` point** naming what you're about to pick up. Teammates use this to coordinate and spot overlap, so it's not optional. Derive it from:
- Tickets newly assigned to you or sitting in **To Do** that you've started lining up (e.g. just-groomed stories).
- A ticket you just moved to **In Progress**, or a branch/PR you've opened but not finished.
- Slack messages where you say what you'll pick up next ("are there any tickets we can start on", "going to start X").

Name the work, not a plan of attack — keep it to one line. If two related tickets are next, list them together. If you genuinely have nothing queued (e.g. still waiting on grooming), say that briefly ("Next: picking up whatever comes out of grooming") rather than dropping the line.

### Post-scrum point — include ONLY if warranted.
Standups go faster when nobody invents discussion topics. Add a final `Post-scrum:` bullet *only* when there's a real open item Vadzim wants the team's attention on, such as:
- A blocker or something he's waiting on (a decision, access, another team's change).
- An open question he raised in Slack but that's still unresolved (signals: "gonna post-scrum this", "what are your thoughts?", "should we…?", tagging teammates with a question, an unresolved investigation).
- A decision the team needs to make that he surfaced.

If everything he did is resolved and he has nothing to flag, **omit the post-scrum bullet entirely** — don't write "Post-scrum: nothing" or similar. When in doubt, lean toward omitting; a missing point is better than a hollow one.

**Accuracy:** Only include things you can tie to a specific Slack message, GitHub event, Jira update, or calendar event inside the window. Don't say "merged" unless GitHub confirms it. If evidence is thin, report what you found — don't guess.

## Step 4: Output format

Output **only** the update — no preamble or source notes. Use plain markdown bullets (not a fenced code block) so it reads aloud cleanly and renders in Slack. Lead with a one-line bold header, then the done-bullets, then the `Next:` line, then an optional `Post-scrum:` line. Keep the whole thing short enough to say in well under a minute.

**Example — with a post-scrum point:**

**Standup — Wed, 10-Jun**
- Closed out the checkout "processing" state — entitlements land immediately after purchase, so no long loading card is needed (PROJ-101); spun the open display question into a spike (PROJ-104)
- Finished analytics tracking for the settings hub (PROJ-98)
- Next: picking up the two new onboarding stories — dashboard insights card (PROJ-110) and the empty-state teaser (PROJ-111)
- Post-scrum: both are gated behind the new feature flag and depend on the upgrade page — want to align on what's unblocked and what to start first

**Example — nothing to raise (no post-scrum line):**

**Standup — Mon, 8-Jun**
- Merged the story-progress error-state PR (PROJ-95) with unit tests
- Code reviews across the hub
- Next: starting the landing-page nits (PROJ-92)
