## Window management
{lib, ...}: {
  programs.umbriel.settings = {
    layout = {
      mode = "scrolling";
      gap = 3;
      extent_presets = [0.333 0.5 0.667 1.0];

      scrolling = {
        default_extent_fraction = 0.5;
        center_on_overview_select = true;
      };

      dwindle = {
        preserve_split = true;
        new_toward_cursor = true;
      };

      master = {
        position = "left";
        default_width_fraction = 0.55;
      };

      stacking.drop_zones = true;
    };

    window_rule = [
      {
        match.is_alone = true;
        default_maximize = true;
        border_width = 0;
        corner_radius = 0;
      }
    ];

    overview = {
      zoom = 0.5;
      shortcuts = false;
      background_blur = true;
      workspace_wallpaper = true;
      spread = {
        all_outputs = true;
        all_workspaces = true;
        workspace_strip = true;
      };
    };

    input.touchpad.gestures.four_finger = {
      up = "overview";
      down = "overview_spread";
    };

    keybinds =
      lib.mapAttrs (_: action: {
        inherit action;
        repeat = false;
      }) {
        "Super+Left" = "window-focus-or-output-left";
        "Super+Right" = "window-focus-or-output-right";
        "Super+Up" = "window-focus-or-output-up";
        "Super+Down" = "window-focus-or-output-down";
        "Super+Shift+Left" = "window-move-left";
        "Super+Shift+Right" = "window-move-right";
        "Super+Shift+Up" = "window-move-up";
        "Super+Shift+Down" = "window-move-down";
        "Super+Space" = "layout-toggle-split";
        "Super+grave" = "column-toggle-tabbed";
        "Alt+grave" = "column-focus-tab-next";
        "Alt+Shift+grave" = "column-focus-tab-previous";
        "Super+bracketleft" = "window-cycle-primary-extent-back";
        "Super+bracketright" = "window-cycle-primary-extent";
        "Super+Shift+bracketright" = "column-center";
      };
  };
}
