# WSL - NixOS on Windows
{
  config,
  inputs,
  lib,
  ...
} @ args: let
  inherit (config.flake) modules;

  windows = import ./_windows.nix {};
  fetch = import ./_fetch.nix args;
  vscode = import ./_vscode.nix args;

  hmModules =
    lib.attrVals [
      "v7-cli"
      "secrets"
      "ssh"
      "shell-utils"
      "prompt"
      "direnv"
      "zellij"
      "git"
      "codex-cli"
    ]
    modules.homeManager
    ++ [
      windows.home
      vscode.home
    ];
in {
  configurations.nixos.wsl = {
    defaults = false;
    module = {pkgs, ...}: {
      imports =
        [
          inputs.nixos-wsl.nixosModules.default
          windows.nixos
          fetch.nixos
        ]
        ++ lib.attrVals [
          "base-cli"
          "doc"
          "ld"
          "nix"
          "user-cli"
          "v7"
          "secrets"
          "shell-cli"
          "shell-utils"
          "zellij"
          "prompt"
          "theme-cli"
          "git"
        ]
        modules.nixos;

      time.timeZone = "Asia/Kolkata";
      i18n.defaultLocale = "en_IN";

      system.nix.index = true;
      programs.git.package = pkgs.git;

      wsl.defaultUser = "v7";
      security.run0.wheelNeedsPassword = false;
      users.users.v7.extraGroups = ["wheel" "keys" "systemd-journal"];
      home-manager.users.v7.imports = hmModules;
    };
  };

  configurations.homeManager."v7@wsl" = {
    defaults = false;
    module = {
      imports = [modules.homeManager.cli fetch.home] ++ hmModules;
      home = {
        username = "v7";
        homeDirectory = "/home/v7";
        stateVersion = "26.05";
      };
    };
  };
}
