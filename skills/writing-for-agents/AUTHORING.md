# Authoring a skill

The workflow for creating or revising a skill. The writing principles are in [`SKILL.md`](SKILL.md); the invocation choice is in [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md).

## 1. Settle what the skill is for

Answer each of these from the conversation. Ask the user about the ones still open, in one message (with a structured question tool where one exists), then restate the answers and go on.

- The task or workflow it covers, and the output it should produce.
- The distinct situations that should trigger it. These become the description's branches.
- What the agent would get wrong without it. That knowledge is the skill's content; what the agent already does well by default stays out.
- Personal or project scope.

Wording the user supplied goes into `SKILL.md` verbatim: same words, same order, with no headings or commentary added around it.

## 2. Place it

| Scope | Claude Code | Cursor |
|---|---|---|
| Personal, all projects | `~/.claude/skills/<name>/` | `~/.cursor/skills/<name>/` |
| Project, shared with the repo | `.claude/skills/<name>/` | `.cursor/skills/<name>/` |

Both tools read the same `SKILL.md` format, so one directory can be symlinked into both. Leave `~/.cursor/skills-cursor/` to Cursor, which manages that folder and overwrites it on sync.

```text
<name>/
├── SKILL.md          # required
├── <reference>.md    # disclosed reference, linked from SKILL.md
└── scripts/          # code the agent runs
```

Link reference files directly from `SKILL.md`. A file reached only through another reference file is often read partially or not at all.

## 3. Write the frontmatter

```yaml
---
name: <lowercase letters, digits and hyphens; 64 characters at most>
description: <what it does, then when to use it; 1024 characters at most>
---
```

These limits are the ones both tools document; check the current docs when a skill fails to load.

- **name**: specific to the task (`pr-description`), unlike `helper` or `utils`. Keep `claude`, `anthropic` and XML tags out of it. Check it against the skills that already exist, built-in ones included.
- **Invocation**: decide it with [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md). A skill that only ever fires when the user names it gets `disable-model-invocation: true` and a one-line, human-facing description. A skill the agent or another skill must reach on its own omits that field and gets the trigger description below.
- **description** (model-invoked): third person, since it is injected into the system prompt ("Drafts...", "Use when..."). State what the skill does, then one trigger per distinct situation, in the words the user actually types. One phrase per situation; synonyms for the same situation are one branch written twice.

## 4. Write the body

Match the form to how fragile the task is:

| Task | Form |
|---|---|
| Many valid approaches, depends on context | Prose guidance and principles |
| A preferred pattern with room to vary | A template or pseudocode |
| Fragile, must be done the same way every time | A script the agent runs |

Forms that carry their weight:

- **Template**: the exact output shape, when the format matters.
- **Examples**: two or three input and output pairs, when quality depends on seeing the target.
- **Steps with a completion criterion each**, for a multi-stage workflow.
- **Validate, fix, repeat**: a check the agent runs after each change, for quality-critical work.
- **A default with an escape hatch** ("use X; for scanned input use Y"), wherever several tools could do the job.

For scripts: say whether each is to be executed or read, document the packages it needs, make its errors explain themselves, and use forward-slash paths. A bundled script beats code regenerated on every run: it is reliable, costs no context, and behaves the same each time.

Use one term per concept throughout. Describe the current way of doing things, with no dates or "until version N" conditions; an old way that is still needed sits in a clearly marked section and is deleted once it is not.

## 5. Check before shipping

Done when every line holds:

- [ ] The invocation choice is made and the description fits it.
- [ ] The description states what and when, in third person, one trigger per situation.
- [ ] The name is specific and matches no existing skill.
- [ ] `SKILL.md` is under 500 lines, with reference placed by the ladder in `SKILL.md` (Information hierarchy).
- [ ] Every linked file exists and is linked from `SKILL.md` itself.
- [ ] Every step ends on a criterion the agent can check.
- [ ] Each instruction states the target behaviour; a prohibition appears only as a hard guardrail (`SKILL.md`, Leading words).
- [ ] Each meaning is stated in one place.
- [ ] A skill meant to be shared holds no project names, account ids, personal data or secrets; those live in a local, untracked file the skill reads.
- [ ] Every command was run at least once, or is marked as unverified.
- [ ] A new session, given a realistic request, loads the skill and follows each step. When it does not fire, sharpen the description's leading words (`SKILL.md`, Context pointers) and run the test again.
