## Lutris ##
{config, ...}: let
  inherit (config.util.map) optional;
in {
  flake.modules.homeManager.lutris = {
    lib,
    osConfig ? {},
    ...
  }: {
    programs.lutris = {
      enable = true;
      steamPackage = lib.mkIf (osConfig.programs.steam.enable or false) osConfig.programs.steam.package;
      winePackages = optional.apply lib.singleton osConfig ["apps" "wine"];
    };

    home.persist.directories = [
      ".cache/lutris"
      ".config/lutris"
      ".local/share/lutris"
    ];
  };
}
