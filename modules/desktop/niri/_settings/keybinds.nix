## Compositor Binds
_: {lib, ...}: {
  wayland.windowManager.niri.settings = {
    input.disable-power-key-handling = true;
    binds = let
      sh = command: ["sh" "-c" command];
    in
      {
        # Compositor
        "Alt+F4".close-window = {};
        "Super+Q".close-window = {};
        "Super+C".center-window = {};
        "Super+E".maximize-window-to-edges = {};
        "Super+Shift+E".fullscreen-window = {};
        "Super+bracketright".set-column-width = "+10%";
        "Super+bracketleft".switch-preset-column-width = {};
        "Super+equal".maximize-column = {};
        "Super+minus".switch-preset-window-height = {};
        "Super+semicolon".toggle-window-floating = {};
        "Super+apostrophe".switch-focus-between-floating-and-tiling = {};
        "Super+Shift+Tab".toggle-column-tabbed-display = {};

        "Super+Tab".toggle-overview = {};
        "Super+Right".focus-column-or-monitor-right = {};
        "Super+Left".focus-column-or-monitor-left = {};
        "Super+Up".focus-window-or-workspace-up = {};
        "Super+Down".focus-window-or-workspace-down = {};

        "Super+Shift+Right".consume-or-expel-window-right = {};
        "Super+Shift+Left".consume-or-expel-window-left = {};
        "Super+Shift+Up".move-window-up-or-to-workspace-up = {};
        "Super+Shift+Down".move-window-down-or-to-workspace-down = {};
        "Super+Shift+Return".move-window-to-monitor-next = {};

        # Screenshots
        "Print".spawn = sh "noctalia msg screenshot-region";
        "Shift+Print".spawn = sh "noctalia msg screenshot-fullscreen pick";
        "Ctrl+Print".spawn = sh "noctalia msg screenshot-window";

        # Controls
        "Super+L" = {
          spawn = sh "noctalia msg session lock";
          _props.hotkey-overlay-title = "Lock Screen";
        };

        "XF86AudioPlay".spawn = sh "noctalia msg media toggle";
        "XF86AudioPrev".spawn = sh "noctalia msg media previous";
        "XF86AudioNext".spawn = sh "noctalia msg media next";
        "XF86AudioMute" = {
          spawn = sh "noctalia msg volume-mute";
          _props.allow-when-locked = true;
          _props.repeat = false;
        };
        "XF86AudioMicMute" = {
          spawn = sh "noctalia msg mic-mute";
          _props.allow-when-locked = true;
          _props.repeat = false;
        };
        "XF86AudioRaiseVolume".spawn = sh "noctalia msg volume-up";
        "XF86AudioLowerVolume".spawn = sh "noctalia msg volume-down";
        "XF86MonBrightnessUp".spawn = sh "noctalia msg brightness-up";
        "XF86MonBrightnessDown".spawn = sh "noctalia msg brightness-down";
        "XF86KbdBrightnessUp".spawn = sh "noctalia msg keyboard-backlight-up";
        "XF86KbdBrightnessDown".spawn = sh "noctalia msg keyboard-backlight-down";

        # Mouse
        "Super+Shift+MouseRight".switch-preset-window-width = {};
        "Super+WheelScrollUp" = {
          focus-column-left = {};
          _props.cooldown-ms = 150;
        };
        "Super+WheelScrollDown" = {
          focus-column-right = {};
          _props.cooldown-ms = 150;
        };
        "Super+Shift+WheelScrollUp" = {
          focus-workspace-up = {};
          _props.cooldown-ms = 150;
        };
        "Super+Shift+WheelScrollDown" = {
          focus-workspace-down = {};
          _props.cooldown-ms = 150;
        };

        # Keyhelp
        "Super+slash" = {
          spawn = ["noctalia" "msg" "plugin" "maydayv7/keyhelp:controller" "all" "toggle" "niri"];
          _props.repeat = false;
          _props.hotkey-overlay-title = "Keyhelp";
        };
      }
      //
      # Workspaces
      lib.mergeAttrsList (map (num: {
        "Super+${toString num}".focus-workspace = num;
        "Super+Shift+${toString num}".move-window-to-workspace = num;
      }) (lib.range 1 9));
  };
}
