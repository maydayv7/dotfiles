{
  config,
  inputs,
  ...
}: let
  inherit (config) util;
  inherit (config.flake.modules) nixos homeManager;
in {
  flake.modules.nixos.default.imports =
    util.map.array [
      "base"
      "boot"
      "filesystem"
      "cpu"
      "gpu"
      "nix"
      "user"
      "secrets"
      "shell"
      "gui"
      "theme"
      "fonts"
    ]
    nixos;

  flake.modules.homeManager = {
    default.imports =
      util.map.array [
        "base"
        "filesystem"
        "user"
        "nix"
        "shell"
        "gui"
        "theme"
      ]
      homeManager;

    standalone.imports = [homeManager.default inputs.stylix.homeModules.stylix];

    cli.imports =
      util.map.array [
        "base"
        "filesystem"
        "user-cli"
        "nix"
        "shell"
        "theme-cli"
      ]
      homeManager;
  };
}
