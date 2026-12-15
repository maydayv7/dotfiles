## App Integration
_: {
  home = {lib, ...}: {
    # GTK Apps
    dconf.settings."org/gnome/desktop/wm/preferences" = {
      action-double-click-titlebar = "none";
      button-layout = "appmenu";
    };

    # Browser
    home.file.".config/mozilla/firefox/default/chrome/userChrome.css".text = ''
      #TabsToolbar {
        -moz-window-dragging: no-drag;
      }
    '';

    programs = {
      # QT Apps
      umbriel.settings.environment."QT_WAYLAND_DISABLE_WINDOWDECORATION" = "1";

      # Editors
      onlyoffice.settings.titlebar = "system";
      zed-editor.userSettings."title_bar"."button_layout" = lib.mkForce "";
      vscode.profiles.default.userSettings = {
        "window.titleBarStyle" = "custom";
        "window.controlsStyle" = "hidden";
      };
    };
  };
}
