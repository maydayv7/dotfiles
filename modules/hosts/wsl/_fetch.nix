## WSL Fastfetch ##
{
  config,
  lib,
  ...
}: let
  original = builtins.fromJSON config.flake.files.fetch;
  omitted = ["bios" "display" "de" "wm" "lm" "wmtheme" "theme" "icons" "cursor"];
  text = builtins.toJSON (original
    // {
      modules =
        builtins.filter
        (entry: builtins.isString entry || !(builtins.elem entry.type omitted))
        original.modules;
    });
in {
  nixos.environment.etc."fastfetch/config.jsonc" = {inherit text;};
  home.home.file.".config/fastfetch/config.jsonc" = lib.mkForce {inherit text;};
}
