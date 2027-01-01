## gThumb Image Browser ##
{config, ...}: let
  inherit (config) util;
in {
  flake.modules.homeManager.gthumb = {pkgs, ...}: {
    home = {
      packages = [pkgs.gthumb];
      persist.directories = [
        ".config/gthumb"
        ".local/share/gthumb"
        ".cache/gthumb"
      ];
    };

    xdg.mimeApps.defaultApplications = util.build.mime {
      image = ["org.gnome.gthumb.desktop"];
    };
  };
}
