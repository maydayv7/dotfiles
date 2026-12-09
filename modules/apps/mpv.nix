## mpv Media Player ##
{
  flake.modules.homeManager.mpv = {pkgs, ...}: {
    stylix.targets.mpv.enable = true;

    programs.mpv = {
      enable = true;
      defaultProfiles = ["high-quality"];
      scripts = with pkgs.mpvScripts; [
        mpris
        thumbfast
        uosc
      ];

      config = {
        hwdec = "auto-safe";
        save-position-on-quit = true;
        sub-file-paths = "Subs:subs:Subtitles:subtitles";
        osc = false;
      };

      bindings = {
        MBTN_RIGHT = "script-binding uosc/menu";
        "Ctrl+Shift+p" = "script-binding uosc/playlist";
        "Ctrl+Shift+c" = "script-binding uosc/chapters";
      };
    };

    home.persist.directories = [
      ".config/mpv"
      ".local/state/mpv"
    ];
  };
}
