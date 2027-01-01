{
  lib,
  config,
  inputs,
  ...
}: let
  inherit (config) util;
  inherit (config.flake) modules;
in {
  options.configurations.homeManager = lib.mkOption {
    type = lib.types.lazyAttrsOf util.types.configuration;
    default = {};
  };

  config.flake.homeConfigurations =
    lib.mapAttrs (
      _: {
        module,
        system,
        defaults,
      }:
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = config.flake.legacyPackages.${system};
          extraSpecialArgs = {inherit inputs;};
          modules =
            [
              module

              # Compatibility
              (
                {
                  lib,
                  pkgs,
                  ...
                }: {
                  config.nix.package = lib.mkDefault pkgs.nixFlakes;
                  options.home.persistence = lib.mkOption {
                    type = with lib.types; attrsOf (attrsOf (either bool (listOf anything)));
                    default = {};
                  };
                }
              )
            ]
            ++ lib.optional defaults modules.homeManager.standalone;
        }
    )
    config.configurations.homeManager;
}
