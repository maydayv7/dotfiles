## Shell Integration
_: {
  home = {
    config,
    lib,
    ...
  }: {
    programs.noctalia.settings = {
      shell = {
        niri_overview_type_to_launch_enabled = true;
        niri_overview_close_on_launch_enabled = true;
      };
      plugin_settings."maydayv7/keyhelp".niri_path = lib.getExe config.wayland.windowManager.niri.package;
    };
  };
}
