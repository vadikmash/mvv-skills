---
name: dev-cleanup
description: Reclaims local developer disk space by finding idle Git worktrees and dependency installs, verifying backups of local work, and cleaning JavaScript package caches and unused global tools. Use for a requested workspace cleanup or space audit.
---

# Dev cleanup

Start with the requested project root and a free-space reading on its volume. For “the last few days,” use four days unless the user specifies another window. An audit request ends with findings. A cleanup request authorizes the named categories.

## Find idle checkouts

- Discover repositories recursively, including linked checkouts with a .git file. Read Git's NUL-delimited worktree inventory once per common Git directory. Limit deletion to the requested roots and preserve primary and locked checkouts.
- Assess each checkout independently. Inspect recent file edits, untracked work, HEAD reflog activity and recent installs. Check running processes, working directories and open files, including tools running from dependency or cache directories. A historical commit date alone gives little evidence of last use.
- Before removal, inspect staged, unstaged, untracked and ignored files, submodules, current HEAD and local-only history. Remote-tracking refs can be stale. Preserve uncertain commits. Use ordinary Git worktree removal for clean checkouts. If local data would be lost, retain the checkout unless the user authorized backing it up and removing it.

## Back up local work before removal

Keep backups in a private local directory outside the checkouts. Ignored files may contain credentials. Record the original path, branch or detached HEAD, commit ID and index state. A Git bundle covers objects reachable from its advertised refs. Include worktree-local commits, relevant reflog tips and staged objects explicitly. Include working files, deletions, untracked and ignored files, executable bits and symlinks. Capture additional repository state for conflicts, submodules or ongoing Git operations. Keep restoration instructions with the backup.

Restore from the backup into an independent temporary repository without access to the source object store. Check Git integrity, HEAD, staged state and working-tree status. Compare file contents, types, permissions and link targets, including ignored files. Recheck source state and live use immediately before removal. If verification fails or new activity appears, retain the original. Use forced worktree removal only for an explicitly authorized checkout whose current contents match its verified backup. Verify both filesystem removal and Git deregistration, and keep the branch.

## Dependencies, caches and globals

- Associate each node_modules directory with its owning checkout or standalone project. Remove reproducible installs only in idle projects. Protect tracked files, embedded repositories, linked development packages and dependency paths shared with active projects. Handle symlinks without following them into another project.
- Discover npm, pnpm, Yarn and Bun paths from the installed tools. Inspect global prefixes across runtime versions as well as the current shell. Check configuration, scripts and processes for executable references before uninstalling a global package through its owning manager. Keep tools whose usage is uncertain.
- Prefer the manager's supported cache cleanup or store prune operation. Check its scope first. npm's cache root can also contain live npx environments. Preserve cache entries used by running tools. Distinguish shared stores, runtimes and global installs from download caches.
- Recheck disk space on the same volume. Report the observed net change, what was removed, preserved exceptions, and the local backup location when applicable. Concurrent jobs and shared filesystem blocks can affect the measured gain.
