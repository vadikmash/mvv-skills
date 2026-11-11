# GitHub commands for review-loop

`<o>/<r>` is the repository, `<n>` the PR number.

## Resolve the PR and check out its branch

```bash
gh auth status
gh pr view --json number,url,headRefName,headRefOid,author      # PR for the current branch
gh pr checkout <n> --repo <o>/<r>
```

## Find and request a bot reviewer

Review authors on recently merged PRs; a bot shows up as a login ending in `[bot]` or a known reviewer app:

```bash
gh pr list --repo <o>/<r> --state merged --limit 10 --json reviews --jq '[.[].reviews[].author.login] | unique'
```

Request GitHub Copilot's review (this also re-requests it; not available on GitHub Enterprise Server):

```bash
gh pr edit <n> --repo <o>/<r> --add-reviewer @copilot
```

For another bot, use the trigger its documentation names: adding its login as a reviewer the same way, or a PR comment.

## Read reviews and threads

```bash
gh api --paginate repos/<o>/<r>/pulls/<n>/reviews --jq '.[] | {id, user: .user.login, state, commit_id, submitted_at}'
gh api --paginate repos/<o>/<r>/issues/<n>/comments --jq '.[] | {id, user: .user.login, body, created_at}'
```

A bot's verdict on the current head is its review whose `commit_id` equals the head SHA.

Threads, with the ids needed to reply and resolve:

```bash
gh api graphql -F owner=<o> -F repo=<r> -F pr=<n> -f query='
query($owner: String!, $repo: String!, $pr: Int!) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id isResolved isOutdated path line
          comments(first: 50) { nodes { databaseId author { login } body createdAt } }
        }
      }
    }
  }
}'
```

- When `hasNextPage` is true, repeat with `reviewThreads(first: 100, after: "<endCursor>")`.
- Work only threads where `isResolved` is false.
- An outdated thread (`isOutdated` true) refers to code that has since changed. Check whether the point still applies to the current code before acting on it.

## Reply and resolve

Reply in a thread, using the `databaseId` of the thread's first comment:

```bash
gh api repos/<o>/<r>/pulls/<n>/comments/<comment-id>/replies --method POST -f body='<reply>'
```

Resolve a thread by its GraphQL `id`:

```bash
gh api graphql -f id=<thread-id> -f query='
mutation($id: ID!) { resolveReviewThread(input: {threadId: $id}) { thread { isResolved } } }'
```

A conversation comment has no thread; answer it with a new PR comment that quotes it. Use the same command for the round's comment of declined findings:

```bash
gh pr comment <n> --repo <o>/<r> --body-file <file>
```

## CI

```bash
gh pr checks <n> --repo <o>/<r> --watch                                  # blocks until checks finish
gh pr checks <n> --repo <o>/<r> --required --json name,bucket,link       # bucket: pass, fail, pending, skipping, cancel
gh run view <run-id> --repo <o>/<r> --log-failed
gh run rerun <run-id> --repo <o>/<r> --failed                            # needs Actions write access
```

`gh pr checks` exits with code 8 while checks are pending. The `<run-id>` is the number after `/runs/` in a check's `link`.
