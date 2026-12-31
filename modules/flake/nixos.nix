{
  lib,
  config,
  self,
  ...
}: let
  inherit (config) util flake;
in {
  options.configurations.nixos = lib.mkOption {
    type = lib.types.lazyAttrsOf util.types.configuration;
    default = {};
  };

  config.flake = {
    nixosConfigurations =
      lib.mapAttrs (
        name: {
          module,
          system,
          defaults,
        }:
          lib.nixosSystem {
            modules =
              [
                module
                {
                  networking.hostName = name;
                  nixpkgs.pkgs = flake.legacyPackages.${system};
                  system.configurationRevision =
                    if self ? shortRev
                    then "${builtins.substring 0 8 self.lastModifiedDate}.${self.shortRev}"
                    else self.dirtyShortRev or null;
                }
              ]
              ++ lib.optional defaults flake.modules.nixos.default;
          }
      )
      config.configurations.nixos;

    checks = lib.mkMerge (
      lib.mapAttrsToList (
        name: {system, ...}: {
          ${system} = {
            "configurations:nixos:${name}" =
              flake.nixosConfigurations.${name}.config.system.build.toplevel;
          };
        }
      )
      config.configurations.nixos
    );
  };
}
