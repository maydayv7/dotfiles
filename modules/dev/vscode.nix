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
        vscode = ["code-url-handler.desktop"];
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
            jnoortheen.nix-ide # Nix
            github.vscode-pull-request-github # GitHub
            mkhl.shfmt # Shell
            ecmel.vscode-html-css # CSS
            redhat.vscode-xml # XML
            ms-vscode.cpptools # C/C++
            dbaeumer.vscode-eslint # JS
            dart-code.dart-code # Dart
            dart-code.flutter # Flutter
            redhat.java # Java
            rust-lang.rust-analyzer # Rust
            tombi-toml.tombi # TOML

            # Python
            ms-python.python
            charliermarsh.ruff
            detachhead.basedpyright
          ]
          ++ (with pkgs.vscode-marketplace; [
            cweijan.vscode-office # Document Viewer
            bruno-api-client.bruno # API Client
            langningchen.cph-ng # CP

            # Live Server
            (yandeu.five-server.overrideAttrs (old: {
              postInstall =
                (old.postInstall or "")
                + ''
                  substituteInPlace "$out/share/vscode/extensions/yandeu.five-server/node_modules/@yandeu/open-cjs/bundle.cjs" \
                    --replace-fail 'var index_default = open;' 'var index_default = async (url, options) => {
                      if (options?.app?.name !== "workbench.integratedBrowser") return open(url, options);
                      await require("vscode").commands.executeCommand("workbench.action.browser.open", url);
                      return { command: "${pkgs.coreutils}/bin/true", cliArguments: [] };
                    };'
                '';
            }))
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
