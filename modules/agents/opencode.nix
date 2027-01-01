# opencode agent: settings via the upstream home-manager module, plus the
# OmO Native binary and the rendered AGENTS.md and skills.
{ inputs }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.s-ai.agents.opencode;

  combinedSystemPrompt = import ../lib/prompts.nix lib (
    lib.optional config.s-ai.prompts.builtin ../../prompts ++ config.s-ai.prompts.dirs
  );
  skillsMod = import ../lib/skills.nix {
    inherit lib;
    plugins = lib.filterAttrs (_: p: p.enable) config.s-ai.plugins;
  };

  providers = lib.filterAttrs (
    _: p: p.enable && builtins.elem "openai" p.protocols
  ) config.s-ai.providers;
  defaultProvider = config.s-ai.providers.${config.s-ai.defaultProvider};
  defaultModel = "${config.s-ai.defaultProvider}/${defaultProvider.defaultModel}";

  omoPkg = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.omo;
  bashPermissions = builtins.fromJSON (builtins.readFile ../bash-permissions.json);

  # .mjs plugins from enabled s-ai plugins (e.g. ponytail)
  opencodePlugins = lib.filter (p: p != null) (
    lib.mapAttrsToList (_: p: p.opencodePlugin) (
      lib.filterAttrs (_: p: p.enable && p.opencodePlugin != null) config.s-ai.plugins
    )
  );

  # stylix's opencode target dropped the theme name into the v1
  # programs.opencode.tui; v2 warns when tui is set and reads the theme
  # from themes.<name> instead
  tuiTheme =
    if
      config.programs ? opencode && config.programs.opencode ? tui && config.programs.opencode.tui ? theme
    then
      config.programs.opencode.tui.theme
    else if
      config.programs ? opencode
      && config.programs.opencode ? themes
      && config.programs.opencode.themes ? stylix
    then
      "stylix"
    else
      null;
in
{
  options.s-ai.agents.opencode = {
    omo = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "OmO Native harness (standalone binary on PATH). The opencode plugin integration is inert on OpenCode 2 - agents, tools and hooks do not register - so only the native binary is provided; omo self-manages ~/.omo.";
    };
    claudeAuth = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "opencode-claude-auth plugin: adds \"Import Claude Code subscription\" to /connect > Anthropic, so opencode reads the OAuth token from Claude Code's credential store instead of an API key";
    };
    extraSettings = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      description = "attrs deep-merged last into programs.opencode.settings";
    };
    extraCliSettings = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      description = "attrs deep-merged last into the rendered v2 cli.json";
    };
    autoApprove = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "websearch"
        "webfetch"
      ];
      description = ''
        Permission actions allowed without prompting. Each entry becomes a
        native v2 rule (action, resource "*", allow) appended after
        extraSettings; evaluation is last-match-wins, so these stand over
        the v1 permission map and consumer rules. "*" allows everything -
        edits, unlisted shell commands - and also overrides the curated
        .env read/grep asks, so prefer specific actions.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.sessionVariables = {
      OPENCODE_ENABLE_EXA = 1;
    };

    home.packages = [
      omoPkg
      pkgs.nodejs
      pkgs.bun
    ];

    home.file =
      skillsMod.files
      // {
        ".config/opencode/AGENTS.md".text = combinedSystemPrompt;
        # v2 reads cli.json; our home-manager pin renders only the v1-named
        # tui.json, so the terminal-client config is rendered here until
        # home-manager ships programs.opencode.cli
        ".config/opencode/cli.json".text = builtins.toJSON (
          lib.recursiveUpdate (
            {
              "$schema" = "https://opencode.ai/v2/cli.json";
              plugins =
                opencodePlugins
                ++ lib.optional cfg.claudeAuth "opencode-claude-auth@latest"
                ++ [
                  # TUI vim editing (replaces the dormant ocv fork's
                  # built-in vim); pinned - the plugin is terminal-side in
                  # cli.json only, not the server plugin list
                  {
                    package = "opencode-vim@0.0.30";
                    options.vim = {
                      keymaps.insert = { "jk" = "normal"; };
                    };
                  }
                  # /btw side questions kept in a reopenable sidebar list;
                  # terminal-side, cli.json only
                  {
                    package = "@mensa/btw@0.1.0";
                  }
                ];
              scroll.acceleration = true;
            }
            // lib.optionalAttrs (tuiTheme != null) {
              theme = if builtins.isAttrs tuiTheme then tuiTheme else { name = tuiTheme; };
            }
          ) cfg.extraCliSettings
        );
      };

    programs.opencode = {
      enable = true;
      package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.opencode;
      enableMcpIntegration = true;
      web = {
        enable = lib.mkDefault false;
        extraArgs = [ "--mdns" ];
      };
      settings = lib.mkMerge [
        {
          autoupdate = true;
          model = defaultModel;
          # opencode provider format: { name, modalities, ... } per model
          provider = lib.mapAttrs (name: p: {
            npm = "@ai-sdk/openai-compatible";
            name = name;
            options = {
              baseURL = p.baseUrl;
              apiKey = "{env:${p.apiKeyEnv}}";
              timeout = p.timeout;
            };
            models = lib.listToAttrs (
              map (
                m:
                let
                  id = if builtins.isString m then m else m.id;
                  mm = if builtins.isString m then null else m;
                in
                lib.nameValuePair id (
                  {
                    name = id;
                    modalities = {
                      input = [
                        "text"
                        "image"
                      ];
                      output = [ "text" ];
                    };
                  }
                  # opencode v2 renamed contextWindow -> limit; the schema
                  # requires both context and output, so models missing either
                  # fall back to opencode's models.dev catalog
                  // lib.optionalAttrs (mm != null && mm.contextWindow != null && mm.maxTokens != null) {
                    limit = {
                      context = mm.contextWindow;
                      output = mm.maxTokens;
                    };
                  }
                )
              ) p.models
            );
          }) providers;
          permission = {
            read = {
              "*" = "allow";
              ".env*" = "ask";
              "**/.env*" = "ask";
            };
            grep = {
              "*" = "allow";
              ".env*" = "ask";
              "**/.env*" = "ask";
            };
            glob = "allow";
            list = "allow";
            bash = bashPermissions;
          };
          plugin =
            opencodePlugins
            ++ lib.optional cfg.claudeAuth "opencode-claude-auth@latest";
          default_agent = "sisyphus";
          agent = {
            sisyphus = {
              prompt = ''
                Commit hygiene: NEVER set --author to yourself or add Co-authored-by trailers for the AI agent. Always commit as the repository's configured git identity. Never commit or push without explicit user approval.
              '';
            };
          };
        }
        cfg.extraSettings
        {
          # final merge branch: these rules land after every other
          # permissions list; v2 evaluation is last-match-wins
          permissions = map (action: {
            inherit action;
            resource = "*";
            effect = "allow";
          }) cfg.autoApprove;
        }
      ];
    };
  };
}
