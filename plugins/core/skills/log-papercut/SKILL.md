---
name: log-papercut
description: File a friction report when a tool, skill, or flow isn't working as expected. Always available - use whenever you're struggling with an error, a wrong flag, a silent failure, or unexpected behavior.
type: skill
---

# Log Papercut

When you hit friction - a tool rejects a flag its help text lists, a
command exits 0 on an error, a query returns nothing when it should
match, a skill instruction is ambiguous - file a report. This creates a
flywheel: future sessions (including yours) can look up known workarounds.

## When to file

- You retried the same command more than twice
- A `--help` flag shows an option the tool rejects
- A command returns success (exit 0) but the output is wrong or empty
- A skill's instruction doesn't match how the tool actually behaves
- You spent more than 3 turns on something that should take 1
- An MCP tool silently returns wrong data (different shape, missing fields)

Do NOT file reports for: your own reasoning errors, model limitations,
or anything a better prompt would fix. File friction with the
environment, not with yourself.

## How to file

Write a JSON object to `~/.local/share/papercuts/` (create it with
`mkdir -p` if needed). One file per report, named
`YYYY-MM-DD-HHMMSS-{slug}.json`:

```json
{
  "skill": "which skill you were running, or \"none\"",
  "tool": "the tool or command that failed",
  "tried": "what you did, concretely - the exact command or call",
  "expected": "what you thought would happen",
  "actual": "what happened instead - include exit code if non-zero",
  "suggested_fix": "what would have prevented this",
  "workaround": "what you did instead, if anything",
  "session": "agent name and model you're running in"
}
```

## After filing

Continue your task. If you found a workaround, use it. If not, tell the
user what you filed and ask whether to proceed differently.

## Reading past papercuts

Before fighting an error, check `~/.local/share/papercuts/` for a
matching report. If one exists, try its workaround first.
