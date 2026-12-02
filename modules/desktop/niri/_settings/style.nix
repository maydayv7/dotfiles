## Style
_: {
  config,
  lib,
  osConfig ? null,
  ...
}: let
  inherit (config.lib.stylix.colors.withHashtag) base00 base05 base0D;
  fancy = osConfig.gui.fancy or false;
in {
  wayland.windowManager.niri.extraConfig = lib.mkAfter ''
    prefer-no-csd true
    overview { backdrop-color "${base00}"; }

    layout {
      gaps 7
      background-color "${base00}"
      default-column-width { proportion 0.5; }
      preset-column-widths {
        proportion 0.3333333333333333
        proportion 0.5
        proportion 0.6666666666666666
        proportion 0.85
      }
      preset-window-heights {
        proportion 0.3333333333333333
        proportion 0.5
        proportion 0.6666666666666666
        proportion 1.0
      }
      border { width 1; }
      focus-ring {
        on
        width 1
        active-color "${base0D}"
      }
      insert-hint { color "${base05}"; }
      tab-indicator {
        on
        place-within-column true
        position "left"
        length total-proportion=1.0
        width 7
        gap 7
        gaps-between-tabs 7
        corner-radius 7
      }
      shadow {
        on
        spread 4
        softness 8
        offset x=0 y=0
      }
    }

    blur {
      ${lib.optionalString (!fancy) "off"}
      passes 2
      offset 2
      noise 0.02
    }

    window-rule {
      clip-to-geometry true
      draw-border-with-background false
      geometry-corner-radius 7.0 7.0 7.0 7.0
    }
  '';
}
