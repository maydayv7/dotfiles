## Pitivi Video Editor ##
{
  flake.modules.homeManager.pitivi = {pkgs, ...}: {
    home = {
      packages = [pkgs.pitivi];
      persist.directories = [".config/pitivi"];
    };
  };
}
