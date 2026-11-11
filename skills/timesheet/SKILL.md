---
name: timesheet
description: Generate daily timesheet entries for Vadzim by pulling activity from Slack, GitHub, Linear, and Microsoft 365 calendar. Use this skill whenever the user asks to fill in the timesheet, generate timesheet entries, log what they worked on, or asks "what did I work on on [date]". Also trigger proactively when the user mentions their timesheet or their out-staffing company.
---

# Timesheet Entry Generator

Vadzim's out-staffing company requires daily timesheet entries summarizing work done. This skill pulls activity from Slack, GitHub, Linear, and calendar and synthesizes it into concise, copy-paste-ready entries.

## User context

Personal identifiers live in `user-context.local.md` next to this file (gitignored; template: `user-context.example.md`). Read it first. It defines the values referenced below as `<SLACK_USER_ID>`, `<GITHUB_USER>`, `<LINEAR_TEAM>` / `<LINEAR_KEY>`, `<CALENDAR_ID>`, `<LOCAL_UTC_OFFSET>` and the team/standup name (if any). If the file is missing, ask the user for those values and offer to save them there — never guess them.

## Step 1: Determine the date range

If the user specifies dates, use those. Otherwise default to the most recent workday(s) that need filling — typically yesterday if it's a weekday, or Friday + Monday if it's Tuesday after a weekend.

Skip weekends entirely — no entry needed for Saturday or Sunday.

## Step 2: Gather activity in parallel

Search all four sources simultaneously. Connector tools (Slack, Linear, Outlook) are usually deferred — load them with ToolSearch first. **Critical: only include an event on the date it actually occurred — verify timestamps before attributing work to a day.**

### Slack
```
query: "from:<@<SLACK_USER_ID>> after:YYYY-MM-DD before:YYYY-MM-DD+1"
sort: timestamp
include_context: true
```
Look for: meeting mentions, work discussions, PR links, bug investigations, coordination with teammates.

### GitHub
```bash
gh api "users/<GITHUB_USER>/events?per_page=100"
```
Filter events by their `created_at` timestamp — use only events whose `created_at` falls on the target date. Do not infer what day something happened from context; read the timestamp.

Event types to record:
- `PushEvent` → commits (use message summary)
- `PullRequestEvent` action=opened → "open PR for X" where X is a short noun phrase describing what the PR does (not "fix X" — write "X fix" or "X improvement")
- `PullRequestEvent` action=closed + `merged: true` → "merge PR for X"
- `PullRequestEvent` action=closed + `merged: false` → PR was closed without merging; mention only if notable
- `PullRequestReviewEvent` → "review [PR title]" or just "code review"
- `IssueCommentEvent` / `PullRequestReviewCommentEvent` → "address comments on [PR title]"

If a PR was **both opened and merged on the same day**, write it once as "merge PR for X (TICKET)" — the open is implied by the merge and need not be listed separately. Don't repeat it as both an open and a merge event.

### Linear
Use `list_issues` with `assignee: "me"`, `team: "<LINEAR_TEAM>"`, `orderBy: "updatedAt"`, filtered to issues whose `updatedAt` falls in the target range. Record identifiers as `<LINEAR_KEY>-###`.

### Calendar
Vadzim's calendar is Microsoft 365 (Outlook) at `<CALENDAR_ID>`. Use the Microsoft 365 connector (tools named `mcp__*__outlook_calendar_search` and `mcp__*__read_resource`; they are deferred, so load them with ToolSearch first). If the connector is genuinely absent, omit the calendar source for that run and don't fabricate meetings.
- Search with `outlook_calendar_search`, `query: "*"`, `afterDateTime` = target date, `beforeDateTime` = next day. Times come back in UTC, so check the date against the local day (`<LOCAL_UTC_OFFSET>`).
- The search result does NOT include RSVP status. Call `read_resource` on each event's `calendar:///events/...` URI and check Vadzim's own entry in `attendees[].responseStatus`.
- Include only meetings Vadzim actually attended (`accepted`, not `declined`, `none` or `tentativelyAccepted` without confirmation; skip `isCancelled` events).
- Exclude any daily standup once one is identified (none is fixed yet — ask rather than guessing).
- Record each remaining meeting by its verbatim name and place it near the front of the day's entry, ordered by significance.

## Step 3: Synthesize into an entry

Write one line per workday — a comma-separated list of activities ordered by significance.

**Phrasing rules:**
- Start each item with an action verb: "open PR for", "address comments on", "merge", "review", "fix", "investigate", "add", "update"
- Put ticket numbers in parentheses **after** the activity phrase, never before: `fix attachment upload validation (PROJ-232)`, not `PROJ-232 fix attachment upload validation`
- Use **commas** to separate items, never semicolons or bullet points
- Include attended meetings by their verbatim name — sourced from Calendar (and Slack mentions), from the Microsoft 365 calendar; if the organizer or sole other attendee is a named person, append "with <first name>" (e.g. "Meet and greet with Warren")
- Add ", other" at the end when there's clearly minor activity not worth itemizing
- Keep descriptions short — one clause per item, no subclauses

**Tone — match these real examples:**
> Code reviews, continue attachment fix work (PROJ-232), pick up dashboard design nit tasks

> Address review comments on attachments PR, open PR for JPEG support (PROJ-232), code reviews, investigate Bedrock invocation error on dev

**Accuracy rules:**
- Only include things you can attribute to a specific Slack message, GitHub event, or Linear update on that exact date
- Do not say "merged" unless GitHub confirms `merged: true` on the closed PR
- If evidence is thin, write what you found; don't pad with guesses

## Step 4: Output format

Output **only** the entry — no preamble, no explanation, no source notes.

**Exclude the date from the copyable text** — output just the description, never a `D-Mon-YY` prefix. Vadzim fills the date column himself; he only needs to paste the description.

**Make it easy to copy** — put the description inside a fenced code block so it's one-click copyable.

Single day — one code block containing only the description:

````
```
Code reviews, continue attachment fix work (PROJ-232), pick up dashboard design nit tasks
```
````

Multiple days — one code block per day, with the day labeled **outside** the block (the label is for orientation; keep it out of the copyable text):

**Mon, 1-Jun-26**
````
```
Code reviews, continue attachment fix work (PROJ-232), pick up dashboard design nit tasks
```
````
**Tue, 2-Jun-26**
````
```
Address review comments on attachments PR, open PR for JPEG support (PROJ-232), code reviews, investigate Bedrock invocation error on dev
```
````
