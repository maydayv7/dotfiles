## FreeFileSync Configuration ##
{
  flake.modules.homeManager.freefilesync = {pkgs, ...}: {
    home = {
      packages = [pkgs.freefilesync];
      persist.directories = [".config/FreeFileSync"];
    };
  };
}
