## Compositor Plugins
_: {
  lib,
  pkgs,
  osConfig ? {},
  ...
}: let
  fancy = osConfig.gui.fancy or false;

  lua = import ./_lib.nix lib;
  inherit (lua) inline permission;
  luaBool = b:
    if b
    then "true"
    else "false";

  cursorMode =
    if fancy
    then "tilt"
    else "none";
in {
  # Workspaces per Monitor
  xdg.configFile."hypr/hyprsplit/init.lua".source = "${pkgs.custom.hypr-split}/init.lua";
  wayland.windowManager.hyprland = rec {
    settings.hs = {
      _var = inline ''(function() local hs = require("hyprsplit"); hs.config({ num_workspaces = 9 }); return hs end)()'';
    };

    plugins = with pkgs; [hyprlandPlugins.hypr-dynamic-cursors custom.hypr-overview];
    settings.permission = map (plugin:
      permission "^${lib.escapeRegex (
        if lib.types.package.check plugin
        then "${plugin}/lib/lib${plugin.pname}.so"
        else toString plugin
      )}$" "plugin" "allow")
    plugins;

    extraConfig = ''
      -- Cursor Effects
      if hl.plugin.dynamic_cursors then
        hl.config({ plugin = { dynamic_cursors = {
          enabled = true,
          mode = "${cursorMode}",
          hyprcursor = { enabled = true, nearest = 1 },
          shake = { enabled = true, effects = false, ipc = false },
          tilt = { activation = "negative_quadratic" },
        } } })
      end

      -- Workspace Overview
      if hl.plugin.scrolloverview then
        hl.config({ plugin = { scrolloverview = {
          gesture_distance = 300,
          scale = 0.5,
          workspace_gap = 100,
          layout = "vertical",
          wallpaper = 2,
          blur = ${luaBool fancy},
          shadow = {
            enabled = ${luaBool fancy},
            color = "rgba(000000cc)",
            range = 10,
            render_power = 2,
          },
        } } })

        hl.plugin.scrolloverview.gesture({ fingers = 4, direction = "vertical" })
      end
    '';
  };
}
