## Catppuccin Theme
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
    except = ["kitty" "starship"];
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

      # Terminal Emulator
      programs.kitty = {
        themeFile = lib.mkDefault "Catppuccin-Macchiato";
        diffConfig.settings = let
          colors = config.lib.stylix.colors;
          blend = color: percent:
            "#"
            + lib.concatMapStrings (
              channel: let
                accent = lib.toInt colors."${color}-rgb-${channel}";
                background = lib.toInt colors."base00-rgb-${channel}";
                mixed = builtins.div (accent * percent + background * (100 - percent)) 100;
              in
                lib.fixedWidthString 2 "0" (lib.toHexString mixed)
            ) ["r" "g" "b"];
          palette = with colors.withHashtag; {
            pygments_style = "catppuccin-${config.catppuccin.flavor}";
            foreground = base05;
            background = base00;
            title_fg = base0D;
            title_bg = base01;
            margin_fg = base04;
            margin_bg = base00;
            removed_bg = blend "base08" 20;
            highlight_removed_bg = blend "base08" 40;
            removed_margin_bg = blend "base08" 40;
            added_bg = blend "base0B" 20;
            highlight_added_bg = blend "base0B" 40;
            added_margin_bg = blend "base0B" 40;
            moved_bg = blend "base0A" 20;
            moved_margin_bg = blend "base0A" 40;
            filler_bg = base01;
            margin_filler_bg = base01;
            hunk_bg = blend "base0D" 20;
            hunk_margin_bg = blend "base0D" 40;
            search_fg = base00;
            search_bg = base0A;
            select_fg = base05;
            select_bg = base02;
          };
        in
          palette // lib.mapAttrs' (name: value: lib.nameValuePair "dark_${name}" value) palette;
      };
    };
  };
}
