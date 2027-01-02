## Shell Configuration ##
{config, ...}: let
  inherit (config.flake) files modules;

  editor = {
    autoindent = true;
    backup = true;
    clipboard = "external";
    cursorline = true;
    eofnewline = false;
    helpsplit = "vsplit";
    hltrailingws = true;
    infobar = true;
    matchbrace = true;
    keymenu = true;
    mouse = true;
    reload = "prompt";
    ruler = true;
    saveundo = true;
    scrollbar = true;
    smartpaste = true;
    statusline = true;
    syntax = true;
  };

  edit = ''
    e() { "''${EDITOR:-nano}" "$@"; }
  '';

  bash = {
    options = [
      "autocd"
      "cdspell"
      "checkjobs"
      "checkwinsize"
      "cmdhist"
      "extglob"
      "globstar"
      "histappend"
    ];

    history = {
      historySize = 100000;
      historyFileSize = 100000;
      historyControl = [
        "erasedups"
        "ignoredups"
        "ignorespace"
      ];
      historyIgnore = [
        "rm"
        "killall"
      ];
    };
  };

  zsh = {
    autopair = pkgs: ''
      source ${pkgs.zsh-autopair}/share/zsh/zsh-autopair/autopair.zsh
    '';

    keybindings = ''
      bindkey '^[[1;5C' forward-word
      bindkey '^[[1;5D' backward-word
      bindkey '^[[3;5~' kill-word
      bindkey '^[[3~'   delete-char
      bindkey '^[[5~'   beginning-of-history
      bindkey '^[[6~'   end-of-history
      bindkey '^[[A'    up-line-or-search
      bindkey '^[[B'    down-line-or-search
      bindkey '^[[C'    forward-char
      bindkey '^[[D'    backward-char
      bindkey '^[[F'    end-of-line
      bindkey '^[[H'    beginning-of-line
      bindkey '^H'      backward-kill-word
      bindkey '^J'      backward-kill-line
    '';
  };
in {
  flake.modules = {
    nixos.shell = {
      imports = [modules.nixos.shell-cli];
      programs = {
        bash.vteIntegration = true;
        zsh.vteIntegration = true;
      };
    };

    nixos.shell-cli = {
      lib,
      pkgs,
      ...
    }: {
      config = {
        environment = {
          shells = [pkgs.bashInteractive];

          # Text Editor
          variables."EDITOR" = "micro";
          systemPackages = [pkgs.micro];
          interactiveShellInit = edit;
        };

        home-manager.sharedModules = [
          {programs.micro.package = lib.mkDefault null;}
        ];

        systemd.tmpfiles.rules = let
          settings = pkgs.writeText "micro-settings.json" (builtins.toJSON editor);
        in [
          "d /root/.config 0700 root root -"
          "d /root/.config/micro 0700 root root -"
          "L+ /root/.config/micro/settings.json - - - - ${settings}"
        ];

        programs = {
          nano = {
            enable = true;
            syntaxHighlight = true;
            nanorc = files.nano;
          };

          # Bourne Shell
          bash.promptInit = ''
            ${lib.concatMapStringsSep "\n" (opt: "shopt -s ${opt}") bash.options}

            HISTCONTROL=${lib.concatStringsSep ":" bash.history.historyControl}
            HISTFILESIZE=${toString bash.history.historyFileSize}
            HISTIGNORE=${lib.concatStringsSep ":" bash.history.historyIgnore}
            HISTSIZE=${toString bash.history.historySize}
          '';

          # Z Shell
          zsh = {
            enable = true;
            autosuggestions.enable = true;
            enableCompletion = false;
            syntaxHighlighting.enable = true;
            setOptions = [
              "autocd"
              "EXTENDED_HISTORY"
              "HIST_EXPIRE_DUPS_FIRST"
            ];

            promptInit = zsh.keybindings;
            interactiveShellInit = zsh.autopair pkgs;
          };
        };
        system.userActivationScripts.zshrc = "touch .zshrc";
      };
    };

    homeManager.shell = {
      config,
      lib,
      osConfig ? null,
      pkgs,
      ...
    }: let
      standalone = osConfig == null;
    in {
      stylix.targets.micro.enable = true;

      home = {
        sessionVariables."EDITOR" = lib.mkIf standalone (lib.mkDefault "micro");
        persist = {
          files = [
            ".bash_history"
            ".zsh_history"
          ];
          directories = [
            ".config/micro"
            ".local/share/bash"
            ".cache/zsh"
          ];
        };
      };

      programs = {
        # Bourne Shell
        bash =
          bash.history
          // {
            enable = true;
            shellOptions = lib.mkIf standalone bash.options;
            initExtra = lib.mkIf standalone edit;
          };

        # Z Shell
        zsh = {
          enable = true;
          autosuggestion.enable = lib.mkIf standalone true;
          syntaxHighlighting.enable = lib.mkIf standalone true;
          setOptions = lib.mkIf standalone ["autocd"];
          initContent = lib.mkIf standalone (lib.mkMerge [
            (lib.mkOrder 550 (zsh.autopair pkgs))
            edit
            zsh.keybindings
          ]);

          history = {
            path = "${config.home.homeDirectory}/.zsh_history";
            size = 100000;
            save = 100000;
            extended = true;
            expireDuplicatesFirst = true;
            ignoreDups = true;
            ignoreSpace = true;
            share = true;
          };
        };

        # Text Editor
        micro = {
          enable = true;
          settings = editor;
        };
      };
    };
  };
}
