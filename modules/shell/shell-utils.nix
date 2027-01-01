## Shell Utilities ##
{config, ...}: let
  inherit (config.flake) files;

  tools = pkgs: with pkgs; [fastfetch fd lolcat tree];

  aliases = {
    hi = "echo 'Hi there. How are you?'";
    bye = "exit";
    c = "bat";
    l = "eza -b -h -l -F --octal-permissions --time-style iso";
    grep = "grep --color";
    colors = "${files.scripts.colors}";
    sike = "fastfetch";
  };
in {
  flake.modules = {
    nixos.shell-utils = {
      config,
      lib,
      pkgs,
      ...
    }: {
      config = {
        environment = {
          # Utilities
          systemPackages =
            tools pkgs
            ++ (with pkgs; [
              bat
              eza
              hstr
              yazi

              (
                if config.hardware.nvidia.enabled
                then btop-cuda
                else btop
              )
            ]);

          etc."fastfetch/config.jsonc".text = lib.mkDefault files.fetch;
          shellAliases = aliases;
        };

        # Command Correction Helper
        programs.pay-respects = {
          enable = true;
          alias = "f";
        };

        home-manager.sharedModules = [
          {
            programs = {
              btop.package = lib.mkDefault null;
              eza.package = lib.mkDefault null;
              yazi.package = lib.mkDefault null;
            };
          }
        ];
      };
    };

    homeManager.shell-utils = {
      lib,
      osConfig ? null,
      pkgs,
      ...
    }: let
      standalone = osConfig == null;
    in {
      stylix.targets = {
        bat.enable = true;
        btop.enable = true;
        yazi.enable = true;
      };

      home = {
        packages = lib.mkIf standalone (tools pkgs);
        shellAliases = lib.mkIf standalone aliases;

        file.".config/fastfetch/config.jsonc" = lib.mkIf standalone {text = files.fetch;};
        persist = {
          files = [".hstr_favorites"];
          directories = [".local/share/zoxide"];
        };
      };

      programs = {
        pay-respects = lib.mkIf standalone {
          enable = true;
          options = ["--alias" "f"];
        };

        btop.enable = true; # Resource Monitor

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
