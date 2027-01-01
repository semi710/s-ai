# Installation

Use Nix with flakes enabled on `x86_64-linux`, `aarch64-linux` or
`aarch64-darwin`. Try a binary on its own or use Home Manager to share
configuration across agents.

## Configure Home Manager

Add this input to your existing flake:

```nix
inputs.s-ai.url = "github:semi710/s-ai";
```

Bind `s-ai` alongside `home-manager` and `nixpkgs` in your `outputs`
arguments. In the resulting attribute set, include the module where the
flake inputs are in scope:

```nix
homeConfigurations.alex = home-manager.lib.homeManagerConfiguration {
  pkgs = nixpkgs.legacyPackages.x86_64-linux;
  modules = [ s-ai.homeModules.s-ai ./home.nix ];
};
```

Replace `alex` and the system with your own values. The module carries
its own inputs. Add these settings inside your existing `home.nix` module:

```nix
s-ai.providers.example = {
  baseUrl = "http://localhost:8080/v1";
  apiKeyEnv = "EXAMPLE_API_KEY";
  models = [ "model-large" "model-fast" ];
  defaultModel = "model-large";
};
s-ai.defaultProvider = "example";
```

This builds without a live provider. Before sending a request, replace the
endpoint and model IDs with values from your gateway. Set `EXAMPLE_API_KEY`
in the agent's environment, never as a literal in the flake. See
[Providers](../options/index.md#providers) for dual-protocol gateways.

## Check before switching

```bash
nix build .#homeConfigurations.alex.activationPackage
ls -l result/home-files/.config/opencode/AGENTS.md
```

Review the generated prompts, permissions and MCP servers. The default
`everything` filesystem server points at your home directory. Apply your
usual Home Manager switch only after reviewing the result.

## Try a binary without Home Manager

```bash
nix run github:semi710/s-ai#omp        # oh-my-pi
nix run github:semi710/s-ai#pi         # pi
nix run github:semi710/s-ai#opencode   # opencode
nix run github:semi710/s-ai#omo        # OmO Native
```

Each binary uses its existing user configuration. Running the package
alone does not install the shared skills, prompts or provider settings.

## Local checkout while developing

Run this from the flake that defines `homeConfigurations.alex`. Replace
`alex` and `../s-ai` with your configuration name and checkout path.
The override applies to one build and leaves `flake.lock` unchanged.

```bash
nix build .#homeConfigurations.alex.activationPackage --override-input s-ai ../s-ai
```

Once the change is available upstream, update the pinned revision:

```bash
nix flake update s-ai
```

## First build note

omp installs as a prebuilt release binary (upstream's `nix-release`
branch); the `omp-src` input is a source checkout that feeds theme rendering
only. Nothing compiles from Rust on the first build.
