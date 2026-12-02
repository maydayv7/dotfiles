## Compositor
_: {
  nixos.programs.niri.enable = true;

  home = {
    wayland.windowManager.niri = {
      enable = true;

      # OS manages session
      systemd.enable = false;
      portalPackage = null;
      xwaylandSatellitePackage = null;
    };
    home.persist.directories = [".config/niri"];
  };
}
