## System Theming ##
{
  config,
  inputs,
  ...
}: let
  inherit (config.flake) files modules;

  desktop = {
    lib,
    pkgs,
    ...
  }: {
    stylix = {
      polarity = "dark";

      icons = {
        enable = true;
        package = lib.mkDefault pkgs.papirus-icon-theme;
        light = "Papirus-Dark";
        dark = "Papirus-Dark";
      };

      cursor = {
        name = "Bibata-Original-Classic";
        package = pkgs.bibata-cursors;
        size = 28;
      };

      opacity = {
        popups = 0.9;
        terminal = 0.9;
      };
    };
  };

  cli = {lib, ...}: {
    stylix = {
      enable = lib.mkDefault true;
      autoEnable = false;
      image = lib.mkDefault files.wallpapers.Beauty;
      polarity = lib.mkDefault "dark";
      base16Scheme = files.colors.campbell;
    };
  };

  desktopTargets.stylix = {
    autoEnable = false;
    targets.nixos-icons.enable = true;
  };
in {
  flake.modules = {
    nixos.theme-cli = {
      imports = [inputs.stylix.nixosModules.stylix cli];
      home-manager.sharedModules = [{stylix.overlays.enable = false;}];
      stylix.homeManagerIntegration.autoImport = false;
    };

    homeManager.theme-cli = {
      imports = [inputs.stylix.homeModules.stylix cli];
    };

    nixos.theme = {
      config,
      lib,
      pkgs,
      ...
    }: let
      cfg = config.gui;
      stl = config.stylix;
      inherit (cfg) enable;
    in {
      imports = [inputs.stylix.nixosModules.stylix desktop desktopTargets];

      stylix = {
        inherit enable;
        homeManagerIntegration = {
          autoImport = true;
          followSystem = true;
        };

        image = cfg.wallpaper;
        targets.console.enable = true;
      };

      home-manager.sharedModules = lib.optionals (!enable) [
        config.stylix.homeManagerIntegration.module
      ];

      environment.systemPackages = lib.optionals enable [
        stl.icons.package
        stl.cursor.package
      ];

      programs.gnupg.agent.pinentryPackage = pkgs.pinentry-egui;
    };

    homeManager.theme = {
      lib,
      pkgs,
      osConfig ? null,
      ...
    }: {
      imports = [modules.homeManager.fonts desktopTargets];

      stylix = lib.mkMerge [
        (lib.mkIf (osConfig == null) (
          (desktop {inherit lib pkgs;}).stylix
          // {
            image = lib.mkDefault files.wallpapers.Beauty;
            base16Scheme = lib.mkDefault files.colors.campbell;
          }
        ))
        {
          enable = lib.mkDefault true;
          targets.x11.enable = true;
        }
      ];
    };
  };
}
