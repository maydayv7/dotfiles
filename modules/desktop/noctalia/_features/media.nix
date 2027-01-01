## Media
{util ? null, ...}: {
  nixos = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      celluloid
      lollypop
      papers
      snapshot
    ];
  };

  home = {
    # Default Applications
    xdg.mimeApps.defaultApplications = util.build.mime {
      audio = ["org.gnome.Lollypop.desktop"];
      document = ["org.gnome.Papers.desktop"];
      pdf = ["org.gnome.Papers.desktop"];
      video = ["io.github.celluloid_player.Celluloid.desktop"];
    };

    # Persisted Files
    home.persist.directories = [".local/share/lollypop"];
  };
}
