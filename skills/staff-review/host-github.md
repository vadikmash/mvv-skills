# GitHub commands for staff-review

`<o>/<r>` is the repository, `<n>` the PR number. Use `--paginate` on REST list endpoints; the default page is 30 items.

## Find PRs awaiting the user's review

```bash
gh search prs --review-requested=@me --state=open --json number,repository,title,author,createdAt,url --limit 50
```

## Gather PR context

```bash
gh pr view <n> --repo <o>/<r> --json title,body,author,baseRefName,headRefName,headRefOid,additions,deletions,changedFiles,commits,files,statusCheckRollup
gh pr diff <n> --repo <o>/<r>
gh api --paginate repos/<o>/<r>/pulls/<n>/reviews
gh api --paginate repos/<o>/<r>/issues/<n>/comments    # PR conversation
```

`headRefOid` is the head SHA needed when posting. When `gh pr diff` fails on a very large PR, go file by file: `gh api --paginate repos/<o>/<r>/pulls/<n>/files`.

Review threads, with whether each is resolved (only GraphQL reports that):

```bash
gh api graphql -F owner=<o> -F repo=<r> -F pr=<n> -f query='
query($owner: String!, $repo: String!, $pr: Int!) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100) {
        pageInfo { hasNextPage endCursor }
        nodes {
          isResolved isOutdated path line
          comments(first: 30) { nodes { databaseId author { login } body } }
        }
      }
    }
  }
}'
```

When `hasNextPage` is true, repeat with `reviewThreads(first: 100, after: "<endCursor>")`.

A standards file without a checkout (a 404 means the file is absent; carry on):

```bash
gh api -H 'Accept: application/vnd.github.raw+json' "repos/<o>/<r>/contents/<path>?ref=<headRefOid>"
```

History for a changed file, and the PRs behind those commits:

```bash
gh api "repos/<o>/<r>/commits?path=<file>&per_page=5" --jq '.[] | {sha: .sha[:7], message: .commit.message, date: .commit.author.date}'
gh api repos/<o>/<r>/commits/<sha>/pulls --jq '.[] | {number, title, url}'
```

`gh search prs` matches title and body text only; it cannot find PRs by changed file.

## Post the review

Write the payload to a file outside the repo and send it in one call:

```json
{
  "commit_id": "<headRefOid>",
  "event": "COMMENT",
  "body": "<summary>",
  "comments": [
    { "path": "src/foo.ts", "line": 42, "side": "RIGHT", "body": "<comment>" },
    { "path": "src/bar.ts", "start_line": 10, "line": 14, "side": "RIGHT", "body": "<comment on a range>" }
  ]
}
```

```bash
gh api repos/<o>/<r>/pulls/<n>/reviews --method POST --input review.json
```

- `event` is `APPROVE`, `REQUEST_CHANGES` or `COMMENT`.
- `line` is the line number in the new file with `side: RIGHT`. A comment on a removed line uses the old file's line number with `side: LEFT`.
- The line must fall inside the diff. A comment on a line outside it fails the whole call, so put that point in `body`.
- GitHub rejects `APPROVE` and `REQUEST_CHANGES` from the PR's own author. When `gh api user --jq .login` equals the PR author, use `COMMENT`.
- A fenced `suggestion` block inside a comment body becomes an applicable suggestion.

Reply in an existing thread, using the `databaseId` of its first comment:

```bash
gh api repos/<o>/<r>/pulls/<n>/comments/<comment-id>/replies --method POST -f body='<reply>'
```

Print the review's `html_url` from the response so the user can open it.
