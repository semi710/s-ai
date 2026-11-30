# Writing Skills

A skill is a `SKILL.md` file in a plugin's skills directory. The agent
loads the name and description (front matter) always, the body when the
skill runs, and bundled scripts on demand. This guide covers quality,
structure, and the patterns that make skills worth maintaining.

## Anatomy

```
skills/
  my-skill/
    SKILL.md          # front matter + instructions
    script.sh         # optional bundled script (Code Mode)
    reference.md      # optional reference loaded on demand
```

### Front matter (always loaded, ~100 tokens)

```yaml
---
name: my-skill
description: One sentence - what it does and when to use it
type: skill
---
```

The description is the only thing the agent sees when deciding whether
to load the skill. Be specific: "Find and load the right skill for a
task" beats "Help with skills."

### Body (loaded when the skill runs, max 500 lines)

Keep it under 500 lines. The linter (`modules/lib/skills.nix`) rejects
authored skills that exceed this. If a skill needs more, split it or
move detail into a reference file loaded on demand.

## Quality guidelines

Distilled from what makes skills work at scale:

1. **Numbered steps, one objective each.** Each step has a concrete
   command and a way to verify it succeeded before moving on.
2. **Error recovery table.** List the failures the skill can hit and
   their fixes. "Try again" doesn't count.
3. **Concrete over abstract.** "Run `git diff --cached`" beats "check
   the staged changes."
4. **When to use / when NOT to use.** Prevents the skill from firing on
   tasks it doesn't help with.

## Code Mode: scripts over LLM turns

Deterministic tool flows (run a query, check git state, list PRs) cost
tokens and context when the LLM runs each command as a separate turn.
Move them into a bundled script the skill calls once.

```
skills/
  git-context/
    SKILL.md          # tells the agent to run git-context.sh
    git-context.sh    # one call: branch + status + diff + log
```

The `git-context` skill is the reference example: it replaces 4-6 git
calls with one script execution.

### When to use Code Mode

- The same sequence of tool calls repeats across sessions
- The flow is deterministic (no judgment needed between steps)
- Tool definition loading costs more than the result (50k+ tokens of
  MCP tool definitions for a one-line answer)

### When NOT to use Code Mode

- The flow requires judgment (which table to query, which file to edit)
- The result needs interpretation the LLM provides
- The flow runs rarely (the script overhead isn't worth it)

## Skill tiers

| Tier | Loaded | Examples |
|------|--------|----------|
| Always-on | every session | log-papercut, find-skills, git-context |
| Core | recommended, opt-out | code-review, think-deeper, git-wisdom |
| Opt-in | user enables | workmux, understand-anything |

In s-ai, `plugins.core` is always-on (it's `mkDefault true`). Plugins
like `workmux` are opt-in (`mkDefault false`). Consumers can flip any
plugin.

## Spec-first

For complex skills, write a `spec.md` before the `SKILL.md`:

- **Goal**: what the skill produces
- **Required tools**: which tools the skill must use
- **Forbidden tools**: which tools the skill must not use
- **Target agents/models**: where it's expected to run

The `sisyphus-design` skill's template and checklist are the reference
for this pattern. Skill Workshop (future) will compile `SKILL.md` from
the spec, recompiling when models or agents change.

## The papercut flywheel

When an agent hits friction (wrong flag, silent error, broken skill
instruction), the `log-papercut` skill files a structured report to
`~/.local/share/papercuts/`. Review these periodically:

```bash
ls ~/.local/share/papercuts/
cat ~/.local/share/papercuts/*.json | jq .
```

Each report tells you what broke, what was expected, and a suggested
fix. Fixing one papercut improves every future session that would have
hit the same friction.
