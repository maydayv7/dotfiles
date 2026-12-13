## Visual Studio Code Editor ##
{config, ...}: let
  inherit (config) util;
  inherit (config.flake) files;
in {
  flake.modules.homeManager.vscode = {
    config,
    lib,
    pkgs,
    ...
  }: let
    font = config.stylix.fonts.monospace.name;
    terminal = config.home.sessionVariables."TERMINAL" or "";
    isGnome = config.gui.desktop == "gnome";
  in {
    xdg.mimeApps = let
      mime = util.build.mime {
        code = ["code.desktop"];
        markdown = ["code.desktop"];
        text = ["code.desktop"];
      };
    in {
      defaultApplications = mime;
      associations.added = mime;
    };

    stylix.targets.vscode.enable = false;
    programs.vscode = {
      enable = true;
      package = pkgs.unstable.vscode.override {
        commandLineArgs = lib.optionalString pkgs.stdenv.hostPlatform.isLinux "--password-store=gnome-libsecret";
      };

      profiles.default = {
        # Keyboard Shortcuts
        inherit (files.vscode) keybindings;

        # Settings
        mutableUserSettings = true;
        userSettings = lib.mkMerge [
          (files.vscode.settings
            // {
              "workbench.colorTheme" = lib.mkDefault "Dark 2026";
              "editor.fontFamily" = "'${font}', 'monospace', monospace";
              "terminal.external.linuxExec" = terminal;
            })
          (lib.mkIf isGnome {
            "workbench.productIconTheme" = "adwaita";
          })
          (let
            lemminx = "${pkgs.lemminx}/bin/lemminx";
          in {
            "xml.server.preferBinary" = true;
            "xml.server.binary.path" = lemminx;
            "xml.server.binary.trustedHashes" = [(builtins.hashFile "sha256" lemminx)];
            "direnv.restart.automatic" = true;
            "direnv.path.executable" = "${pkgs.direnv}/bin/direnv";
            "direnv.status.show" = true;
          })
        ];

        ## Extensions
        extensions = with pkgs.vscode-extensions;
          [
            aaron-bond.better-comments # Annotations
            editorconfig.editorconfig # .editorconfig
            esbenp.prettier-vscode # Formatter
            file-icons.file-icons # File Icons
            naumovs.color-highlight # Color Viewer
            johnpapa.vscode-peacock # Workspace Color

            mkhl.direnv # Direnv Integration
            github.vscode-pull-request-github # GitHub
            dart-code.dart-code # Dart
            dart-code.flutter # Flutter
            jnoortheen.nix-ide # Nix
            mkhl.shfmt # Shell
            ms-vscode.cpptools # C/C++
            redhat.java # Java
            rust-lang.rust-analyzer # Rust
            tombi-toml.tombi # TOML
            yzhang.markdown-all-in-one # Markdown

            # Python
            ms-python.python
            charliermarsh.ruff
            detachhead.basedpyright

            # HTML/CSS/XML
            ecmel.vscode-html-css
            redhat.vscode-xml

            # JS
            dbaeumer.vscode-eslint
            ms-vscode.live-server # Live Preview
          ]
          ++ (with pkgs.vscode-marketplace; [
            cweijan.vscode-office # Document Viewer
            bruno-api-client.bruno # API Client
            langningchen.cph-ng # CP
          ])
          ++ lib.optionals isGnome [pkgs.vscode-extensions.piousdeer.adwaita-theme];
      };
    };

    home = {
      packages = with pkgs; [
        nixd
        alejandra
        shfmt
      ];

      persist.directories = [
        ".config/Code"
        ".vscode"
        ".vscode-shared"
      ];
    };
  };
}
