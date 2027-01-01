# Obsidian Package Builders #
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
}: {
  mkTheme = {
    pname,
    meta ? {},
    ...
  } @ metadata:
    stdenvNoCC.mkDerivation {
      inherit pname;
      version = builtins.substring 0 7 metadata.rev;

      src = fetchFromGitHub {
        inherit (metadata) owner repo rev;
        hash = metadata.sha256;
      };

      dontBuild = true;
      installPhase = ''
        runHook preInstall
        mkdir -p $out
        cp manifest.json theme.css $out/
        runHook postInstall
      '';

      meta = {maintainers = ["maydayv7"];} // meta;
    };

  mkPlugin = {
    pname,
    repo,
    rev,
    hashes,
    meta ? {},
    ...
  }: let
    assets = lib.mapAttrs (name: hash:
      fetchurl {
        url = "${repo}/releases/download/${rev}/${name}";
        inherit hash;
      })
    hashes;
  in
    stdenvNoCC.mkDerivation {
      inherit pname;
      version = rev;

      dontUnpack = true;
      installPhase = ''
        runHook preInstall
        mkdir -p $out
        cp ${assets."main.js"} $out/main.js
        cp ${assets."manifest.json"} $out/manifest.json
        ${lib.optionalString (assets ? "styles.css") "cp ${assets."styles.css"} $out/styles.css"}
        runHook postInstall
      '';

      meta = {maintainers = ["maydayv7"];} // meta;
    };
}
