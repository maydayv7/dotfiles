## Catppuccin Style
{
  inputs,
  files ? null,
  ...
}: let
  stylix = pkgs: {
    base16Scheme = files.colors.catppuccin;
    icons.package = pkgs.catppuccin-papirus-folders.override {
      accent = "blue";
      flavor = "macchiato";
    };
  };
in {
  nixos = {pkgs, ...}: {
    stylix = stylix pkgs;
    environment.systemPackages = [pkgs.custom.cursors];

    # QT Theme
    gui.qt = {
      theme = "catppuccin-macchiato-blue";
      package = pkgs.catppuccin-kvantum.override {
        accent = "blue";
        variant = "macchiato";
      };
    };
  };

  home = {
    config,
    options,
    lib,
    pkgs,
    osConfig ? null,
    ...
  }: let
    theme = "${pkgs.custom.adw-catppuccin}/share/adw-catppuccin/macchiato";

    # Use Catppuccin over Stylix
    alias = {qt = "kvantum";};
    except = ["kitty"];
    targets = lib.filter (name: !lib.hasPrefix "_" name) (lib.attrNames options.stylix.targets);
    overlaps = lib.filter (name: builtins.hasAttr (alias.${name} or name) config.catppuccin && !lib.elem name except) targets;
  in {
    imports = [inputs.catppuccin.homeModules.catppuccin];
    config = {
      stylix = lib.mkMerge [
        (lib.mkIf (osConfig == null) (stylix pkgs))
        {targets = lib.genAttrs overlaps (_: {enable = lib.mkForce false;});}
      ];

      catppuccin =
        {
          enable = true;
          autoEnable = true;
          accent = "blue";
          flavor = "macchiato";
          hyprland.enable = false;
          obsidian.enable = false;
          gtk.icon.enable = false;
          kvantum.enable = false;
          firefox.force = true;
        }
        // lib.genAttrs except (_: {enable = false;});

      # GTK Theme
      gtk = {
        gtk3.extraCss = builtins.readFile "${theme}/catppuccin-macchiato-blue-gtk3.css";
        gtk4.extraCss = builtins.readFile "${theme}/catppuccin-macchiato-blue.css";
      };
    };
  };
}
