## Gaming Environment ##
{
  flake.modules.nixos.games = {lib, ...}: {
    hardware = {
      cpu.mode = lib.mkOverride 51 "performance";
      xpadneo.enable = true; # Controller
    };

    # ? # Use 'gamemoderun <command>'
    programs.gamemode.enable = true;

    home-manager.sharedModules = [
      {home.persist.directories = ["Games"];}
    ];
  };
}
