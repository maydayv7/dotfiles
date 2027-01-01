## Steam ##
{
  flake.modules.nixos.steam = {
    hardware.steam-hardware.enable = true;
    programs.steam = {
      enable = true;
      protontricks.enable = true;
      localNetworkGameTransfers.openFirewall = true;
      remotePlay.openFirewall = true;
    };

    home-manager.sharedModules = [
      {
        home.persist.directories = [
          ".local/share/applications"
          ".local/share/icons/hicolor"
          ".steam"
          ".local/share/Steam"
        ];
      }
    ];
  };
}
