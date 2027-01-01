## KDE Connect ##
{
  flake.modules = {
    nixos.kdeconnect = {
      programs.kdeconnect = {
        enable = true;
        package = null;
        openFirewall = true;
      };
    };

    homeManager.kdeconnect = {
      config,
      lib,
      pkgs,
      ...
    }: let
      isGnome = config.gui.desktop == "gnome";
      inherit (pkgs.gnomeExtensions) gsconnect;
    in {
      home.packages = lib.optional isGnome gsconnect;
      dconf.settings."org/gnome/shell".enabled-extensions = lib.mkIf isGnome [gsconnect.extensionUuid];

      services.kdeconnect = {
        enable = !isGnome;
        indicator = config.services.kdeconnect.enable;
      };
      home.persist.directories = lib.optional config.services.kdeconnect.enable ".config/kdeconnect";
    };
  };
}
