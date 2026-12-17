#!/usr/bin/env bash
# Stop hook: when the tree has uncommitted changes, the fast checks must pass before Claude stops.
# A second stop in a row (stop_hook_active) is let through so Claude can explain a check it cannot fix.
input=$(cat)
if printf '%s' "$input" | grep -Eq '"stop_hook_active" *: *true'; then exit 0; fi
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
[ -n "$(git status --porcelain 2>/dev/null)" ] || exit 0
if out=$(./dev check --fast 2>&1); then exit 0; fi
{
  echo "./dev check --fast fails on your uncommitted changes. Fix it (./dev fix handles formatting),"
  echo "or say plainly why it cannot pass yet."
  printf '%s\n' "$out"
} >&2
exit 2
