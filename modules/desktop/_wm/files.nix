## File Manager
{
  util ? null,
  inputs ? null,
  ...
}: {
  nixos = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (config.programs.luciole) package;
  in {
    imports = [inputs.luciole.nixosModules.default];

    programs.luciole.enable = true;
    services.udisks2.enable = true;
    services.dbus.packages = [package];
    xdg.portal = {
      extraPortals = [package];
      config = lib.genAttrs ["common" "hyprland" "niri"] (_: {
        "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      });
    };

    environment.systemPackages = [pkgs.file-roller];
  };

  home = _: {
    imports = [
      inputs.dicons.homeManagerModules.default
      inputs.luciole.homeModules.default
    ];

    services.dicons = {
      enable = true;
      settings.show-trash = true;
    };

    dconf.settings."org/gtk/gtk4/settings/file-chooser".sort-directories-first = true;

    programs = {
      noctalia.settings.theme.templates.builtin_ids = ["luciole"];
      luciole = {
        enable = true;
        settings.browser = {
          browse_archives = true;
          chooser_directories_first = true;
          chooser_view_mode = "miller";
          density = "comfortable";
          directories_first = true;
          restore_last_window = true;
          single_click_location_edit = true;
          view_mode = "miller";
        };
      };
    };

    xdg.mimeApps.defaultApplications = util.build.mime {
      archive = ["org.gnome.FileRoller.desktop"];
      directory = ["dev.noctalia.luciole.desktop"];
    };

    home.persist.directories = [
      ".config/luciole"
      ".local/state/luciole"
    ];
  };
}
