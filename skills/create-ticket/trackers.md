# Tracker notes

Read only the section for the tracker in use. Tool names vary by connector; find the equivalent in what is connected.

## Jira (Atlassian connector)

- **Required fields**: query the project's issue types, then the field metadata for the chosen type.
- Pin the content format to markdown on every call (`contentFormat: "markdown"` on create and edit, `responseContentFormat: "markdown"` on read). The defaults differ between tools.
- Keep code spans out of link text. The markdown conversion drops the URL when link text contains backticks. Write `path/file.ts ([source](url))` or a plain-text link.
- Some Jira sites reject comment bodies that contain shell commands or HTTP-header-like strings. When a comment is rejected, resend it as plain prose.
- Projects differ in their issue types; some have no Task.
- Related tickets are separate link operations after creation.

## Linear

- **Required fields**: a team and a title.
- Send the description as markdown with real newlines.
- Statuses and labels belong to a team; list them for that team before setting any.
- Search for an existing matching issue before creating.
- Type is usually expressed with a label ("Bug", "Feature") or a template. Use what the team has.

## GitHub Issues

- **Required fields**: a title; read `.github/ISSUE_TEMPLATE/` for what the repo expects in the body.
- `gh issue create --repo <o>/<r> --title <...> --body-file <file>`. Write the body to a file outside the repo so markdown survives the shell.
- With a matching issue template, copy its headings into the body file. `--template` cannot be combined with `--body-file`.
- Type is expressed with labels: `gh label list --repo <o>/<r>`, then `--label <name>` for each. A label must already exist.
- A bare `@name` notifies that person. Use one only for someone the user means to notify.
