#!/usr/bin/env bash
# Pre-command hook: blocks git commands that destroy work or rewrite shared history.
# Reads the hook payload (JSON) on stdin and expects the shell command at
# .tool_input.command. Exits 2 with a message on stderr to block, 0 to allow.
#
# Ordinary pushes of a work branch pass. Rebase and amend pass too: they only
# become destructive with a force push, which is blocked.
#
# Protected branches: $PROTECTED_BRANCHES (default "main master").
#
# Limits, all on the safe side:
# - It matches on the command text, so a command that merely mentions one of
#   these (inside a quoted string, say) is blocked too.
# - "Am I on a protected branch" is asked of the hook's own working directory,
#   which is wrong for `cd elsewhere && git push` and `git -C elsewhere push`.
# - Without jq it matches against the raw payload.

set -u

input=$(cat)
if command -v jq >/dev/null 2>&1; then
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
else
  cmd=$input
fi
[ -n "$cmd" ] || exit 0

protected=${PROTECTED_BRANCHES:-"main master"}
ws='[[:space:]]'
seg='[^;&|]*'
end="(${ws}|\$)"
# "git", then any global options (-C dir, -c key=value, --no-pager ...), then a space
git="git(${ws}+(-[Cc]${ws}+[^[:space:]]+|--[a-z-]+(=[^[:space:]]+)?))*${ws}+"

block() {
  echo "BLOCKED: $1. This hook stops commands that destroy work or rewrite shared history; ask the user to run it if it is really needed." >&2
  exit 2
}

matches() { printf '%s' "$cmd" | grep -Eq -- "$1"; }

# --- pushes that rewrite or delete remote history
matches "${git}push${seg}${ws}(--force|--force-with-lease|--force-if-includes|-[a-zA-Z]*f[a-zA-Z]*)(${ws}|=|\$)" && block "force push"
matches "${git}push${seg}${ws}\+[^[:space:]]+" && block "force push (+refspec)"
matches "${git}push${seg}${ws}(--delete|-d|--mirror|--prune)${end}" && block "push that deletes remote refs"
matches "${git}push${seg}${ws}:[^[:space:]]" && block "push that deletes a remote ref"

# --- pushes to a protected branch
for branch in $protected; do
  matches "${git}push${seg}(${ws}|:|['\"]|refs/heads/)${branch}(${ws}|['\";&|]|\$)" && block "push to protected branch '${branch}'"
  if matches "${git}push"; then
    current=$(git symbolic-ref --short -q HEAD 2>/dev/null || true)
    [ "$current" = "$branch" ] && block "push while on protected branch '${branch}'"
  fi
done

# --- commands that discard local work
matches "${git}reset${seg}${ws}--hard" && block "git reset --hard"
matches "${git}clean${seg}${ws}(-[a-zA-Z]*f|--force)" && block "git clean --force"
matches "${git}branch${seg}${ws}(-D|-[a-zA-Z]*f|--force)${end}" && block "forced branch delete or move"
matches "${git}(checkout|switch)${seg}${ws}(-f|--force|--discard-changes)${end}" && block "forced checkout"
matches "${git}checkout${seg}${ws}\.${end}" && block "discarding all working-tree changes"
if matches "${git}restore${seg}${ws}(\.|\*)${end}"; then
  # `git restore --staged .` only unstages; anything touching the worktree discards work
  if ! matches "${git}restore${seg}${ws}(--staged|-S)${end}" || matches "${git}restore${seg}${ws}(--worktree|-W)${end}"; then
    block "discarding all working-tree changes"
  fi
fi
matches "${git}stash${ws}+(drop|clear)" && block "git stash drop/clear"
matches "${git}worktree${ws}+remove${seg}${ws}(-f|--force)${end}" && block "forced worktree removal"

# --- commands that destroy history or the repository itself
matches "${git}reflog${ws}+expire" && block "git reflog expire"
matches "${git}update-ref${seg}${ws}-d${end}" && block "git update-ref -d"
matches "${git}gc${seg}${ws}--prune" && block "git gc --prune"
matches "${git}filter-(branch|repo)" && block "history rewrite"
matches "rm${ws}${seg}-[a-zA-Z]*[rR][a-zA-Z]*${seg}(${ws}|/)\.git(${ws}|/|\$)" && block "deleting the .git directory"

exit 0
