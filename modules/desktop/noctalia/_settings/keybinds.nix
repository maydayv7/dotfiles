## Keybindings
{
  config,
  lib,
  ...
}: let
  bind = action: {
    inherit action;
    repeat = false;
  };
  locked = repeat: command: {
    action = "spawn noctalia msg ${command}";
    allow_when_locked = true;
    inherit repeat;
  };
  submap = {
    name,
    toggle,
    keys,
    repeat ? false,
  }: let
    prefix = "submap[${name}],";
  in
    {
      ${toggle} = bind "submap ${name}";
      "${prefix}Escape" = bind "submap reset";
      "${prefix}${toggle}" = bind "submap reset";
    }
    // lib.mapAttrs' (key: action: lib.nameValuePair "${prefix}${key}" {inherit action repeat;}) keys;
in {
  programs.umbriel.settings.keybinds =
    lib.mapAttrs (_: bind) {
      Super = "overview-toggle";
      "Super+Tab" = "overview-toggle spread";
      "Super+BackSpace" = "workspace-set-layout toggle scrolling dwindle master stacking";
      "Alt+A" = "window-focus-last";
      "Alt+Q" = "window-minimize";
      "Alt+Shift+Q" = "window-restore-minimized";
      "Super+C" = "window-center";
      "Super+E" = "window-toggle-maximize-to-edges";
      "Alt+F4" = "window-close";
      "Super+Q" = "window-close";
      "Super+Shift+Q" = "window-kill";
      "Super+Shift+E" = "window-toggle-fullscreen";
      "Super+Alt+E" = "window-toggle-windowed-fullscreen";
      "Super+P" = "window-toggle-pinned";
      "Super+semicolon" = "window-toggle-floating";
      "Super+G" = "spawn compositor gamemode";
      "Super+S" = "spawn compositor shader";

      "Super+F" = "spawn luciole";
      "Super+Shift+F" = "spawn xed";
      "Super+T" = "spawn ${config.home.sessionVariables."TERMINAL"}";
      "Super+W" = "spawn firefox";
      "Super+Return" = "spawn pgrep -x resources || resources";
      "Super+Shift+B" = "spawn pgrep -x overskride || overskride";
      "Super+Shift+P" = "spawn pwvucontrol";
      "Super+Shift+N" = "spawn env XDG_CURRENT_DESKTOP=GNOME gnome-control-center wifi";
      XF86Calculator = "spawn qalculate-gtk";
      XF86WebCam = "spawn snapshot";
    }
    // lib.mapAttrs (_: command: bind "spawn noctalia msg ${command}") {
      "Super+A" = "panel-toggle launcher";
      "Super+D" = "panel-toggle prponkshe/umbriel-displays:panel";
      "Alt+Tab" = "window-switcher hold current";
      "Alt+Shift+Tab" = "window-switcher hold current reverse";
      "Super+slash" = "plugin maydayv7/keyhelp:controller all toggle umbriel";
      "Super+Shift+A" = "settings-toggle";
      "Super+Shift+C" = "color-pick";
      "Super+Escape" = "panel-toggle session";
      "Super+N" = "panel-toggle notifications";
      "Super+V" = "panel-toggle clipboard";
      "Super+L" = "session lock";
      "Print" = "screenshot-region";
      "Shift+Print" = "screenshot-fullscreen pick";
      "Ctrl+Print" = "screenshot-window";
    }
    // submap {
      name = "Move";
      toggle = "Super+M";
      keys = {
        Left = "window-move-left";
        Right = "window-move-right";
        Up = "window-move-up";
        Down = "window-move-down";
        "Shift+Left" = "window-move-by -30 0";
        "Shift+Right" = "window-move-by 30 0";
        "Shift+Up" = "window-move-by 0 -30";
        "Shift+Down" = "window-move-by 0 30";
        C = "window-center";
        P = "window-toggle-pinned";
        comma = "window-move-to-workspace-silent-previous";
        period = "window-move-to-workspace-silent-next";
      };
    }
    // submap {
      name = "Resize";
      toggle = "Super+R";
      repeat = true;
      keys = {
        Left = "window-modify-primary-extent -0.01";
        Right = "window-modify-primary-extent 0.01";
        Up = "window-modify-secondary-extent -0.01";
        Down = "window-modify-secondary-extent 0.01";
      };
    }
    // {
      "Super+Shift+Escape" = {
        action = "shortcuts-inhibit-toggle";
        allow_when_inhibited = true;
        repeat = false;
      };
      "Super+equal" = {
        action = "zoom-in";
        allow_when_locked = true;
      };
      "Super+minus" = {
        action = "zoom-out";
        allow_when_locked = true;
      };
      "Super+Shift+minus" = {
        action = "zoom-reset";
        allow_when_locked = true;
      };

      XF86TouchpadToggle = (bind "spawn compositor touchpad") // {allow_when_locked = true;};
      XF86AudioPlay = locked false "media toggle";
      XF86AudioPrev = locked false "media previous";
      XF86AudioNext = locked false "media next";
      XF86AudioMute = locked false "volume-mute";
      XF86AudioMicMute = locked false "mic-mute";
      XF86KbdBrightnessUp = locked false "keyboard-backlight-up";
      XF86KbdBrightnessDown = locked false "keyboard-backlight-down";
      XF86AudioRaiseVolume = locked true "volume-up";
      XF86AudioLowerVolume = locked true "volume-down";
      XF86MonBrightnessUp = locked true "brightness-up";
      XF86MonBrightnessDown = locked true "brightness-down";
    };
}
