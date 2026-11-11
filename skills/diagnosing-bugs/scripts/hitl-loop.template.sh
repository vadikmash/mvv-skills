#!/usr/bin/env bash
# Human-in-the-loop reproduction loop.
# Copy this file outside the repo and edit the steps below (they are examples).
# The user runs it in their own terminal, follows the prompts, and pastes the
# captured block back to the agent.
#
# Usage:
#   bash hitl-loop.template.sh
#
# Two helpers:
#   step "<instruction>"          → show instruction, wait for Enter
#   capture VAR "<question>"      → show question, read response into VAR
#
# At the end, captured values are printed as KEY=VALUE lines. Read them as
# plain text; never eval them.
#
# `capture` prints its value back to the terminal, where the agent reads it,
# so capture observations, and leave signing in to the user as a `step`.

set -euo pipefail

step() {
  printf '\n>>> %s\n' "$1"
  printf '    [Enter when done] ' >&2
  read -r _ || { echo "stdin closed: run this in an interactive terminal" >&2; exit 2; }
}

capture() {
  local var="$1" question="$2" answer
  printf '\n>>> %s\n' "$question"
  printf '    > ' >&2
  read -r answer || { echo "stdin closed: run this in an interactive terminal" >&2; exit 2; }
  printf -v "$var" '%s' "$answer"
}

# --- edit below ---------------------------------------------------------

step "Open the app at http://localhost:3000 and sign in."

capture ERRORED "Click the 'Export' button. Did it throw an error? (y/n)"

capture ERROR_MSG "Paste the error message (or 'none'):"

# --- edit above ---------------------------------------------------------

printf '\n--- Captured ---\n'
printf 'ERRORED=%s\n' "$ERRORED"
printf 'ERROR_MSG=%s\n' "$ERROR_MSG"
