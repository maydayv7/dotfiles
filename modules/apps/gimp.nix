## GIMP Image Editor ##
{
  flake.modules.homeManager.gimp = {pkgs, ...}: {
    home = {
      packages = [pkgs.gimp3];
      persist.directories = [
        ".config/GIMP"
        ".cache/gimp"
      ];
    };
  };
}
