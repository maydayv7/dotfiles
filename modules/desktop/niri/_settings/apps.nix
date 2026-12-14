{
  wayland.windowManager.niri = {
    ## Keybindings
    settings.binds = let
      sh = command: ["sh" "-c" command];
      runOnce = app: args: sh "pgrep ${app} || ${app} ${args}";
    in {
      # Applications
      "Super+F" = {
        spawn = ["luciole"];
        _props.hotkey-overlay-title = "Files";
      };

      "Super+Shift+F" = {
        spawn = ["xed"];
        _props.hotkey-overlay-title = "Text Editor";
      };

      "Super+T" = {
        spawn = ["kitty"];
        _props.hotkey-overlay-title = "Terminal";
      };

      "Super+W" = {
        spawn = ["firefox"];
        _props.hotkey-overlay-title = "Browser";
      };

      "Super+Return" = {
        spawn = runOnce "resources" "";
        _props.hotkey-overlay-title = "Task Manager";
      };

      "XF86Calculator" = {
        spawn = ["qalculate-gtk"];
        _props.hotkey-overlay-title = "Calculator";
      };

      "XF86WebCam" = {
        spawn = ["snapshot"];
        _props.hotkey-overlay-title = "Camera";
      };

      # Shell
      "Super+A" = {
        spawn = sh "noctalia msg panel-toggle launcher";
        _props.hotkey-overlay-title = "Launcher";
      };

      "Super+Shift+A" = {
        spawn = sh "noctalia msg settings-toggle";
        _props.hotkey-overlay-title = "Settings";
      };

      "Super+N" = {
        spawn = sh "noctalia msg panel-toggle notifications";
        _props.hotkey-overlay-title = "Notifications";
      };

      "Super+V" = {
        spawn = sh "noctalia msg panel-toggle clipboard";
        _props.hotkey-overlay-title = "Clipboard";
      };

      "Super+Escape" = {
        spawn = sh "noctalia msg panel-toggle session";
        _props.hotkey-overlay-title = "Power Menu";
      };

      # Utilities
      "Super+Shift+C" = {
        spawn = ["noctalia" "msg" "color-pick"];
        _props.hotkey-overlay-title = "Color Picker";
      };

      "Super+Shift+B" = {
        spawn = runOnce "overskride" "";
        _props.hotkey-overlay-title = "Bluetooth Settings";
      };

      "Super+Shift+N" = {
        spawn = sh "env XDG_CURRENT_DESKTOP=GNOME gnome-control-center wifi";
        _props.hotkey-overlay-title = "Network Settings";
      };

      "Super+Shift+P" = {
        spawn = ["pwvucontrol"];
        _props.hotkey-overlay-title = "Audio Settings";
      };

      "Super+D" = {
        spawn = runOnce "nwg-displays" "";
        _props.hotkey-overlay-title = "Display Settings";
      };
    };

    ## Window Rules
    extraConfig = ''
      window-rule {
        match app-id="^qalculate-gtk$"
        open-floating true
        default-column-width { proportion 0.5; }
        default-window-height { proportion 0.9; }
        default-floating-position relative-to="right" x=5 y=0
      }
      window-rule {
        match title="^Picture-in-[Pp]icture$"
        match app-id="^dev[.]noctalia[.]luciole-chooser$"
        match app-id="^xdg-desktop-portal-gtk$"
        match app-id="^com[.]saivert[.]pwvucontrol$"
        match app-id="^io[.]github[.]kaii_lb[.]Overskride$"
        match app-id="^nwg-displays$"
        match app-id="^org[.]gnome[.]Settings$"
        match app-id="^gnome-control-center$"
        match app-id="^warp-taskbar$"
        match app-id="^zenity$"
        open-floating true
      }
    '';
  };
}
