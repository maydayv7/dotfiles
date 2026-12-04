_: {
  config,
  lib,
  pkgs,
  ...
}: let
  lua = import ./_lib.nix lib;
  inherit (lua) combo bind exec on permission;

  inherit (config.stylix) cursor;
  hyprcursor = "${cursor.name}-Hyprcursor";

  runOnce = app: "pgrep ${app} || uwsm app -u ${app}.scope -- ${app}";
  exact = path: "^${lib.escapeRegex (toString path)}$";
in {
  ## App Environment
  xdg = {
    configFile."uwsm/env-hyprland".text = config.lib.shell.exportAll {
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";

      # Cursor
      HYPRCURSOR_THEME = hyprcursor;
      HYPRCURSOR_SIZE = toString cursor.size;
    };
    dataFile."icons/${hyprcursor}".source = "${cursor.package}/share/icons/${hyprcursor}";
  };

  wayland.windowManager.hyprland.settings = {
    ## Autostart
    on = [
      (on "hyprland.start" ("function() "
        + lib.concatStringsSep " " (map (c: ''hl.exec_cmd("${c}");'') [
          "uwsm finalize"
          "hyprctl setcursor ${hyprcursor} ${toString cursor.size}"
          "uwsm app -t service -u pypr.service -- pypr"
        ])
        + " end"))
    ];

    ## Shortcuts
    bind = [
      # Applications
      (bind (combo ["SUPER"] "F") (exec "luciole"))
      (bind (combo ["SUPER" "SHIFT"] "F") (exec "xed"))
      (bind (combo ["SUPER"] "T") (exec "kitty"))
      (bind (combo ["SUPER"] "W") (exec "firefox"))
      (bind (combo ["SUPER"] "Return") (exec (runOnce "resources")))
      (bind (combo ["SUPER" "SHIFT"] "equal") (exec "pypr toggle calc"))
      (bind (combo [] "XF86Calculator") (exec "qalculate-gtk"))

      # Utilities
      (bind (combo ["SUPER"] "A") (exec "noctalia msg panel-toggle launcher"))
      (bind (combo ["SUPER"] "slash") (exec "noctalia msg plugin maydayv7/keyhelp:controller all toggle hyprland"))
      (bind (combo ["SUPER" "SHIFT"] "C") (exec "${runOnce "hyprpicker"} -arf hex"))
      (bind (combo ["SUPER" "SHIFT"] "B") (exec (runOnce "overskride")))
      (bind (combo ["SUPER"] "D") (exec (runOnce "nwg-displays")))
      (bind (combo ["SUPER" "SHIFT"] "P") (exec "pwvucontrol"))
      (bind (combo ["SUPER" "SHIFT"] "N") (exec "sh -c 'env XDG_CURRENT_DESKTOP=GNOME gnome-control-center wifi'"))
      (bind (combo ["SUPER"] "Escape") (exec "noctalia msg panel-toggle session"))

      # Shell
      (bind (combo ["SUPER" "SHIFT"] "A") (exec "noctalia msg settings-toggle"))
      (bind (combo ["SUPER"] "Tab") (exec "noctalia msg window-switcher"))
      (bind (combo ["SUPER"] "N") (exec "noctalia msg panel-toggle notifications"))
      (bind (combo ["SUPER"] "V") (exec "noctalia msg panel-toggle clipboard"))

      # Tools
      (bind (combo ["SUPER"] "G") (exec "hyprutils gamemode"))
      (bind (combo ["SUPER"] "S") (exec "hyprutils shader"))
      (bind (combo ["SUPER" "SHIFT"] "T") (exec "pypr toggle term"))
    ];

    ## Permissions
    permission =
      (map (path: permission (exact path) "screencopy" "allow") [
        "${config.wayland.windowManager.hyprland.portalPackage}/libexec/.xdg-desktop-portal-hyprland-wrapped"
        (lib.getExe pkgs.hyprpicker)
        "${pkgs.gpu-screen-recorder}/bin/.wrapped/gpu-screen-recorder"
        "${config.programs.noctalia.package}/bin/.noctalia-wrapped"
      ])
      ++ [
        (permission (exact "${config.programs.noctalia.package}/bin/.noctalia-wrapped") "cursorpos" "allow")
      ];

    ## Layer Rules
    layer_rule = [
      {
        match.namespace = "^(hyprpicker)$";
        no_anim = true;
      }
      {
        match.namespace = "^(noctalia-.*)$";
        no_anim = true;
        blur = true;
        ignore_alpha = 0.6;
      }
      {
        match.namespace = "^(noctalia-wallpaper)$";
        order = 1;
      }
      {
        match.namespace = "^(dicons)$";
        order = 0;
      }
    ];

    ## Window Rules
    window_rule =
      [
        # Settings
        {
          match.class = "^(gnome-control-center)$";
          stay_focused = true;
        }

        # Browser Windows
        {
          match.title = "^(Picture-in-[P|p]icture)$";
          float = true;
        }
        {
          match.title = "^(Sharing Indicator)$";
          workspace = "special silent";
        }
        {
          match.title = "^(.*is sharing (your screen|a window).)$";
          workspace = "special silent";
        }

        # Media Consumption
        {
          match.class = "^(mpv|.*celluloid.*|.+exe)$";
          idle_inhibit = "focus";
        }
        {
          match = {
            class = "^(firefox|brave-browser)$";
            title = "^(.*YouTube.*)$";
          };
          idle_inhibit = "focus";
        }
        {
          match.class = "^(firefox|brave-browser)$";
          idle_inhibit = "fullscreen";
        }

        # Screen Tearing
        {
          match.class = "^(.+exe)$";
          immediate = true;
        }

        # Floating Windows
        {
          match.class = "^(warp-taskbar)$";
          float = true;
        }
        {
          match.class = "^(xdg-desktop-portal-gtk)$";
          float = true;
          dim_around = true;
        }
      ]
      ++ (map (class: {
          # Authentication
          match.class = "^(${class})$";
          pin = true;
          dim_around = true;
          stay_focused = true;
        }) [
          "pinentry-"
          "gcr-prompter"
        ])
      ++ (map (class: {
          # Utilities
          match.class = "^(${class})$";
          float = true;
          pin = true;
          persistent_size = true;
        }) [
          "com.saivert.pwvucontrol"
          "io.github.kaii_lb.Overskride"
          "nwg-displays"
          "gnome-control-center"
          "org.gnome.Settings"
          "zenity"
        ])
      ++ (map (title: {
          # Dialogs
          match.title = "^(${title})(.*)$";
          float = true;
        }) [
          "Library"
          "Open File"
          "Open Folder"
          "Save As"
          "Save File"
          "Select a File"
          "Extract"
          ".*Properties"
        ]);
  };
}
