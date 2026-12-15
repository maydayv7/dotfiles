## Per-monitor dynamic workspaces
{lib, ...}: {
  programs.umbriel.settings = {
    workspaces.back_and_forth = true;

    keybinds = let
      bind = action: {
        inherit action;
        repeat = false;
      };
    in
      {
        "Super+comma" = bind "workspace-previous";
        "Super+period" = bind "workspace-next";
        "Super+WheelDown" = bind "workspace-previous";
        "Super+WheelUp" = bind "workspace-next";
        "Super+Shift+comma" = bind "window-move-to-workspace-silent-previous";
        "Super+Shift+period" = bind "window-move-to-workspace-silent-next";
        "Super+Alt+comma" = bind "output-focus-left";
        "Super+Alt+period" = bind "output-focus-right";
        "Super+Shift+Alt+comma" = bind "window-move-to-output-previous";
        "Super+Shift+Alt+period" = bind "window-move-to-output-next";
      }
      // lib.mergeAttrsList (map (n: {
          "Super+${toString n}" = bind "workspace-switch --index ${toString n}";
          "Super+Shift+${toString n}" = bind "window-move-to-workspace-silent --index ${toString n}";
        })
        (lib.range 1 9));
  };
}
