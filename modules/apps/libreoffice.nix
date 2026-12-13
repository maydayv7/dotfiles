## LibreOffice Configuration ##
{
  flake.modules.homeManager.libreoffice = {pkgs, ...}: {
    home = {
      packages = [pkgs.libreoffice];
      persist.directories = [".config/libreoffice"];
    };
  };
}
