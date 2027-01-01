# s-ai

Switch coding agents without rebuilding your setup. Define a review checklist,
model provider or MCP server once in Home Manager. **s-ai** writes the files
each enabled agent expects.

OpenCode, oh-my-pi and pi are enabled by default. Claude Code is opt-in.
You choose which agents receive each skill.

## Start here

- [Install s-ai](guides/installation.md) to try a binary or build a Home Manager configuration.
- [Walk through a bug fix](guides/workflows.md) from a failing test to a reviewed change.
- [Share memory](guides/vault.md) to pick up unfinished work in a different agent.
- [Write a skill](guides/skills.md) to turn a repeated procedure into reusable instructions.

## What changes when you switch agents?

Suppose you want every agent to verify a bug fix before reporting success.
Write one file named `team-prompts/70-verification.md`:

```markdown
Reproduce the bug before editing. After the fix, rerun the same check.
Report the command, its result and anything you could not verify.
```

Add the directory to your Home Manager configuration:

```nix
s-ai.prompts.dirs = [ ./team-prompts ];
```

After activation, OpenCode, oh-my-pi and pi receive the rule in `AGENTS.md`.
Claude Code receives it in `CLAUDE.md` when enabled. This shares instructions,
not chat history. A rule can ask for tests; only a test runner can prove they passed.

See [Architecture](architecture.md) for file locations, [Agents](agents/index.md)
for differences between tools and [Options](options/index.md) for defaults.
