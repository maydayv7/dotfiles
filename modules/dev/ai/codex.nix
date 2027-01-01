## OpenAI Codex ##
{config, ...}: let
  inherit (config.flake) modules;
in {
  flake.modules.homeManager.codex-cli = {
    config,
    pkgs,
    ...
  }: {
    imports = [./_common.nix];

    home = {
      packages = [pkgs.bubblewrap];
      persist.directories = [".codex"];
    };

    programs.codex = {
      enable = true;
      package = pkgs.llm.codex;
      mutableSettings = true;
      enableMcpIntegration = true;
      skills = config.ai._skills;

      settings = {
        approval_policy = "on-request";
        approvals_reviewer = "user";
        sandbox_mode = "workspace-write";
        sandbox_workspace_write.network_access = true;
        web_search = "live";

        features.tui_workspace = false;
        tui = {
          notifications = true;
          notification_condition = "unfocused";
          copy_on_select = "never";
          status_line = [
            "model-with-reasoning"
            "current-dir"
            "git-branch"
            "approval-mode"
            "context-remaining"
            "weekly-limit"
            "task-progress"
          ];
        };
      };
    };
  };

  flake.modules.homeManager.codex = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = [modules.homeManager.codex-cli];

    programs.vscode.profiles.default.extensions =
      lib.mkIf config.programs.vscode.enable
      (with pkgs.vscode-marketplace.openai; [chatgpt codex-audio]);

    home = {
      packages = [pkgs.llm.chatgpt];
      persist.directories = [".config/Codex" ".cache/Codex"];
    };

    programs.codex.settings.desktop = rec {
      appearanceTheme = "dark";
      appearanceLightChromeTheme = appearanceDarkChromeTheme;
      appearanceDarkChromeTheme = with config.lib.stylix.colors.withHashtag; {
        accentSource = "custom";
        contrast = 70;
        opaqueWindows = false;

        fonts = let
          font = builtins.toJSON config.stylix.fonts.monospace.name;
        in {
          ui = font;
          content = font;
          code = font;
        };

        accent = base0D;
        ink = base05;
        surface = base00;
        semanticColors = {
          diffAdded = base0B;
          diffRemoved = base08;
          skill = base0E;
        };
      };
    };
  };
}
