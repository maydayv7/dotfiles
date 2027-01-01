## Utilities
{util ? null, ...}: {
  nixos = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      # Apps
      font-manager
      gnome-clocks
      overskride
      qalculate-gtk
      resources

      # Utilities
      custom.compositor
      pwvucontrol
      wev
      wl-clipboard
      wlr-randr

      # Network Settings
      (gnome-control-center.overrideAttrs (old: {
        postInstall =
          old.postInstall
          + ''
            dir=$out/share/applications
            for panel in $dir/*; do
              [ "$panel" = "$dir/gnome-network-panel.desktop" ] && continue
              [ "$panel" = "$dir/gnome-wifi-panel.desktop" ] && continue
              [ "$panel" = "$dir/gnome-wwan-panel.desktop" ] && continue
              [ "$panel" = "$dir/gnome-sharing-panel.desktop" ] && continue
              [ "$panel" = "$dir/gnome-wacom-panel.desktop" ] && continue
              rm "$panel"
            done
          '';
      }))
    ];

    ## Essential Utilities
    # Power
    services = {
      power-profiles-daemon.enable = true;
      upower.enable = true;
    };

    # Screen Record
    programs.gpu-screen-recorder.enable = true;
  };

  home = _: {
    home.persist.directories = [
      ".config/qalculate"
      ".local/share/qalculate"
      ".config/gpu-screen-recorder"
      ".local/share/gpu-screen-recorder"
    ];

    xdg = {
      mimeApps.defaultApplications = util.build.mime {
        font = ["com.github.FontManager.FontViewer.desktop"];
      };

      # Network Settings
      desktopEntries."org.gnome.Settings" = {
        name = "Network Settings";
        comment = "Gnome Control Center";
        icon = "org.gnome.Settings";
        exec = "env XDG_CURRENT_DESKTOP=gnome gnome-control-center";
        categories = ["X-Preferences"];
        terminal = false;
      };
    };
  };
}
