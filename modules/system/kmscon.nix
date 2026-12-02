## KMSCON Configuration ##
{
  flake.modules.nixos.kmscon = {config, ...}: {
    services.kmscon = {
      enable = true;
      config = {
        hwaccel = false;
        mouse = true;
        font-name = config.stylix.fonts.monospace.name;
      };
    };
  };
}
