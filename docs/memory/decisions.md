# Decisions

Architecture decisions and their reasons, newest first.

## OmO Native only, no opencode plugin wiring

The opencode plugin integration for oh-my-openagent is inert on OpenCode 2:
agents, tools and hooks never register. s-ai ships only the standalone `omo`
release binary on PATH (`packages/omo-release.nix`); omo self-manages
`~/.omo` and nothing is rendered there. New machines run `omo setup --yes`
once.

## opencode: upstream 2.7.0 + pinned opencode-vim plugin

The ocv fork (2.3.0) is dormant; s-ai now packages upstream OpenCode 2.7.0
(`packages/opencode-release.nix`). Vim editing moved to the terminal-side
`opencode-vim@0.0.30` plugin in the rendered `cli.json` (v2 config, rendered
by s-ai because the home-manager pin predates `programs.opencode.cli`).
Plugin version gates matter: some plugins require newer OpenCode versions
than the fork ever reached.

## Vault module: shared memory through the prompts pipeline

`s-ai.vault` renders the vault rules as a numbered prompt file
(`50-vault.md`), so every agent gets the same AGENTS.md section with the
configured path baked in. opencode additionally gets `/queue`, `/tasks`,
`/tasks-global`, `/memory` and `/journal` slash commands; other agents
follow the prompt rules alone.

## claude: MCP merges into `~/.claude.json`, settings.json symlinks

`settings.json` cannot carry MCP (no `mcpServers` in its schema); user-scope
servers live in `~/.claude.json`, which is also claude's live state file
(projects, onboarding). A store symlink would freeze its writes and a
writable copy would clobber the state, so activation merges only our
`mcpServers` key via jq. `settings.json` is read-only declarative config
and symlinks fine.

## claude agent: opt-in unfree, single endpoint from the default provider

Claude Code speaks the Anthropic Messages API against one base URL - there
is no provider grid in its config. The default provider renders as
`ANTHROPIC_BASE_URL`/`model`/`apiKeyHelper` and must declare protocol
`anthropic`. `ANTHROPIC_SMALL_FAST_MODEL` follows the default model: grid
ids are not claude aliases, so the built-in haiku fallback would 404. The
nixpkgs `claude-code` package is unfree, so `agents.claude.enable` defaults
to false and this flake allows exactly `claude-code` in its own per-system
pkgs (test-home, `.#claude-code`).

## Provider models are str-or-attrset with real context windows

omp assumes a 128k context for OpenAI-compatible models. Use a model ID
alone to accept the defaults, or set `id`, `contextWindow` and `maxTokens`
to pass the provider's limits to pi, omp and OpenCode.

## Deployment settings belong in the consuming configuration

Define providers, internal MCP servers and per-host settings in your own
Home Manager configuration. The example home uses a placeholder provider
so anyone can build it without access to a particular network or account.

## `~/.omo/omo.jsonc` is no longer rendered (historical)

Earlier revisions wrote `~/.omo/omo.jsonc` as a writable activation copy -
a store symlink broke OMO's migration engine ("Migration target is not an
omo config path"). Since the OmO Native switch nothing is rendered into
`~/.omo` at all; OmO owns the directory. Before changing an existing
configuration, inspect and back it up as described in
[Troubleshooting](../guides/troubleshooting.md).

## pi mcp.json: translate `type = "remote"` away

pi validates `type` strictly (http/streamable-http/stdio/absent). The
canonical remote form is rendered as `{ url, headers? }` for pi only; omp
keeps `type` because its schema requires it.

## Secrets are env-var names, never values

Providers take `apiKeyEnv`. The nix store is world-readable on multi-user
systems; values come from sops/session env at runtime.

## Read-only symlinks vs writable copies

Static files such as skills and prompts link to the Nix store. omp can
edit its writable `config.yml` during a session. Put lasting changes in
Home Manager because activation restores the declared settings.

## Manual `systems` list

`nix-systems/default` includes `x86_64-darwin`, which llm-agents publishes
no packages for. The three-system list is the actual support intersection
of the agent inputs.

## Testing local changes

Use a [one-build override](../guides/installation.md#local-checkout-while-developing)
to test a checkout without putting a machine-specific path in the shared flake.
