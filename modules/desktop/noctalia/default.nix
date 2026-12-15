## Noctalia Desktop ##
{
  config,
  inputs,
  ...
}: let
  inherit (config) util;
  inherit (config.flake) files;
  inherit (config.flake.modules) nixos homeManager;

  base = import ../_base.nix {};
  args = {inherit util files inputs;};
  features = map (p: import p args) (util.map.modules.list ./_features);
in {
  flake.modules = {
    nixos.noctalia.imports =
      [
        (base.nixos or {})
        nixos.qt
        nixos.gtk
      ]
      ++ map (f: f.nixos or {}) features;

    homeManager.noctalia = {
      gui.desktop = "noctalia";
      imports =
        [
          (base.home or {})
          homeManager.qt
          homeManager.gtk
        ]
        ++ map (f: f.home or {}) features
        ++ util.map.modules.list ./_settings;
    };
  };
}
