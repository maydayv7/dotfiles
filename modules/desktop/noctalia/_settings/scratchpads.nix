## Stash and dropdowns
{lib, ...}: let
  pad = name: {
    inherit name;
    capture_launches = false;
    hide_when_empty = true;
  };

  dropdown = app_id: anchor: y: {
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
      ((pad "term") // {spawn_when_empty = "kitty --class dropterm";})
      ((pad "calc") // {spawn_when_empty = "qalculate-gtk --new-instance --class=dropcalc --name=dropcalc";})
    ];
    window_rule = lib.mkAfter [
      (dropdown "^dropterm$" "top" 0)
      (dropdown "^dropcalc$" "bottom" 30)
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
