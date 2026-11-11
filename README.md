# mvv-skills

Personal agent skills by [@vadikmash](https://github.com/vadikmash), usable from both Claude Code and Cursor (same `SKILL.md` format).

## Skills

| Skill | What it does |
|-------|--------------|
| [`standup`](skills/standup/SKILL.md) | Drafts a short daily standup update (done / next / post-scrum) from Slack, GitHub, Jira and calendar, windowed from the previous standup. |
| [`timesheet`](skills/timesheet/SKILL.md) | Drafts copy-paste daily timesheet lines from Slack, GitHub, Linear and Outlook calendar. |
| [`chrome-tab-groups`](skills/chrome-tab-groups/SKILL.md) | Organizes Chrome vertical tabs into named groups on macOS via Accessibility APIs. |

## Install

```bash
git clone git@github.com:vadikmash/mvv-skills.git
cd mvv-skills
scripts/install.sh --claude          # symlinks into ~/.claude/skills
scripts/install.sh --cursor          # and/or ~/.cursor/skills
```

The script only creates symlinks and refuses to overwrite a real directory.

## Personal configuration

Skills never hard-code personal identifiers. Each skill that needs them reads `user-context.local.md` next to its `SKILL.md`; that file is gitignored. Copy the committed template and fill it in:

```bash
cp skills/standup/user-context.example.md skills/standup/user-context.local.md
```

## Layout

```
skills/<name>/SKILL.md          the skill (frontmatter: name, description)
skills/<name>/user-context.*    config template (committed) / private values (ignored)
scripts/install.sh              symlink installer
```

## License

MIT
