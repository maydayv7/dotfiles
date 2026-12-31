{
  config,
  inputs,
  lib,
  ...
}: let
  inherit (config.flake.modules) nixos homeManager;
in {
  flake.modules.nixos.default.imports =
    lib.attrVals [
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
      lib.attrVals [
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
      lib.attrVals [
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
