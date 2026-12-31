## Package Configuration ##
{
  config,
  inputs,
  lib,
  ...
}: let
  find = (import ../modules/lib/_map.nix lib).modules;
in {
  perSystem = {
    self',
    system,
    lib,
    inputs',
    pkgs,
    ...
  }:
    rec {
      _module.args.pkgs = legacyPackages;
      legacyPackages = with inputs; let
        nixpkgsConfig = import ./_config.nix;
      in
        import (config.flake.patchedPkgs system) {
          inherit system;
          config = nixpkgsConfig;

          overlays =
            (builtins.attrValues config.flake.overlays or {})
            ++ [
              (_: _: {
                custom = config.flake.packages."${system}" or {};
                unstable = import unstable {
                  inherit system;
                  config = nixpkgsConfig;
                };
                nyxpkgs = nyx.utils.applyOverlay {
                  pkgs = import nyx.inputs.nixpkgs {
                    inherit system;
                    config = nixpkgsConfig;
                  };
                };

                secrets = secrets.packages."${system}".default;
                disko = disko.packages."${system}";
                llm = llm.packages."${system}";
                spicetify = spicetify.legacyPackages."${system}";
              })
              minecraft.overlay
              vscode.overlays.default
            ];
        };
    }
    // (
      let
        inherit (config) util;
        call = args: file: pkgs.callPackage file ({inherit lib pkgs util;} // args);
        scripts = find ../scripts (call {
          inherit inputs;
          inherit (config.flake) files;
        });
      in {
        packages =
          find ./. (call {})
          // scripts // inputs'.proprietary.packages;

        apps =
          builtins.mapAttrs (_: drv: {
            type = "app";
            program = lib.getExe drv;
            meta = drv.meta or {};
          })
          scripts
          // {default = self'.apps.os;};
      }
    );

  flake = {
    patchedPkgs = system: let
      src = inputs.nixpkgs;
      patchFiles = lib.filterAttrs (
        name: type: type == "regular" && (lib.hasSuffix ".diff" name || lib.hasSuffix ".patch" name)
      ) (builtins.readDir ./patches);
      patches = map (name: ./patches + "/${name}") (builtins.attrNames patchFiles);
      pkgs' = import src {inherit system;};
    in
      if patches == []
      then src
      else
        pkgs'.applyPatches {
          inherit src patches;
          name = "nixpkgs-patched-${src.shortRev}";
        };

    overlays = find ./overlays import;
  };
}
