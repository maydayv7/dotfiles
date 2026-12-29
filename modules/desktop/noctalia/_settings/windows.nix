## Window and layer rules
_: let
  floating = match: {
    inherit match;
    default_floating = true;
  };
  pinned = match: (floating match) // {default_pinned = true;};
in {
  programs.umbriel.settings = {
    window_rule = [
      # Browser
      (pinned {title = "^Picture-in-[Pp]icture$";})
      (floating {
        app_id = "firefox";
        title = "Library";
      })
      {
        match = {
          app_id = "firefox";
          title = "^(Firefox — )?Sharing Indicator$";
        };
        default_scratchpad = "sharing";
      }
      {
        match = {
          app_id = "^(firefox|brave-browser)$";
          title = "^.* is sharing (your screen|a window)[.]?$";
        };
        default_scratchpad = "sharing";
      }

      # System dialogs
      (floating {app_id = "^dev[.]noctalia[.]Noctalia$";})
      (floating {title = "^(Open File|Open Folder|Save As|Save File|Select a File|Extract|.*Properties)$";})
      ((pinned {app_id = "^(pinentry(-.+)?|gcr-prompter)$";}) // {dim_behind = 0.4;})
      ((floating {
          app_id = [
            "^xdg-desktop-portal-gtk$"
            "^dev[.]noctalia[.]luciole-chooser$"
            "^dev[.]noctalia[.]UmbrielSharePicker$"
            "^dev[.]noctalia[.]UmbrielShortcuts$"
          ];
        })
        // {dim_behind = 0.4;})

      # Utilities
      (floating {app_id = "warp-taskbar";})
      (pinned {
        app_id = [
          "^com[.]saivert[.]pwvucontrol$"
          "^io[.]github[.]kaii_lb[.]Overskride$"
          "^gnome-control-center$"
          "^org[.]gnome[.]Settings$"
        ];
      })
    ];

    layer_rule = [
      {
        match.namespace = "^noctalia-.*$";
        blur = true;
        blur_ignore_alpha = 0.6;
      }
    ];
    animation.layers.enabled = false;
  };
}
