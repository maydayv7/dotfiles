## Terminal Multiplexer ##
{config, ...}: let
  inherit (config.flake) files;
in {
  flake.modules = {
    nixos.zellij = {pkgs, ...}: {
      environment.systemPackages = [pkgs.zellij];
    };

    homeManager.zellij = {
      stylix.targets.zellij.enable = true;
      programs.zellij = {
        enable = true;
        extraConfig = files.zellij;
      };
    };
  };
}
