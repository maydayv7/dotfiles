## Shell Utilities ##
{
  config,
  inputs,
  ...
}: let
  inherit (config.flake) files;
in {
  flake.modules = {
    nixos.shell-utils = {pkgs, ...}: {
      imports = [inputs.direnv-instant.nixosModules.direnv-instant];

      config = {
        environment = {
          # Utilities
          systemPackages = with pkgs; [
            btop
            fastfetch
            fd
            hstr
            lolcat
            tree
            yazi
            zellij
          ];

          # Fetch
          etc."fastfetch/config.jsonc".text = files.fetch;

          # Command Aliases
          shellAliases = {
            hi = "echo 'Hi there. How are you?'";
            bye = "exit";
            c = "bat";
            l = "eza -b -h -l -F --octal-permissions --time-style iso";
            grep = "grep --color";
            colors = "${files.scripts.colors}";
            sike = "fastfetch";
          };
        };

        ## Program Configuration
        programs = {
          # Command Correction Helper
          pay-respects = {
            enable = true;
            alias = "f";
          };

          # Direnv Support
          direnv = {
            enable = true;
            nix-direnv.enable = true;
          };
          direnv-instant.enable = true;
        };
      };
    };

    homeManager.shell-utils = {
      stylix.targets = {
        bat.enable = true;
        btop.enable = true;
        yazi.enable = true;
        zellij.enable = true;
      };

      home.persist = {
        files = [".hstr_favorites"];
        directories = [
          ".local/share/direnv"
          ".local/share/zoxide"
        ];
      };

      programs = {
        btop.enable = true; # Resource Monitor

        # Terminal Multiplexer
        zellij = {
          enable = true;
          extraConfig = files.zellij;
        };

        # Text Search
        ripgrep = {
          enable = true;
          arguments = [
            "--smart-case"
            "--hidden"
            "--heading"
            "--line-number"
            "--column"
            "--color=auto"
            "--max-columns=150"
            "--max-columns-preview"
            "--colors=line:style:bold"
            "--colors=path:fg:cyan"
            "--colors=path:style:bold"
            "--colors=match:fg:magenta"
            "--colors=match:style:bold"
          ];
        };

        # Command History Manager
        hstr = {
          enable = true;
          enableBashIntegration = true;
          enableZshIntegration = true;
        };

        # File Manager
        yazi = {
          enable = true;
          enableBashIntegration = true;
          enableZshIntegration = true;
        };

        # Smarter cd
        zoxide = {
          enable = true;
          enableBashIntegration = true;
          enableZshIntegration = true;
        };

        # Pager
        bat = {
          enable = true;
          config = {
            style = "full";
            italic-text = "always";
          };
        };

        # File Lister
        eza = {
          enable = true;
          enableBashIntegration = true;
          enableZshIntegration = true;
          colors = "auto";
          icons = "auto";
          git = true;
          extraOptions = ["--group-directories-first"];
        };
      };
    };
  };
}
