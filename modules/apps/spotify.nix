## Spotify Configuration ##
{inputs, ...}: {
  flake.modules.homeManager.spotify = {
    config,
    lib,
    pkgs,
    ...
  }: let
    isNoctalia = config.gui.desktop == "noctalia";
  in {
    imports = [inputs.spicetify.homeManagerModules.default];
    home.persist.directories = [
      ".config/spotify"
      ".cache/spotify"
    ];

    stylix.targets.spicetify.enable = false;
    programs.spicetify =
      {
        enable = true;

        # Player Improvements
        enabledCustomApps = with pkgs.spicetify.apps; [
          betterLibrary
          localFiles
          newReleases
        ];

        enabledExtensions = with pkgs.spicetify.extensions; [
          goToSong
          history
          loopyLoop
          playNext
          popupLyrics
          seekSong
          showQueueDuration
          volumePercentage
        ];
      }
      // lib.optionalAttrs isNoctalia {
        theme = pkgs.spicetify.themes.catppuccin;
        colorScheme = "macchiato";
      };
  };
}
