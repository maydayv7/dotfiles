## Nix Configuration ##
{
  config,
  inputs,
  ...
}: let
  inherit (config.flake) files;
in {
  flake.modules = {
    nixos.nix = {
      config,
      lib,
      pkgs,
      ...
    }: {
      options.system.nix = {
        tools = lib.mkEnableOption "Enable Additional Nix Tools";
        index = lib.mkEnableOption "Enable Package Indexer";
      };

      config = lib.mkMerge [
        {
          nix = {
            package = pkgs.nixFlakes; # Version

            extraOptions = "include ${files.nix}";
            settings = {
              warn-dirty = false;
              sandbox = true;
              auto-optimise-store = true;
              min-free = 1024 * 1024 * 1024;
              max-free = 10 * 1024 * 1024 * 1024;
              allowed-users = [
                "root"
                "@wheel"
              ];
              trusted-users = ["@wheel"];
            };

            # Garbage Collection
            gc = {
              automatic = true;
              dates = "weekly";
              options = "--delete-older-than 7d";
            };

            # Registry
            nixPath = ["/etc/nix/inputs"];
            registry = builtins.mapAttrs (_: value: {flake = value;}) (
              lib.filterAttrs (_: value: value ? outputs) inputs
            );
          };

          nixpkgs.flake = {
            setNixPath = false;
            setFlakeRegistry = false;
          };

          environment.etc =
            lib.mapAttrs' (name: value: {
              name = "nix/inputs/${name}";
              value = {
                source = value.outPath;
              };
            })
            inputs;
        }

        ## Tools
        (lib.mkIf config.system.nix.tools {
          nix.settings.system-features = [
            "kvm"
            "big-parallel"
          ];

          environment.systemPackages = with pkgs; [
            nix-output-monitor
            cachix
            manix
            deadnix
            statix
          ];
        })
      ];
    };

    homeManager.nix = {
      lib,
      osConfig ? {},
      ...
    }: let
      enable = osConfig.system.nix.index or false;
    in {
      xdg.configFile."nixpkgs/config.nix".source = ../../packages/_config.nix;
      home.persist.directories = [
        ".cache/nix"
        ".cache/manix"
      ];

      # Package indexer
      imports = [inputs.index.homeModules.nix-index];
      programs = {
        nix-index.enable = lib.mkForce enable;
        nix-index-database.comma.enable = lib.mkForce enable;
      };
    };
  };
}
