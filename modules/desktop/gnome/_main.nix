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

    programs = {
      gnupg.agent.pinentryPackage = pkgs.lib.mkForce pkgs.pinentry-gnome3;
      kdeconnect = {
        enable = true;
        package = pkgs.gnomeExtensions.gsconnect;
      };
    };

    # Screen Brightness
    hardware.i2c.enable = true;

    ## Package List
    environment.systemPackages = with pkgs; [
      ghostty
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
      deja-dup
      dialect
      fractal
      fragments
      gnome-decoder
      gnome-secrets
      gthumb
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
      # Default Applications
      home.sessionVariables."TERMINAL" = "ghostty";
      xdg.mimeApps.defaultApplications = util.build.mime {
        archive = ["org.gnome.FileRoller.desktop"];
        audio = ["org.gnome.Lollypop.desktop"];
        calendar = ["org.gnome.Calendar.desktop"];
        document = ["org.gnome.Papers.desktop"];
        directory = ["org.gnome.Nautilus.desktop"];
        image = ["org.gnome.Loupe.desktop"];
        magnet = ["de.haeckerfelix.Fragments.desktop"];
        markdown = ["org.gnome.gitlab.somas.Apostrophe.desktop"];
        password = ["org.gnome.World.Secrets.desktop"];
        pdf = ["org.gnome.Papers.desktop"];
        text = ["org.gnome.TextEditor.desktop"];
        video = ["io.github.celluloid_player.Celluloid.desktop"];
        virtualization = ["org.gnome.Boxes.desktop"];
      };

      # Persisted Files
      home.persist.directories = [
        ".config/evolution"
        ".config/ghostty"
        ".config/gnome-boxes"
        ".config/gnome-builder"
        ".local/share/epiphany"
        ".local/share/evolution"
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

      programs = {
        # Terminal
        ghostty = {
          enable = true;
          settings = {
            clipboard-paste-protection = true;
            clipboard-trim-trailing-spaces = true;
            copy-on-select = false;
            mouse-hide-while-typing = true;
            quit-after-last-window-closed = true;
            scrollback-limit = 4200;
            shell-integration-features = true;
            window-vsync = true;
            keybind = [
              "ctrl+h=goto_split:left"
              "ctrl+j=goto_split:bottom"
              "ctrl+k=goto_split:top"
              "ctrl+l=goto_split:right"
              "ctrl+shift+h=new_split:left"
              "ctrl+shift+j=new_split:down"
              "ctrl+shift+k=new_split:up"
              "ctrl+shift+l=new_split:right"
              "ctrl+shift+enter=new_split:auto"
              "ctrl+shift+i=inspector:toggle"
              "ctrl+shift+r=reload_config"
              "ctrl+t=new_tab"
            ];
          };
        };

        # Browser
        firefox = {
          nativeMessagingHosts = [pkgs.gnome-browser-connector];
          policies.ExtensionSettings = {
            name = "gnome-shell-integration";
            value = {
              installation_mode = "normal_installed";
              install_url = "https://addons.mozilla.org/en-US/firefox/downloads/latest/chrome-gnome-shell@gnome.org/latest.xpi";
            };
          };
        };
      };

      stylix = {
        base16Scheme = lib.mkIf (osConfig == null) scheme;
        targets = {
          gnome.enable = true;
          gnome-text-editor.enable = true;
          ghostty.enable = true;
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
