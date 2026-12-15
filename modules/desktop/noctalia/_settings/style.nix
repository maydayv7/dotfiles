## Compositor appearance
{
  inputs,
  lib,
  ...
}: {
  home.persist.directories = [".config/umbriel"];

  programs.umbriel.settings = {
    include.optional.files = ["outputs.toml" "noctalia.toml"];

    appearance = {
      border_width = 2;
      corner_radius = 10;
      title_bar.mode = "off";

      shadow = {
        enabled = true;
        offset_x = 0;
        offset_y = 2;
        softness = 20;
      };

      blur = {
        enabled = true;
        brightness = 1.0;
        contrast = 1.0;
        passes = 2;
      };
    };
    window_rule = [{blur = true;}];

    effects.preset =
      lib.mapAttrs (_: shader: {
        inherit shader;
        kind = "screen";
      })
      inputs.self.files.noctalia.shaders;

    animation = let
      reflow = "spring:1,1100";
      navigation = "spring:1,900";
    in {
      windows_in = {
        style = "popin";
        scale = 0.96;
        curve = "easeoutcubic";
        duration_ms = 200;
      };
      windows_out = {
        style = "fade";
        curve = "easeinquad";
        duration_ms = 100;
      };

      windows_move.curve = reflow;
      windows_resize.curve = reflow;
      scratchpad.curve = reflow;

      workspaces = {
        style = "slide";
        curve = navigation;
      };
      overview = {
        curve = navigation;
        workspace_curve = reflow;
      };
    };
  };
}
