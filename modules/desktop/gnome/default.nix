## GNOME DE ##
{config, ...}: let
  inherit (config) util;
  inherit (config.flake) files;
  inherit (config.flake.modules) nixos homeManager;

  base = import ../_base.nix {};
  main = import ./_main.nix {inherit util files;};
in {
  flake.modules = {
    nixos.gnome.imports = [
      ./_common.nix
      (base.nixos or {})
      (main.nixos or {})
      nixos.qt
      nixos.gtk
    ];

    homeManager.gnome = {
      gui.desktop = "gnome";
      imports =
        [
          (base.home or {})
          (main.home or {})
          homeManager.qt
          homeManager.gtk
        ]
        ++ # Desktop Settings
        map (p: import p {inherit util files;}) (util.map.modules.list ./_settings);
    };
  };
}
