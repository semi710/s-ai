---
name: find-skills
description: Find and load the right skill for a task. Use when you're not sure which skill applies, or when you want to see what skills are available.
type: skill
---

# Find Skills

With many skills installed, the right one for a task isn't always
obvious. This skill helps you discover and select the right one.

## Steps

1. Find your skills directory. Check these paths in order, use the first
   that exists:
   - `~/.config/opencode/skills/` (opencode)
   - `~/.pi/agent/skills/` (pi)
   - `~/.omp/agent/skills/` (omp)
   - `~/.claude/skills/` (claude)

2. List all `SKILL.md` files in that directory:
   ```bash
   find <skills-dir> -name SKILL.md -maxdepth 2 2>/dev/null
   ```

3. Read the first 6 lines of each `SKILL.md` to extract `name` and
   `description` from the front matter. Do NOT read the full body of
   every skill - that wastes context. Just the front matter.

4. Match the user's task against each skill's description. Prefer
   specificity: a skill named `open-pr` beats `code-review` for creating
   a pull request, even though both touch PRs.

5. If one matches clearly, load it (read the full `SKILL.md`) and
   proceed with the task using that skill's instructions.

6. If multiple match, list the candidates with one-line descriptions
   and ask the user to pick.

7. If none match, say so - don't force a fit. Proceed without a skill
   or suggest the user create one.
