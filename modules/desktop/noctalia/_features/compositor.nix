## Umbriel session
{inputs, ...}: {
  nixos = _: {
    imports = [inputs.umbriel.nixosModules.default];
    programs.umbriel.enable = true;
  };

  home = {config, ...}: {
    imports = [inputs.umbriel.homeModules.default];

    programs.umbriel = {
      enable = true;
      settings = {
        general = {
          mod_key = "Super";
          show_cheatsheet = false;
          focus_on_activate = true;
          xwayland = true;
          xwayland_native_resolution = true;
        };

        events.lid_close = "noctalia msg session lock";

        input = {
          tiled_edge_resize = true;
          focus.follows_mouse = "sloppy";
          mouse.accel_profile = "flat";
          middle_click_paste = false;

          keyboard = {
            layout = "us";
            numlock_toggle = true;
          };

          touchpad = {
            tap = true;
            tap_and_drag = true;
            natural_scroll = true;
            disable_while_typing = false;
          };

          cursor = {
            inherit (config.stylix.cursor) size;
            theme = config.stylix.cursor.name;
            hide_when_typing = true;
            follows_focus = true;
          };
        };
      };
    };
  };
}
