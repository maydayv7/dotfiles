## Compositor
{
  util,
  files,
  ...
}: {
  nixos = {pkgs, ...}: {
    # WM
    programs.hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
      package = pkgs.hyprland;
      portalPackage = pkgs.xdg-desktop-portal-hyprland;
    };

    # App Environment
    xdg.portal = {
      extraPortals = [pkgs.xdg-desktop-portal-gtk];
      config.hyprland.default = ["hyprland" "gtk"];
    };
  };

  home = {osConfig ? {}, ...}: {
    wayland.windowManager.hyprland = {
      enable = true;
      systemd.enable = false; # UWSM manages session
      package = util.map.optional osConfig ["programs" "hyprland" "package"];
      portalPackage = util.map.optional osConfig ["programs" "hyprland" "portalPackage"];
    };

    home = {
      persist.directories = [".config/hypr"];
      file.".config/hypr/scripts" = {
        source = files.hyprland.scripts;
        recursive = true;
      };
    };
  };
}
