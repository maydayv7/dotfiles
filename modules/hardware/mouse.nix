## Mouse Firmware ##
{
  flake.modules.nixos.mouse = {
    programs.solaar.enable = true;
    hardware.logitech.wireless.enable = true;
    home-manager.sharedModules = [
      {home.persist.directories = [".config/solaar"];}
    ];
  };
}
