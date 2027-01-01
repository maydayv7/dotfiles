## qBittorrent Client ##
{config, ...}: let
  inherit (config) util;
  client = ["org.qbittorrent.qBittorrent.desktop"];
in {
  flake.modules.homeManager.torrent = {pkgs, ...}: {
    home = {
      packages = [pkgs.qbittorrent];
      persist.directories = [
        ".config/qBittorrent"
        ".local/share/qBittorrent"
      ];
    };

    xdg.mimeApps.defaultApplications = util.build.mime {
      magnet = client;
      torrent = client;
    };
  };
}
