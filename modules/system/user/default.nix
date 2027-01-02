## User Configuration ##
{
  config,
  inputs,
  ...
}: let
  inherit (config.flake) files modules;

  mkUserModule = profile: {
    imports = [inputs.home-manager.nixosModules.home-manager];

    users.mutableUsers = false;
    users.extraUsers.root = {
      isNormalUser = false;
      extraGroups = ["wheel"];
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {inherit inputs;};
      sharedModules = [profile];
    };

    # XDG directories
    xdg.directories.enable = true;
    environment.sessionVariables."XDG_BIN_HOME" = "$HOME/.local/bin";
  };
in {
  flake.modules = {
    nixos.user = mkUserModule modules.homeManager.default;
    nixos.user-cli = mkUserModule modules.homeManager.cli;

    homeManager.user-cli = {lib, ...}: {
      # Mutable file support
      imports = [(import ./_mutable.nix)];

      # User Identity
      options.id = {
        name = lib.mkOption {
          description = "User Full Name";
          type = lib.types.str;
          default = "Default User";
        };

        mail = lib.mkOption {
          description = "User Mail ID";
          type = lib.types.str;
          default = "";
          example = "user@email.com";
        };
      };

      config = {
        news.display = "show";
        xdg.enable = true;
        home.backupFileExtension = "bak";

        # User Services
        systemd.user = {
          enable = true;
          startServices = true;
        };
      };
    };

    homeManager.user = {
      config,
      lib,
      ...
    }: {
      imports = [modules.homeManager.user-cli];
      config = {
        # Environment Settings
        home.file = {
          ".local/share/backgrounds".source = files.wallpapers.path;
          ".config/gtk-3.0/bookmarks" = {
            text = lib.mkBefore ''
              file://${config.home.homeDirectory}/Downloads Downloads
              file://${config.home.homeDirectory}/Pictures Pictures
              file://${config.home.homeDirectory}/Documents Documents
            '';
            force = true;
          };
        };

        # User Directories
        xdg = {
          enable = true;
          mime.enable = true;
          mimeApps.enable = true;
          configFile."mimeapps.list".force = true;
          userDirs = {
            enable = true;
            createDirectories = true;
            desktop = "$HOME/Desktop";
            documents = "$HOME/Documents";
            download = "$HOME/Downloads";
            music = "$HOME/Music";
            pictures = "$HOME/Pictures";
            publicShare = "$HOME/Public";
            templates = "$HOME/Templates";
            videos = "$HOME/Videos";
            extraConfig."SCREENSHOTS" = "$HOME/Pictures/Screenshots";
          };
        };
      };
    };
  };
}
