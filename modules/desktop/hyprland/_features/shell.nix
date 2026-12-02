## Shell Integration
_: {
  home = {
    config,
    lib,
    ...
  }: {
    programs.noctalia.settings = let
      hyprctl = lib.getExe' config.wayland.windowManager.hyprland.package "hyprctl";
    in {
      # Bar
      bar.main = {
        start = ["control-center" "taskbar" "group:g1" "active_window"];
        capsule_group = lib.mkBefore [
          {
            id = "g1";
            members = [
              "minimize"
              "maydayv7/hyprland-layout:indicator"
              "maydayv7/hyprland-submap:indicator"
            ];
          }
        ];
      };

      widget = {
        # Game Mode
        battery.actions.right = "exec hyprutils gamemode";

        # Minimize Button
        minimize = {
          type = "custom_button";
          glyph = "arrow-bar-to-down";
          tooltip = "Minimize window";
          actions = {
            right = "exec ${hyprctl} eval 'require(\"scripts.minimized\").show()'";
            left = "exec ${hyprctl} dispatch 'hl.dsp.window.move({ workspace = \"special:minimized\", follow = false })'";
          };
        };
      };

      # Plugins
      plugins.enabled = lib.mkAfter [
        "maydayv7/hyprland-submap"
        "maydayv7/hyprland-layout"
      ];
      plugin_settings = {
        "maydayv7/keyhelp".hyprctl_path = hyprctl;
        "maydayv7/hyprland-submap" = {
          hyprctl_path = hyprctl;
          aliases = [
            "inhibit=Inhibit"
            "resize=Resize"
            "move=Move"
            "minimized=Minimized"
            "scrolloverview=Overview"
          ];
        };
        "maydayv7/hyprland-layout" = {
          layout_command = "${hyprctl} getoption -j general:layout";
          float_command = "${hyprctl} repl 'require(\"scripts.floatws\").enabled()'";
        };
      };
    };
  };
}
