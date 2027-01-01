## Remmina Remote Desktop ##
{
  flake.modules.homeManager.remmina = {
    services.remmina = {
      enable = true;
      systemdService.enable = true;
    };

    home.persist.directories =
      map (directory: {
        inherit directory;
        mode = "0700";
      }) [
        ".config/remmina"
        ".local/share/remmina"
        ".cache/remmina"
      ];
  };
}
