{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  ...
}:
let
  # upstream code-yeongyu/oh-my-openagent native release. The opencode
  # plugin integration is inert on OpenCode 2 (agents, tools and hooks
  # do not register against the v2 plugin api), so only the standalone
  # binary ships.
  version = "5.1.210";
  asset =
    {
      "aarch64-darwin" = {
        name = "omo-darwin-arm64";
        hash = "sha256-ohoxSoKnzN+3I+TsvRdPY+fuYWFS5Zyc0UM2dkq3X8o=";
      };
      "x86_64-linux" = {
        name = "omo-linux-x64";
        hash = "sha256-aig/QZl163yfdelc94QYIRUTLtIsOTsYDg+6wTDXL2A=";
      };
      "aarch64-linux" = {
        name = "omo-linux-arm64";
        hash = "sha256-FAE0KFebnhRp4F23ANIuDs+tYjpsnnYSME6VzI3pufw=";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "omo-release: unsupported system ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "omo";
  inherit version;

  src = fetchurl {
    url = "https://github.com/code-yeongyu/oh-my-openagent/releases/download/v${version}/${asset.name}";
    sha256 = asset.hash;
  };

  # bun --compile keeps the BUN_COMPILED payload pointer in an ELF gap no
  # section header covers; binutils-wrapper's strip rewrites through BFD,
  # zeroes it and boots the binary as plain bun. Keep strip away (same as
  # packages/opencode-release.nix).
  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;
  dontUnpack = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm 755 $src $out/bin/omo
    runHook postInstall
  '';

  meta = {
    description = "OmO Native - standalone multi-model agent harness (oh-my-openagent)";
    mainProgram = "omo";
    license = lib.licenses.mit;
    platforms = [
      "aarch64-darwin"
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
