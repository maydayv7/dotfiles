## Noctalia Shell
{
  inputs ? null,
  files ? null,
  ...
}: {
  home = {
    config,
    osConfig ? {},
    lib,
    ...
  }: let
    output = osConfig.gui.display or "";
    sync = config.services.syncthing.enable;
  in {
    imports = [inputs.noctalia.homeModules.default];
    gui._unmanaged = ["noctalia-shell"];
    home.persist.directories = [
      ".cache/noctalia"
      ".local/state/noctalia"
    ];

    systemd.user.services.noctalia.Unit = {
      After = lib.mkForce [
        "wayland-session-waitenv.service"
        "niri.service"
      ];
      Before = ["graphical-session.target"];
    };

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      settings = {
        shell = {
          font_family = config.stylix.fonts.sansSerif.name;
          avatar_path = "~/.face";
          polkit_agent = true;
          password_style = "random";
          launch_apps_as_systemd_services = true;
          settings_show_advanced = true;
          greeter_sync.auto_sync = true;

          launcher = {
            search_position = "top";
            providers = {
              calculator.prefix = "=";
              emoji.prefix = "e";
              panels.prefix = "p";
              session.prefix = "s";
              windows.prefix = "w";
              wallpaper.prefix = "wl";
            };
          };

          panel = {
            list_item_background = true;
            open_near_click_control_center = true;
            open_near_click_session = true;
          };

          window_switcher = {
            mru = true;
            show_all_outputs = false;
          };

          # Clipboard
          clipboard_enabled = true;
          clipboard_history_max_entries = 150;

          # Screenshots
          screenshot = {
            save_to_file = true;
            copy_to_clipboard = true;
            freeze_screen = true;
            confirm_region = true;
            region_modifier = "none";
            show_cursor = true;
            remember_last_region = true;
            annotate = true;
            skip_annotate_on_copy_save = true;
            directory = "~/Pictures/Screenshots";
          };

          # Appearance
          shadow.direction = "center";
          screen_corners = {
            enabled = true;
            size = 30;
          };
        };

        theme = {
          source = "custom";
          custom_palette = "stylix";
          mode = "dark";
          builtin = "Catppuccin";
          templates = {
            builtin_ids = ["qt"];
            enable_builtin_templates = false;
            enable_community_templates = false;
          };
        };

        # Bar
        bar.main = {
          layer = "auto";
          position = "top";
          start = lib.mkDefault ["control-center" "taskbar" "active_window"];
          center = ["spacer1" "launcher" "notes" "clock" "weather" "recorder" "spacer2"];
          end = [
            "media"
            "group:g2"
            "clipboard"
            "bluetooth"
            "network"
            "volume"
            "brightness"
            "battery"
            "privacy"
            "notifications"
            "session"
          ];
          background_opacity = 0.75;
          margin_edge = 0;
          margin_ends = 0;
          padding = 15;
          radius = 0;
          scale = 1.1;
          thickness = 30;
          widget_spacing = 14;
          capsule_group = [
            {
              id = "g2";
              members = ["tray"] ++ lib.optional sync "syncthing";
            }
          ];
        };

        # Widgets
        widget = {
          clock.anchor = true;
          network.show_label = false;
          volume.hide_label_when_muted = true;
          privacy.hide_inactive = true;
          notes.type = "noctalia/notes:notes";
          recorder.type = "noctalia/screen_recorder:recorder";
          control-center = {
            custom_image = files.images.nixos;
            custom_image_colorize = true;
          };
          tray = {
            hide_passive = false;
            drawer = true;
          };
          weather = {
            show_condition = false;
            show_temperature = false;
          };
          active_window = {
            min_length = 0;
            max_length = 170;
            display = "text_only";
            title_scroll = "on_hover";
            show_empty_label = true;
            empty_label = "Desktop";
          };
          taskbar = {
            group_by_workspace = true;
            inactive_opacity = 0.85;
            scale = 1.1;
            show_active_indicator = false;
            workspace_label_placement = "inside";
          };
          media = {
            min_length = 0;
            max_length = 170;
            artist_first = true;
            hide_when_idle = false;
            hide_when_no_media = true;
            title_scroll = "on_hover";
          };
          syncthing = lib.mkIf sync {
            type = "rylos/syncthing:bar";
            enable_scroll = false;
            show_pending = false;
          };

          spacer1 = {
            type = "spacer";
            length = 14;
          };
          spacer2 = {
            type = "spacer";
            length = 14;
          };
        };

        system.monitor.enabled = true;
        control_center = {
          sidebar_section = "none";
          calendar = {
            show_week_numbers = true;
            show_events_location = true;
          };
        };

        # Audio
        audio = {
          enable_overdrive = true;
          enable_sounds = true;
          sound_volume = 1.0;
        };

        # Calendar
        calendar = {
          enabled = true;
          account.personal_google.type = "google";
        };

        # Notifications
        bluetooth.connection_notifications = true;
        notification = {
          enable_daemon = true;
          layer = "overlay";
          filter.power = {
            enabled = true;
            match = "poweralertd";
            play_sound = true;
            save_history = false;
            show_toast = true;
          };
        };
        osd.background_opacity = 0.75;

        # Wallpaper
        wallpaper = {
          enabled = true;
          fill_mode = "crop";
          transition_on_startup = true;
          default.path = config.stylix.image;
        };

        # Desktop Widgets
        desktop_widgets = {
          schema_version = 2;
          widget_order = ["desktop-widget-0000000000000001" "desktop-widget-0000000000000002"];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            "desktop-widget-0000000000000001" = {
              inherit output;
              type = "clock";
              settings = {
                background = false;
                center_text = true;
                clock_style = "analog";
                format = "{:%H:%M:%S}";
                shadow = true;
              };
            };
            "desktop-widget-0000000000000002" = {
              inherit output;
              type = "weather";
              settings = {
                background = false;
                show_forecast = false;
              };
            };
          };
        };

        # Screen Idle
        idle = {
          pre_action_fade_seconds = 10;
          behavior = {
            lock = {
              enabled = true;
              timeout = 300;
              command = "noctalia:session lock";
            };
            screen-off = {
              enabled = true;
              timeout = 360;
              command = "noctalia:dpms-off";
              resume_command = "noctalia:dpms-on";
            };
            suspend = {
              enabled = true;
              timeout = 600;
              action = "suspend";
              lock_before_suspend = true;
            };
          };
        };

        # Lock Screen
        lockscreen = {
          enabled = true;
          dnd = true;
          blurred_desktop = false;
          blur_intensity = 0.0;
          tint_intensity = 0.25;
          transition = ["honeycomb"];
        };

        # Lockscreen Widgets
        lockscreen_widgets = {
          enabled = true;
          schema_version = 2;
          widget_order = [
            "lockscreen-login-box@${output}"
            "lockscreen-widget-0000000000000001"
          ];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            "lockscreen-login-box@${output}" = {
              inherit output;
              type = "login_box";
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                center_password_text = false;
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_session_buttons = false;
              };
            };
            "lockscreen-widget-0000000000000001" = {
              inherit output;
              type = "clock";
              settings.format = "{:%H:%M:%S}";
            };
          };
        };

        # Night Light
        nightlight = {
          enabled = true;
          temperature_day = 6500;
          temperature_night = 4000;
        };

        # Weather
        weather.enabled = true;
        location = {
          auto_locate = true;
          sunset = "19:00";
          sunrise = "06:00";
        };

        # Plugins
        plugins = {
          source = [
            {
              name = "official";
              kind = "git";
              location = "https://github.com/noctalia-dev/official-plugins";
            }
            {
              name = "community";
              kind = "git";
              location = "https://github.com/noctalia-dev/community-plugins";
            }
            {
              name = "local";
              kind = "path";
              location = files.noctalia;
            }
          ];
          enabled =
            [
              "noctalia/notes"
              "noctalia/screen_recorder"
              "noctalia/timer"
              "maydayv7/keyhelp"
            ]
            ++ lib.optional sync "rylos/syncthing";
        };
        plugin_settings."noctalia/notes".panel_placement = "attached";
        plugin_settings."noctalia/screen_recorder" = {
          copy_to_clipboard = true;
          video_source = "portal";
        };
      };

      # Color Palette
      customPalettes.stylix.dark = with config.lib.stylix.colors.withHashtag; {
        primary = base0D;
        onPrimary = base00;
        secondary = base0E;
        onSecondary = base00;
        tertiary = base0C;
        onTertiary = base00;
        error = base08;
        onError = base00;
        surface = base00;
        onSurface = base05;
        surfaceVariant = base01;
        onSurfaceVariant = base04;
        outline = base03;
        shadow = base00;
        hover = base0C;
        onHover = base00;
        terminal = {
          normal = {
            black = base00;
            red = base08;
            green = base0B;
            yellow = base0A;
            blue = base0D;
            magenta = base0E;
            cyan = base0C;
            white = base05;
          };
          bright = {
            black = base03;
            red = base08;
            green = base0B;
            yellow = base0A;
            blue = base0D;
            magenta = base0E;
            cyan = base0C;
            white = base07;
          };
          foreground = base05;
          background = base00;
          cursor = base05;
          cursorText = base00;
          selectionFg = base05;
          selectionBg = base02;
        };
      };
    };
  };
}
