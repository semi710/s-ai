# Architecture

s-ai is a nix flake module that closes over its own inputs (agent versions,
skill sources) and exposes a single `homeModules.s-ai`. Consumers import it,
set providers/plugins/etc., and s-ai renders the canonical layer into each
agent's native format.

## Repo layout

```
flake.nix                # flake-parts: homeModules.s-ai, packages (omp/pi/opencode/omo), test-home, checks
modules/default.nix      # canonical options: agents, plugins, mcp, providers, theme, prompts
modules/vault.nix        # shared vault memory rules + opencode slash commands
modules/agents/*.nix     # per-agent translation (omp/pi/opencode/claude)
modules/lib/skills.nix   # plugins -> per-agent home.file skill mappings
modules/lib/prompts.nix  # numbered markdown -> combined system prompt
modules/theme.nix        # base16 palette -> omp theme (66 slots)
modules/bash-permissions.json  # opencode bash permission map
packages/                # prebuilt release binaries (opencode, omo)
plugins/core/skills/     # the shared skill set
prompts/                 # numbered system-prompt files (01-git, ...)
testhost/                # scratch consumer for testing changes
```

## How the canonical layer becomes per-harness files

A plugin, MCP server, provider, palette, or prompt is declared once in the
canonical options. Each agent module (`modules/agents/<name>.nix`) reads the
canonical set and emits the harness's native config:

```text
Home Manager: s-ai.* settings + shared prompts and skills
  ├── OpenCode     ~/.config/opencode/  AGENTS.md, cli.json
  ├── oh-my-pi     ~/.omp/agent/        AGENTS.md, config.yml
  ├── pi           ~/.pi/agent/         AGENTS.md, models.json
  └── Claude Code  ~/.claude/           CLAUDE.md, settings.json (opt-in)
```

| Agent | MCP configuration | Providers | Theme |
|---|---|---|---|
| OpenCode | `programs.opencode` MCP integration | `provider` attribute set | Stylix via `cli.json` |
| oh-my-pi | `~/.omp/agent/mcp.json` | `models.yml` | Derived `s-ai-dark` and `s-ai-light` |
| pi | `~/.pi/agent/mcp.json` | `models.json` | `theme = "dark"` |
| Claude Code | `mcpServers` merged into `~/.claude.json` | Default Anthropic endpoint | Managed by Claude Code |

Each agent receives routed skills under `skills/` in its directory.
The optional [shared vault](guides/vault.md) stores notes separately.

### Skill routing

Each plugin owns a `skills.dir`. `skills.agents` decides which agents get
the skills symlinked. A plugin loaded through an agent's native mechanism
(ponytail via opencode's `.mjs` / pi's package system) *excludes* that agent
so skills are not double-registered. `skills.copyAllFiles` marks authored
skills: every file ships (checklists, templates) and SKILL.md front matter
is validated at eval time; vendored inputs ship SKILL.md only and get the
duplicate-name check, so upstream breakage cannot wedge eval.

### MCP schema translation

Each harness's MCP config schema differs:

- **opencode** accepts a `stdio` server with `command`/`args`/`env`, or a
  remote server with `type`/`url`/`headers`.
- **omp** is strict (`additionalProperties: false`): stdio takes
  `command`/`args`/`env`, http takes `type`/`url`/`headers`. Pi-only keys
  (lifecycle, directTools, autoApprove) are stripped and `{env:VAR}` values
  become env-var names.
- **pi** validates: url servers take `type` = `"http"`/`"streamable-http"` or
  no `type` at all; command servers take `"stdio"` or none. The canonical
  `type = "remote"` is translated away to `{ url, headers? }`.
- **claude** takes `command`/`args`/`env` for stdio and `type = "http"` for
  remote; harness-only keys are stripped, `{env:VAR}` becomes `${VAR}`
  substitution, and the set merges into `~/.claude.json`'s `mcpServers`.

Host-level `programs.mcp.servers` additions merge into the canonical set and
land in every agent, so a workstation-level `bitbucket` server reaches all
four.

## Declarative / imperative posture

- Read-only data (skills, mcp.json, models, themes, AGENTS.md) renders as
  store symlinks - agents read them, they cannot rot.
- Agent-editable settings (**omp**'s `config.yml`) render as **writable
  copies** via `home.activation`. The agents rewrite them at runtime; the
  next switch re-asserts the declared values.
- **OMO Native** is only a binary on PATH - omo owns and self-manages
  `~/.omo` entirely, nothing is rendered there.

## Secrets boundary

Providers accept only **env-var names** (`apiKeyEnv`), never values. The
store contains no secrets; the consumer exports values via sops or
session env.

## Sandboxing / isolation

- Each binary lives in its own store path; versions never clash with system
  packages.
- Renders are read-only symlinks; agent runtime state stays in its own home
  dir (`~/.omp`, `~/.pi`, `~/.config/opencode`).
- Agents are NOT OS-sandboxed by design - a coding agent needs repo write,
  git, network, and a TTY. Guardrails are the agents' own permission prompts
  (tuned via `extraSettings`) and per-invocation worktrees/VMs.

## Systems

The flake lists `x86_64-linux`, `aarch64-linux`, `aarch64-darwin` manually
rather than `nix-systems/default`: that includes `x86_64-darwin`, which
llm-agents publishes no packages for. This is the actual support
intersection of the agent inputs.
