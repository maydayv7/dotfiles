{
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
  exact = value: "^${lib.escapeRegex (toString value)}$";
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
      (bind (combo [] "XF86WebCam") (exec "snapshot"))

      # Utilities
      (bind (combo ["SUPER"] "A") (exec "noctalia msg panel-toggle launcher"))
      (bind (combo ["SUPER"] "slash") (exec "noctalia msg plugin maydayv7/keyhelp:controller all toggle hyprland"))
      (bind (combo ["SUPER" "SHIFT"] "C") (exec "noctalia msg color-pick"))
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
        "${pkgs.gpu-screen-recorder}/bin/.wrapped/gpu-screen-recorder"
        "${config.programs.noctalia.package}/bin/.noctalia-wrapped"
      ])
      ++ [
        (permission (exact "${config.programs.noctalia.package}/bin/.noctalia-wrapped") "cursorpos" "allow")
      ];

    ## Layer Rules
    layer_rule = [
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
    window_rule = let
      browsers = "^(firefox|brave-browser)$";
    in
      [
        # Dialogs
        {
          match.class = "^hyprland-(dialog|share-picker|run)$";
          float = true;
          center = true;
          dim_around = true;
        }

        # Browser Windows
        {
          match.title = "^Picture-in-[Pp]icture$";
          float = true;
          pin = true;
          keep_aspect_ratio = true;
        }
        {
          match = {
            class = "firefox";
            title = "^(Firefox — )?Sharing Indicator$";
          };
          workspace = "special silent";
        }
        {
          match = {
            class = "firefox";
            title = "Library";
          };
          float = true;
        }
        {
          match = {
            class = browsers;
            title = "^.* is sharing (your screen|a window)[.]?$";
          };
          workspace = "special silent";
        }

        # Media
        {
          match.class = "^(mpv|[Cc]elluloid|io[.]github[.]celluloid_player[.]Celluloid)$";
          idle_inhibit = "focus";
        }
        {
          match.class = browsers;
          idle_inhibit = "fullscreen";
        }
        {
          match = {
            class = browsers;
            title = ".*YouTube.*";
            fullscreen = false;
          };
          idle_inhibit = "focus";
        }

        # Wine
        {
          match.class = "(?i)^.+[.]exe$";
          idle_inhibit = "focus";
          immediate = true;
        }

        # Authentication
        {
          match.class = "^(pinentry(-.+)?|gcr-prompter)$";
          float = true;
          pin = true;
          dim_around = true;
          stay_focused = true;
        }

        # Utilities
        {
          match.class = "^(gnome-control-center)$";
          stay_focused = true;
        }
        {
          match.class = "warp-taskbar";
          float = true;
        }
        {
          match.title = "^(Open File|Open Folder|Save As|Save File|Select a File|Extract|.*Properties)$";
          float = true;
        }
      ]
      ++ (map (class: {
          match.class = exact class;
          float = true;
          dim_around = true;
        }) [
          "dev.noctalia.luciole-chooser"
          "xdg-desktop-portal-gtk"
        ])
      ++ (map (class: {
          match.class = exact class;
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
        ]);
  };
}
