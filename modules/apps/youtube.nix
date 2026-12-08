## YT Configuration ##
{config, ...}: let
  inherit (config.flake) files;
in {
  flake.modules.homeManager.youtube = {
    config,
    lib,
    pkgs,
    ...
  }: let
    isWM = builtins.elem config.gui.desktop ["hyprland" "niri"];
    style =
      if isWM
      then "@import url('https://youtubemusic.catppuccin.com/src/${config.catppuccin.flavor}.css');"
      else "";
  in {
    config.home = {
      packages = with pkgs; [
        pear-desktop
        youtube-tui
        yt-dlp
      ];

      persist.directories = [
        ".config/pear-desktop"
        ".config/youtube-tui"
        ".local/share/youtube-tui"
      ];

      file.".config/pear-desktop/config.json" = {
        text = lib.replaceStrings ["@theme"] [(builtins.toFile "style.css" style)] files.youtube;
        mutable = true;
        force = true;
      };
    };
  };
}
