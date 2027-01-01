{config, ...}: let
  inherit (config.flake) files modules;
in {
  flake.modules.nixos.v7 = {pkgs, ...}: {
    users.users.v7 = {
      isNormalUser = true;
      description = "V 7";
      uid = 1000;
      group = "users";
      shell = pkgs.zsh;
    };
  };

  flake.modules.homeManager = {
    v7 = {
      config,
      lib,
      ...
    }: {
      imports = [modules.homeManager.v7-cli];
      home.file = {
        ".face".source = ./profile.png;
        ".config/goa-1.0/accounts.conf".text = builtins.readFile ./accounts.conf;
        ".config/gtk-3.0/bookmarks".text = lib.mkBefore ''
          file://${config.home.homeDirectory}/Projects Projects
        '';
      };
    };

    v7-notes = {lib, ...}: {
      imports = [modules.homeManager.notes];
      apps.obsidian.vault = "${files.path.files}/Sync/Notes";
      home.file.".config/gtk-3.0/bookmarks".text = lib.mkAfter ''
        file://${files.path.files}/Sync Sync
      '';
    };

    v7-cli = {
      config,
      lib,
      ...
    }: let
      cfg = config.security.nix-secrets;
      key = files.path.keys + "/v7.ssh.pub";
      github = {
        user = "maydayv7";
        mcp = config.programs.mcp.servers ? github;
      };
    in {
      id = {
        name = "V7";
        mail = "mail@maydayv7.dev";
      };

      home = {
        persist.directories = ["Projects"];
        file."Projects/dotfiles".source = config.lib.file.mkOutOfStoreSymlink files.path.system;
      };

      security.nix-secrets = {
        secrets = {
          "users/v7/ssh-config" = {};
          "users/v7/cachix-token" = {};
          "users/v7/github-pat" = {};
          "users/v7/github-ro" = {};
        };

        templates = let
          github-pat = cfg.secrets."users/v7/github-pat";
          github-ro = cfg.secrets."users/v7/github-ro";
          env-var = config.programs.mcp.servers.github.bearer_token_env_var;
        in
          {
            "nix-access-tokens.conf".content = ''
              extra-access-tokens = github.com=${github-ro}
            '';

            "gh-hosts.yml" = {
              path = "${config.home.homeDirectory}/.config/gh/hosts.yml";
              content = ''
                github.com:
                    git_protocol: https
                    user: ${github.user}
                    oauth_token: ${github-pat}
                    users:
                        ${github.user}:
                            oauth_token: ${github-pat}
              '';
            };
          }
          // lib.optionalAttrs github.mcp {
            "github-mcp.sh".content = ''
              if [ -z "''${${env-var}+x}" ]; then
                export ${env-var}='${github-ro}'
              fi
            '';
          };
      };

      nix.extraOptions = "!include ${cfg.templates."nix-access-tokens.conf".path}";
      programs = {
        git = {
          settings.github = {inherit (github) user;};
          signing = {
            format = "ssh";
            signByDefault = true;
            key = "key::${lib.fileContents key}";
            allowedSigners = ''
              ${config.id.mail} namespaces="git" ${lib.fileContents key}
            '';
          };
        };

        ssh.includes = [cfg.secrets."users/v7/ssh-config".path];
        zsh.initContent = lib.mkIf github.mcp (lib.mkAfter ''
          if [[ -r ${cfg.templates."github-mcp.sh".path} ]]; then
            source ${cfg.templates."github-mcp.sh".path}
          fi
        '');
      };
    };
  };
}
