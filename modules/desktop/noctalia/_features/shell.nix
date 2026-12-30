## Noctalia Shell
{files ? null, ...}: {
  home = {
    config,
    osConfig ? {},
    lib,
    inputs,
    ...
  }: let
    output = osConfig.gui.display or "";
    sync = config.services.syncthing.enable;
  in {
    imports = [inputs.noctalia.homeModules.default];

    home.persist.directories = [
      ".cache/noctalia"
      ".local/state/noctalia"
    ];

    systemd.user.services.noctalia.Unit = {
      After = lib.mkForce ["umbriel.service"];
      Before = ["graphical-session.target"];
    };

    stylix.targets.noctalia.enable = true;
    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      settings = {
        shell = {
          # Compositor
          umbriel_overview_type_to_launch_enabled = true;
          umbriel_overview_close_on_launch_enabled = true;
          umbriel_audio_provider_enabled = false;

          # General
          avatar_path = "~/.face";
          polkit_agent = true;
          password_style = "random";
          launch_apps_as_systemd_services = true;
          settings_show_advanced = true;
          greeter_sync.auto_sync = true;

          launcher = {
            default_view = "all";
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
            show_all_outputs = true;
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

        theme.templates = {
          builtin_ids = ["umbriel" "luciole"];
          enable_builtin_templates = true;
          enable_community_templates = false;
        };

        # Bar
        bar.main = {
          layer = "auto";
          position = "top";
          start = ["launcher" "group:g1" "taskbar" "active_window"];
          center = ["spacer1" "clipboard" "recorder" "clock" "weather" "notes" "spacer2"];
          end = [
            "group:g2"
            "bluetooth"
            "network"
            "media"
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
              id = "g1";
              members = ["displays" "noctalia/umbriel-companion:bar" "maydayv7/keyhelp:submap"];
            }
            {
              id = "g2";
              members = ["tray"] ++ lib.optional sync "syncthing";
            }
          ];
        };

        # Widgets
        widget = {
          battery.actions.right = "exec compositor gamemode";
          clock.anchor = true;
          network.show_label = false;
          volume.hide_label_when_muted = true;
          privacy.hide_inactive = true;
          notes.type = "noctalia/notes:notes";
          recorder.type = "noctalia/screen_recorder:recorder";
          displays.type = "prponkshe/umbriel-displays:bar";
          launcher = {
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
            album_art_only = true;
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

        # Wallpaper
        wallpaper = {
          enabled = true;
          fill_mode = "crop";
          transition_on_startup = true;
          transition = ["crt"];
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
        hooks.session_locked = "noctalia msg media pause";
        lockscreen = {
          enabled = true;
          dnd = true;
          blurred_desktop = false;
          blur_intensity = 0.0;
          tint_intensity = 0.25;
          transition = ["crt"];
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
              location = files.noctalia.plugins;
            }
          ];
          enabled =
            [
              "noctalia/notes"
              "noctalia/screen_recorder"
              "noctalia/timer"
              "maydayv7/keyhelp"
              "noctalia/umbriel-companion"
              "prponkshe/umbriel-displays"
            ]
            ++ lib.optional sync "rylos/syncthing";
        };
        plugin_settings = {
          "noctalia/notes".panel_placement = "attached";
          "noctalia/screen_recorder" = {
            copy_to_clipboard = true;
            video_source = "portal";
          };
          "maydayv7/keyhelp".umbriel_path = lib.getExe config.programs.umbriel.package;
        };
      };
    };
  };
}
