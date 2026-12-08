{config, ...}: let
  inherit (config) util;
  inherit (config.flake) files;
in {
  flake.modules = {
    nixos.gui = {
      lib,
      pkgs,
      ...
    }: {
      options.gui = {
        enable = lib.mkEnableOption "Enable graphical desktop session";
        fancy = lib.mkEnableOption "Enable fancy GUI effects";
        display = lib.mkOption {
          description = "Main GUI display";
          type = lib.types.str;
          default = "eDP-1";
          example = "HDMI-A-1";
        };

        wallpaper = lib.mkOption {
          description = "Desktop Wallpaper choice";
          type = lib.types.enum (lib.attrNames files.wallpapers);
          default = "Beauty";
          apply = image: files.wallpapers."${image}";
        };

        qt = {
          theme = lib.mkOption {
            description = "QT Application Theme";
            type = lib.types.str;
            default = "";
          };
          package = lib.mkOption {
            description = "QT Theme Package";
            type = lib.types.package;
            default = pkgs.adwaita-qt;
          };
        };
      };
    };

    homeManager.gui = {lib, ...}: {
      options.gui.desktop = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum (util.map.modules.name ../desktop));
        default = null;
        description = "Selected desktop profile";
      };
    };
  };
}
