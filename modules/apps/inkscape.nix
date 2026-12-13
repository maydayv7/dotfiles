## Inkscape Vector Editor ##
{
  flake.modules.homeManager.inkscape = {pkgs, ...}: {
    home = {
      packages = [pkgs.inkscape];
      persist.directories = [".config/inkscape"];
    };
  };
}
