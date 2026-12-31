{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  gnutar,
  autoPatchelfHook,
  ...
}:
let
  # upstream sst/opencode release; TUI vim editing comes from the
  # opencode-vim plugin (Tarquinen, wired in modules/agents/opencode.nix)
  # - the old ocv fork went dormant at upstream 2.3.0 (2026-11-20)
  version = "2.7.0";
  asset =
    {
      "aarch64-darwin" = {
        name = "opencode-darwin-arm64.zip";
        hash = "sha256-JBuEajAIxrXKCR9Q2c7c/OvSGymNUem4PEUbsoIaBVw=";
      };
      "x86_64-linux" = {
        name = "opencode-linux-x64.tar.gz";
        hash = "sha256-2jB5rQqA+ixMdRrFoU4db3h38lKcvEF6A5/lY+cXHGA=";
      };
      "aarch64-linux" = {
        name = "opencode-linux-arm64.tar.gz";
        hash = "sha256-Fe006/aCVqhrgIzL2Z0y6atlQYZIfAbYGZrLZi7bSYo=";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "opencode-release: unsupported system ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "opencode";
  inherit version;

  src = fetchurl {
    url = "https://github.com/sst/opencode/releases/download/v${version}/${asset.name}";
    sha256 = asset.hash;
  };

  nativeBuildInputs =
    if stdenvNoCC.hostPlatform.isDarwin then
      [ unzip ]
    else
      [
        gnutar
        autoPatchelfHook
      ];

  dontConfigure = true;
  dontBuild = true;
  dontUnpack = true;

  # bun --compile keeps the 8-byte BUN_COMPILED payload pointer in a gap
  # no section header covers (the .bun header is repointed at the embedded
  # payload). GNU strip rewrites the ELF through BFD and drops gap content,
  # zeroing that pointer, so the binary boots as plain bun (bun's help
  # text) instead of opencode. autoPatchelfHook propagates binutils-wrapper,
  # which arms the otherwise-inert stdenvNoCC strip phase - keep strip away.
  # Without the hook nothing strips, which is why the darwin build is fine.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    if [[ "$src" == *.zip ]]; then
      unzip -o "$src" -d $out/bin
    else
      tar xf "$src" -C $out/bin
    fi
    chmod 755 $out/bin/opencode
    runHook postInstall
  '';

  meta = {
    description = "OpenCode pre-built release";
    homepage = "https://github.com/sst/opencode";
    license = lib.licenses.mit;
    platforms = [
      "aarch64-darwin"
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "opencode";
  };
}
