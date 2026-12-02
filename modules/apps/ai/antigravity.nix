## Google Antigravity ##
{config, ...}: let
  inherit (config.flake) modules;
in {
  flake.modules.homeManager.antigravity = {pkgs, ...}: {
    imports = [modules.homeManager.antigravity-cli];
    home = {
      packages = [pkgs.antigravity-hub];
      persist.directories = [".config/Antigravity"];
    };
  };

  flake.modules.homeManager.antigravity-cli = {
    config,
    pkgs,
    ...
  }: {
    imports = [./_common.nix];

    # CLI
    home.persist.directories = [".antigravity" ".gemini"];
    programs.antigravity-cli = {
      enable = true;
      package = pkgs.llm.antigravity-cli;
      mutableSettings = true;
      enableMcpIntegration = true;
      skills = config.ai._skills;
      settings.altScreenMode = "always";
      permissions = {
        deny = ["command(rm -rf)"];
        ask = ["command(*)"];
      };
    };
  };
}
