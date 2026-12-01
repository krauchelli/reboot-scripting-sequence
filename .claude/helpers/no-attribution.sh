#!/usr/bin/env bash
# PreToolUse(Bash) hook: block AI attribution in commit/push/PR commands. Exit 2 = block.
in=$(cat)
echo "$in" | grep -Eiq 'git +(-C +[^ ]+ +)?commit|gh +pr +(create|edit|comment|review)|gh +issue +(create|comment)' || exit 0
if echo "$in" | grep -Eiq 'co-authored-by|generated with|claude\.ai|claude code|noreply@anthropic|🤖'; then
  echo "BLOCKED: no AI attribution in commits/PRs (see CLAUDE.md). Remove it and retry." >&2
  exit 2
fi
