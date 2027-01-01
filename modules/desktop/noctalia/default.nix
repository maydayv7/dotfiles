## Noctalia Desktop ##
{
  config,
  inputs,
  lib,
  ...
}: let
  inherit (config) util;
  inherit (config.flake) files;
  inherit (config.flake.modules) nixos homeManager;

  base = import ../_base.nix {inherit nixos homeManager;};
  args = {inherit util files inputs;};
  features = map (p: import p args) (util.map.modules.list ./_features);
in {
  flake.modules = {
    nixos.noctalia.imports = [base.nixos] ++ map (f: f.nixos or {}) features;
    homeManager.noctalia = {
      gui.desktop = "noctalia";
      home.sessionVariables."TERMINAL" = lib.mkDefault "kitty";
      imports =
        [
          base.home
          homeManager.gthumb
          homeManager.kitty
        ]
        ++ map (f: f.home or {}) features
        ++ util.map.modules.list ./_settings;
    };
  };
}
