## Stash and dropdowns
{
  config,
  lib,
  ...
}: let
  inherit (config.programs.umbriel.settings) appearance layout;
  topInset = appearance.border_width + layout.gap;

  terminal = config.home.sessionVariables."TERMINAL";
  termClass = "local.dropterm";

  pad = name: {
    inherit name;
    capture_launches = false;
    hide_when_empty = true;
  };

  dropdown = name: command:
    (pad name)
    // {
      spawn_when_empty = command;
      sticky = true;
      proportional_size = true;
    };

  dropdownRule = app_id: anchor: y: {
    match = {inherit app_id;};
    default_floating_size = {
      width = 0.75;
      height = 0.6;
    };
    default_position = {
      inherit anchor y;
      x = 0;
    };
  };
in {
  programs.umbriel.settings = {
    scratchpad = [
      (pad "Stash")
      (pad "sharing")
      (dropdown "term" "${terminal} --class=${termClass}")
      ((dropdown "calc" "qalculate-gtk --new-instance --class=dropcalc --name=dropcalc") // {modal = false;})
    ];
    window_rule = lib.mkAfter [
      (dropdownRule "^${lib.escapeRegex termClass}$" "top" topInset)
      (dropdownRule "^dropcalc$" "bottom" 20)
    ];
    animation.scratchpad.dim = 0.3;

    keybinds = {
      "Super+0" = "scratchpad-toggle Stash";
      "Super+Shift+0" = "window-toggle-scratchpad Stash";
      "Super+Shift+T" = "scratchpad-toggle term";
      "Super+Shift+equal" = "scratchpad-toggle calc";
    };
  };
}
