#!/usr/bin/env bash
# git-context - one-shot git state for AI agents
# Replaces 4-6 separate git calls with one structured output
set -euo pipefail

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ERROR: not inside a git repository" >&2
  exit 1
fi

echo "=== BRANCH ==="
git branch --show-current 2>/dev/null || echo "(detached HEAD)"

echo ""
echo "=== UPSTREAM ==="
upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)
if [ -n "$upstream" ]; then
  ahead=$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo "?")
  behind=$(git rev-list --count 'HEAD..@{u}' 2>/dev/null || echo "?")
  echo "$upstream (ahead $ahead, behind $behind)"
else
  echo "(no upstream configured)"
fi

echo ""
echo "=== STATUS ==="
git status --short

echo ""
echo "=== DIFF STAT (unstaged) ==="
git diff --stat

echo ""
echo "=== DIFF STAT (staged) ==="
git diff --cached --stat

echo ""
echo "=== RECENT COMMITS ==="
git log --oneline -5
