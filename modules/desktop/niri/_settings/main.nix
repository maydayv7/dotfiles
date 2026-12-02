## Compositor Settings
_: {
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (config.lib.stylix.colors) base04 base08;
in {
  wayland.windowManager.niri = {
    # ? # Use 'nwg-displays' to configure monitors
    extraConfig = lib.mkBefore ''
      include "monitors.kdl" optional=true
      include "workspaces.kdl" optional=true
    '';

    settings = {
      # XWayland support
      environment."DISPLAY" = ":0";
      spawn-at-startup = [(lib.getExe pkgs.xwayland-satellite) ":0"];

      screenshot-path = "~/Pictures/Screenshots/%Y-%m-%d-%H%M%S.png";
      hotkey-overlay = {
        skip-at-startup = true;
        hide-not-bound = true;
      };

      input = {
        keyboard.numlock = true;
        mouse.accel-profile = "flat";
        warp-mouse-to-focus = {};
        workspace-auto-back-and-forth = true;
        focus-follows-mouse._props.max-scroll-amount = "90%";
        touchpad = {
          tap = {};
          natural-scroll = {};
        };
      };

      gestures.hot-corners.top-left = {};

      # Window Switcher
      recent-windows = {
        open-delay-ms = 150;
        highlight = {
          active-color = "#${base04}";
          urgent-color = "#${base08}";
          padding = 30;
          corner-radius = 7;
        };
        previews = {
          max-height = 480;
          max-scale = 0.5;
        };
        binds = {
          "Alt+Tab".next-window = {};
          "Alt+Shift+Tab".previous-window = {};
          "Alt+grave".next-window._props.filter = "app-id";
          "Alt+Shift+grave".previous-window._props.filter = "app-id";
        };
      };
    };
  };
}
