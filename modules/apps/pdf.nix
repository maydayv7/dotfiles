## PDF and Scanning Utilities ##
{
  flake.modules.homeManager.pdf = {pkgs, ...}: {
    home = {
      packages = with pkgs; [
        pdfarranger
        unstable.scantpaper
        simple-scan
        xournalpp
      ];
      persist.files = [".config/scantpaperrc"];
    };
  };
}
