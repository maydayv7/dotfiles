# Shared desktop configuration
_: {
  nixos = _: {
    gui.enable = true;

    # Utilities
    services = {
      gvfs.enable = true;
      gnome = {
        gnome-keyring.enable = true;
        gcr-ssh-agent.enable = false;
      };
    };

    programs = {
      xwayland.enable = true;
      seahorse.enable = true;
    };

    # Environment Setup
    environment.sessionVariables = {
      "NIXOS_OZONE_WL" = "1";
      "QT_QPA_PLATFORM" = "wayland;xcb";
      "CLUTTER_BACKEND" = "wayland";
    };

    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      wlr.enable = true;
    };
  };

  home = {lib, ...}: {
    # OS manages portals
    xdg.portal.enable = lib.mkForce false;

    services = {
      poweralertd.enable = true; # Power Alerts
      mpris-proxy.enable = true; # BT Controls
    };

    home.persist.directories = [
      ".config/autostart"
      ".local/share/gvfs-metadata"
      ".cache/thumbnails"
    ];
  };
}
