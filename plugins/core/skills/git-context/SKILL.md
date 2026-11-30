---
name: git-context
description: Get the full git state in one call - branch, upstream tracking, status, diff stats, and recent commits. Use instead of running multiple git commands separately.
type: skill
---

# Git Context

Instead of running `git status`, `git diff --stat`, `git log`, and
`git branch` as separate turns (each costing a model round-trip), run
the bundled script once and get everything.

## Usage

```bash
bash <skills-dir>/git-context/git-context.sh
```

The script outputs structured sections:

- **BRANCH**: current branch name (or detached HEAD)
- **UPSTREAM**: tracking branch with ahead/behind counts
- **STATUS**: short-form working tree status
- **DIFF STAT (unstaged)**: line-level summary of unstaged changes
- **DIFF STAT (staged)**: line-level summary of staged changes
- **RECENT COMMITS**: last 5 commits, one line each

## When to use

- At the start of any task that touches git (replaces 4-6 tool calls)
- Before creating a commit (see what's staged vs unstaged in one shot)
- Before a code review (get the diff context immediately)
- When asked "what's the state of the repo?"

## When NOT to use

- You need the actual diff content (use `git diff` for that)
- You need to modify git state (this is read-only)
- You're in a non-git directory (the script will exit with an error)
