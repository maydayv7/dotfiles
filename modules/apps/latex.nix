## LaTeX Configuration ##
{config, ...}: let
  inherit (config) util;
in {
  flake.modules = {
    nixos.latex = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        texliveFull
        tex-fmt
        setzer
      ];
    };

    homeManager.latex = {
      config,
      lib,
      pkgs,
      ...
    }: {
      home.persist.directories = [".config/setzer"];
      xdg.mimeApps.defaultApplications = util.build.mime {
        latex = ["org.cvfosammmm.Setzer.desktop"];
      };

      programs.vscode.profiles.default = lib.mkIf config.programs.vscode.enable {
        extensions = [pkgs.vscode-extensions.james-yu.latex-workshop];
        userSettings = {
          "[latex]"."editor.defaultFormatter" = "James-Yu.latex-workshop";
          "latex-workshop.formatting.latex" = "tex-fmt";
          "latex-workshop.formatting.tex-fmt.path" = lib.getExe pkgs.tex-fmt;
        };
      };
    };
  };
}
