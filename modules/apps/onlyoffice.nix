## OnlyOffice Configuration ##
{config, ...}: let
  inherit (config) util;
in {
  flake.modules.homeManager.onlyoffice = _: {
    programs.onlyoffice = {
      enable = true;
      settings = {
        UITheme = "theme-contrast-dark";
        editorWindowMode = false;
      };
    };

    home.persist.directories = [".local/share/onlyoffice"];
    xdg.mimeApps.defaultApplications = util.build.mime {
      office = ["onlyoffice-desktopeditors.desktop"];
    };
  };
}
