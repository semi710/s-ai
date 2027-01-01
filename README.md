# s-ai

Configure **OpenCode, oh-my-pi, pi and Claude Code** from one Home Manager
module. Write a review checklist once, share tools and providers, and keep
each agent's settings in its native format.

[Installation](docs/guides/installation.md) · [Agent workflows](docs/guides/workflows.md) · [Shared memory](docs/guides/vault.md) · [Architecture](docs/architecture.md) · [Documentation site](https://s-ai.semi.sh/)

## Try it

```bash
nix run github:semi710/s-ai#omp
nix build github:semi710/s-ai#test-home
```

The first command runs oh-my-pi with your existing settings. The second
builds the [example home](testhost/home.nix) without activating it.
Inspect `result/home-files/` to compare the generated files.

## Example: hand off a bug fix

Start with a failing test in one agent. Use a separate worktree for an
independent change, then run the tests on the combined diff. Record the
result and the next command in Markdown so a different agent can resume.

```nix
s-ai.plugins.workmux.enable = true;
s-ai.vault.enable = true;
```

Both features are optional. Workmux provides a binary and workflow skills.
The vault adds shared instructions plus `/queue`, `/tasks`, `/tasks-global`,
`/memory` and `/journal` in OpenCode. Create the notes directory yourself
and configure sync separately. s-ai does not schedule work or enforce tests.

## Use

```nix
# flake.nix
inputs.s-ai.url = "github:semi710/s-ai";

# Inside homeManagerConfiguration, with inputs in scope
modules = [ inputs.s-ai.homeModules.s-ai ./home.nix ];
```

The module closes over its own inputs (agent versions, skill sources), so
consumers need no specialArgs. Providers are consumer config; secrets never
enter the store - only env-var names are rendered.

```nix
s-ai.providers.example = {
  baseUrl = "https://your-openai-compatible-grid.example";
  apiKeyEnv = "EXAMPLE_API_KEY";    # export the value yourself (sops, etc.)
  protocols = [ "openai" "anthropic" ];  # default [ "openai" ]; anthropic feeds claude
  models = [ "model-large" "model-fast" ];
  defaultModel = "model-large";
};
s-ai.defaultProvider = "example";
s-ai.theme.palette = config.lib.stylix.colors;  # optional: raw stylix colors work as-is
```

The claude agent is opt-in (`s-ai.agents.claude.enable = true`) and needs
the unfree `claude-code` package allowed in `nixpkgs.config`, or substitute
your own build via `s-ai.agents.claude.package`.

## Options

### Agents

| Option | Default | Description |
|---|---|---|
| `s-ai.agents.opencode.enable` | `true` | opencode (writes `~/.config/opencode`) |
| `s-ai.agents.omp.enable` | `true` | oh-my-pi (writes `~/.omp/agent`) |
| `s-ai.agents.pi.enable` | `true` | pi (writes `~/.pi/agent`) |
| `s-ai.agents.omp.prewalk` | `true` | strong model plans, smol role implements (cost/quality dial) |
| `s-ai.agents.omp.advisor` | `true` | second-opinion reviewer on stop |
| `s-ai.agents.omp.advisorModel` | `null` | model id for the advisor role (unarmed when null) |
| `s-ai.agents.omp.smolModel` | `null` | model id for the smol role - prewalk execution, commits, background tasks (unarmed when null) |
| `s-ai.agents.omp.memory` | `true` | local SQLite per-project memory (mnemopi) |
| `s-ai.agents.omp.extraSettings` | `{}` | deep-merged last into `programs.omp.settings` |
| `s-ai.agents.pi.vimMotions` | `true` | vim-motions-pi plugin upstream (jk escape, OSC 52 yank) |
| `s-ai.agents.pi.copyMode` | `false` | pi-copy-mode + pi-xsettings (vim transcript copy/annotations) |
| `s-ai.agents.pi.extraPackages` | `[]` | extra pi package specs (npm:, git:, paths) |
| `s-ai.agents.pi.clipboardCommand` | `null` | OSC 52 command for vim-motions (your `copy` tool) |
| `s-ai.agents.pi.extraSettings` | `{}` | deep-merged last into pi settings |
| `s-ai.agents.claude.enable` | `false` | claude (writes `~/.claude`) - opt-in, unfree package |
| `s-ai.agents.claude.package` | `pkgs.claude-code` | claude-code package override |
| `s-ai.agents.claude.extraSettings` | `{}` | deep-merged last into `~/.claude/settings.json` |
| `s-ai.agents.opencode.omo` | `true` | OmO Native currently installs whenever OpenCode is enabled, regardless of this flag. |
| `s-ai.agents.opencode.claudeAuth` | `true` | Claude subscription import plugin |
| `s-ai.agents.opencode.extraSettings` | `{}` | OpenCode server overrides before final permission rules |
| `s-ai.agents.opencode.extraCliSettings` | `{}` | Terminal overrides in `cli.json` |
| `s-ai.agents.opencode.autoApprove` | `[ "websearch" "webfetch" ]` | Actions allowed without prompting; rules are appended last |

`omo` is **OmO Native**, a standalone program. Run `omo setup --yes` once
to import settings. OmO manages `~/.omo` itself. `omp` is **oh-my-pi**.

### Plugins

A plugin is a skills directory plus loading hooks. `skills.agents` decides
which agents get the skills symlinked; plugins loaded through an agent's own
mechanism (ponytail via opencode's `.mjs` / pi's package system) exclude that
agent so skills are not double-registered.

| Builtin | Default | What |
|---|---|---|
| `core` | enabled | the shared skill set (`plugins/core/skills`) - required |
| `ponytail` | enabled | lazy-dev skill; opencode plugin + pi package + omp symlink |
| `claude-code` | enabled | frontend-design skill, vendored from claude-code |
| `workmux` | disabled | worktree/tmux workflow skills |

```nix
s-ai.plugins.workmux.enable = true;

# your own plugin
s-ai.plugins.my-tools = {
  enable = true;
  skills.dir = ./my-skills;             # <name>/SKILL.md dirs
  skills.agents = [ "omp" "pi" ];       # default: all four
  skills.copyAllFiles = true;           # ship every file + validate front matter
  env.MY_TOOL_MODE = "1";               # exported while enabled
};
```

`copyAllFiles` also gates eval-time validation: authored skills must have
valid SKILL.md front matter (name + description); vendored inputs only get
the duplicate-name check, so upstream breakage cannot wedge eval.

### MCP

`s-ai.mcp.servers` is the canonical set (git, fetch, everything, playwright,
deepwiki, nixos, context7, grep_app, codegraph by default); consumer and
host-level `programs.mcp.servers` additions merge in and land in every
agent. Work-specific tiers belong to the consumer:

```nix
s-ai.mcp.servers.my-work-tool = {
  command = "my-work-tool";
  env.MY_WORK_TOKEN = "{env:MY_WORK_TOKEN}";
};
```

### Providers

`s-ai.providers.<name>` (LLM gateways): `baseUrl`, `apiKeyEnv`, `protocols`,
`timeout`, `models`, `defaultModel`. `protocols = [ "openai" ]` (the
default) renders into pi/omp/opencode; add `"anthropic"` for claude (a
gateway like LiteLLM can serve both from one `baseUrl`).
`s-ai.defaultProvider` selects the default provider. Claude Code uses it
as its single endpoint.

### Prompts

Each `AGENTS.md` (`CLAUDE.md` for Claude Code) combines numbered Markdown
files. s-ai ships the builtin set (01-git, 02-before-you-code,
03-code-comments, 04-docs, 05-nix, 06-fixes); add your own rules or override builtin
files by name:

```nix
s-ai.prompts.dirs = [ ./my-prompts ];   # 06-docker.md, 90-team-rules.md, ...
# same-named files override builtins: your 03-code-comments.md replaces ours
s-ai.prompts.builtin = false;           # ship only your own set
```

## Declarative / imperative posture

Read-only data (skills, mcp.json, models, themes, AGENTS.md) renders as
store symlinks - agents read them, they cannot rot. claude's
`~/.claude.json` gets its `mcpServers` merged at activation instead: the
file is claude's live state, so a symlink would freeze it and a copy would
clobber it. Agent-editable settings
(omp's `config.yml`) render as a writable copy: runtime changes (e.g. omp's
`/settings`) work and survive until the next switch, which re-asserts the
declared values.

## Isolation stance

- Each binary lives in its own store path; versions never clash with system
  packages (nix paths, no global installs).
- Agents keep runtime state in their own directories. Share selected notes
  through the vault rather than syncing their databases.
- Providers store environment variable names. Supply keys at runtime through your shell or secret manager.
- Agents are NOT OS-sandboxed by design: a coding agent needs repo write,
  git, network, and a TTY. The guardrails that fit that reality are the
  agents' own permission prompts (tuned via `extraSettings`) and running
  risky work in worktrees/VMs per invocation.

## Layout

```
modules/default.nix      canonical options + builtin plugin/MCP defaults
modules/vault.nix        shared memory rules and OpenCode commands
modules/agents/*.nix     per-agent translation of the canonical layer
modules/lib/skills.nix   plugins -> per-agent home.file skill mappings
modules/lib/prompts.nix  numbered markdown -> combined system prompt
modules/theme.nix        base16 palette -> omp theme (66 slots)
plugins/core/skills/     the shared skill set
prompts/                 numbered system-prompt files (01-git, ...)
testhost/                scratch consumer for testing changes
```

Bump agents with `nix flake update <input>`. omp installs as a prebuilt
release binary (upstream's `nix-release` branch); nothing compiles from Rust.
