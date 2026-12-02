## Mouse Firmware ##
_: {
  flake.modules = {
    nixos.mouse = _: {
      programs.solaar.enable = true;
      hardware.logitech.wireless.enable = true;
    };

    homeManager.mouse = _: {
      home.persist.directories = [".config/solaar"];
    };
  };
}
