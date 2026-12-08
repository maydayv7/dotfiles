## KMSCON Configuration ##
{
  flake.modules.nixos.kmscon = _: {
    stylix.targets.kmscon.enable = true;
    services.kmscon = {
      enable = true;
      config = {
        hwaccel = false;
        mouse = true;
      };
    };
  };
}
