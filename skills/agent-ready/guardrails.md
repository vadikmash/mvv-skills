# Guardrails for the agent itself

Two layers. The repo's own protection holds whatever tool is used; the agent's hook stops a mistake before it runs.

## In the repo and on the host

- Protect the default branch: require a pull request and passing checks, and forbid force pushes.
- Run lint, static checks and tests in CI on every pull request.
- Keep real secrets out of the repo, and give the agent credentials scoped to what it needs.

## In the agent: block destructive git

[scripts/block-destructive-git.sh](scripts/block-destructive-git.sh) blocks:

- force pushes, pushes that delete remote refs, and pushes to a protected branch;
- `git reset --hard`, `git clean -f`, forced checkout or switch, discarding the whole working tree;
- forced branch deletion, dropping stashes, forced worktree removal;
- history destruction (`reflog expire`, `gc --prune`, `update-ref -d`, `filter-branch`) and `rm -rf .git`.

Ordinary pushes of a work branch pass, as do rebase and amend. The script's header lists its limits; the main one is that it matches command text, so a harmless command that mentions one of these is blocked too. With `jq` installed it reads the command precisely; without it, it matches the raw payload.

Ask the user two things first: this project only or every project, and which branches are protected (the default is `main master`; set `PROTECTED_BRANCHES` to change it).

### Claude Code

1. Copy the script to `.claude/hooks/` (project) or `~/.claude/hooks/` (all projects) and make it executable.
2. Merge this into `.claude/settings.json` or `~/.claude/settings.json`, keeping whatever is already there:

   ```json
   {
     "hooks": {
       "PreToolUse": [
         {
           "matcher": "Bash",
           "hooks": [
             { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-destructive-git.sh" }
           ]
         }
       ]
     }
   }
   ```

   For all projects, the command is `~/.claude/hooks/block-destructive-git.sh`.

This configuration follows Claude Code's documented hook format (a `PreToolUse` hook that exits 2 blocks the call and shows its stderr to the agent). Confirm it in a live session after installing: ask the agent to run `git reset --hard` in a scratch repo and see it refused.

### Other tools

The script reads a JSON payload with the shell command at `.tool_input.command` and exits 2 to block. Wire it into the tool's own pre-command hook, adjusting the `jq` path to that tool's payload. Check the tool's hook documentation for the payload shape and the blocking exit code.

### Verify the script

Run this from a work branch (on a protected branch every push is blocked). The first five lines print 2, the last two print 0:

```bash
for c in "git push --force origin feat" "git push origin main" "git -C . push -f origin feat" "git push origin :feat" "git reset --hard HEAD~1" "git push -u origin feat/x" "git restore --staged ."; do
  printf '{"tool_input":{"command":"%s"}}' "$c" | <path-to-script> 2>/dev/null; echo "$? $c"
done
```
