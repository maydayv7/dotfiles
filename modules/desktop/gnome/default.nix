## GNOME DE ##
{
  config,
  lib,
  ...
}: let
  inherit (config) util;
  inherit (config.flake) files;
  inherit (config.flake.modules) nixos homeManager;

  base = import ../_base.nix {inherit nixos homeManager;};
  main = import ./_main.nix {inherit util files;};
in {
  flake.modules = {
    nixos.gnome.imports = [
      ./_common.nix
      base.nixos
      main.nixos
    ];

    homeManager.gnome = {
      gui.desktop = "gnome";
      home.sessionVariables."TERMINAL" = lib.mkDefault "ghostty";
      imports =
        [
          base.home
          main.home
          homeManager.ghostty
        ]
        ++ # Desktop Settings
        map (p: import p {inherit util files;}) (util.map.modules.list ./_settings);
    };
  };
}
