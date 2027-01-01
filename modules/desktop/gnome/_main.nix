{
  util,
  files,
  ...
}: let
  scheme = files.colors.adwaita;
in {
  nixos = {pkgs, ...}: {
    # Desktop Integration
    gui.qt = {
      theme = "KvLibadwaitaDark";
      package = pkgs.custom.kvlibadwaita;
    };

    # Color Scheme
    stylix = {
      base16Scheme = scheme;
      targets = {
        gnome.enable = false;
        gnome-text-editor.enable = true;
      };
    };

    # Essential Utilities
    services = {
      udev.packages = [pkgs.gnome-settings-daemon];
      telepathy.enable = true;
      switcherooControl.enable = true;
      gnome = {
        core-developer-tools.enable = true;
        gnome-remote-desktop.enable = true;
        sushi.enable = true;
      };
    };

    # Screen Brightness
    hardware.i2c.enable = true;

    ## Package List
    environment.systemPackages = with pkgs; [
      gnome-boxes
      gnome-sound-recorder
      gnome-tweaks
      papers

      # Games
      gnome-chess
      gnome-mines
      quadrapassel

      # Circle
      apostrophe
      curtail
      dialect
      fractal
      fragments
      gnome-decoder
      lollypop
      resources
      upscaler
      video-trimmer
      wike
      wordbook

      # Utilities
      celluloid
      ddcutil
      gnuchess
    ];
  };

  home = {
    lib,
    pkgs,
    osConfig ? null,
    ...
  }: {
    config = {
      # Default Apps
      xdg.mimeApps.defaultApplications = util.build.mime {
        archive = ["org.gnome.Nautilus.desktop"];
        audio = ["org.gnome.Lollypop.desktop"];
        calendar = ["org.gnome.Calendar.desktop"];
        document = ["org.gnome.Papers.desktop"];
        directory = ["org.gnome.Nautilus.desktop"];
        image = ["org.gnome.Loupe.desktop"];
        magnet = ["de.haeckerfelix.Fragments.desktop"];
        markdown = ["org.gnome.gitlab.somas.Apostrophe.desktop"];
        pdf = ["org.gnome.Papers.desktop"];
        text = ["org.gnome.TextEditor.desktop"];
        video = ["io.github.celluloid_player.Celluloid.desktop"];
        virtualization = ["org.gnome.Boxes.desktop"];
      };

      # Persisted Files
      home.persist.directories = [
        ".config/evolution"
        ".config/gnome-boxes"
        ".config/gnome-builder"
        ".local/share/epiphany"
        ".local/share/evolution"
        ".local/share/fractal"
        ".local/share/gnome-boxes"
        ".local/share/gnome-builder"
        ".local/share/lollypop"
        ".local/share/nautilus"
        ".local/share/sounds"
        ".local/share/telepathy"
        ".local/share/webkitgtk"
        ".cache/evolution"
        ".cache/fractal"
        ".cache/gnome-builder"
      ];

      # Browser
      programs.firefox = {
        nativeMessagingHosts = [pkgs.gnome-browser-connector];
        policies.ExtensionSettings."chrome-gnome-shell@gnome.org" = {
          installation_mode = "normal_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/gnome-shell-integration/latest.xpi";
        };
      };

      stylix = {
        base16Scheme = lib.mkIf (osConfig == null) scheme;
        targets = {
          gnome.enable = true;
          gnome-text-editor.enable = true;
          firefox = {
            enable = true;
            profileNames = ["default"];
            firefoxGnomeTheme.enable = true;
          };
        };
      };
    };
  };
}
