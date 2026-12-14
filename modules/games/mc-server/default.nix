## Minecraft Server Configuration ##
# ? # Run 'systemctl start minecraft-server-NAME' to start the server
# ? # Run 'echo COMMAND > /run/minecraft/NAME.stdin' to run commands
{
  config,
  inputs,
  ...
}: let
  inherit (config.flake.files) path;
in {
  flake.modules.nixos.mc-server = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit
      (lib)
      concatMap
      filter
      mkIf
      mkMerge
      mkOption
      types
      ;
    inherit (pkgs) fetchurl fetchzip linkFarm;

    cfg = config.games.mc-servers;
    dataDir = "/srv/minecraft";

    # Mods
    modData = import ./_mods.nix;
    fabricVersion = inputs.minecraft.lib.escapeVersion modData.fabric.version;
    mkMods = srv: loader: let
      mods = filter (m: !(m ? require) || (m.require == "vc-port" && srv.vc-port != null)) loader.mods;
    in
      linkFarm "mods" (map (m: {
          name = "${m.name}.jar";
          path = fetchurl {inherit (m) name url hash;};
        })
        mods);
  in {
    imports = [inputs.minecraft.nixosModules.minecraft-servers];

    options.games.mc-servers = mkOption {
      description = "List of Minecraft Servers";
      default = [];
      type = types.listOf (
        types.submodule (
          {config, ...}: {
            options = {
              name = mkOption {
                description = "Unique server name";
                type = types.str;
                default = config.type;
              };

              type = mkOption {
                description = "Server Type";
                type = types.enum [
                  "fabric"
                  "skyblock"
                ];
                default = "fabric";
              };

              memory = mkOption {
                description = "Memory (GB) allocated to server";
                type = types.int;
                default = 12;
              };

              config = mkOption {
                description = "Server Properties";
                type = types.attrs;
                default = {};
              };

              port = mkOption {
                description = "Main server TCP port";
                type = types.int;
                default = 25565;
              };

              vc-port = mkOption {
                description = "Port for Simple Voice Chat";
                type = with types; nullOr int;
                default = null;
              };
            };
          }
        )
      );
    };

    config = mkIf (cfg != []) {
      system.fs.persist.directories = [dataDir];
      disko.devices.zpool.fspool.datasets."data/minecraft" = mkIf (config.system.fs.scheme == "advanced") {
        type = "zfs_fs";
        mountpoint = "${path.data}${dataDir}";
        options = {
          atime = "off";
          mountpoint = "legacy";
          recordsize = "32K";
          "com.sun:auto-snapshot" = "true";
        };
      };

      networking.firewall = {
        allowedTCPPorts = map (srv: srv.port) cfg;
        allowedUDPPorts = concatMap (srv:
          if (srv.vc-port != null)
          then [srv.vc-port]
          else [])
        cfg;
      };

      services.minecraft-servers = {
        enable = true;
        inherit dataDir;
        eula = true;
        openFirewall = true;
        managementSystem = {
          tmux.enable = false;
          systemd-socket.enable = true;
        };

        servers = builtins.listToAttrs (
          map (srv: {
            inherit (srv) name;
            value = mkMerge [
              {
                enable = true;
                autoStart = false;
                serverProperties = srv.config // {server-port = srv.port;};
                jvmOpts = let
                  mem = toString srv.memory;
                in
                  lib.concatStringsSep " " [
                    "-Xms${mem}G"
                    "-Xmx${mem}G"
                    "-XX:+UseZGC"
                    "-XX:+AlwaysPreTouch"
                    "--add-modules=jdk.incubator.vector"
                    "--enable-native-access=ALL-UNNAMED"
                  ];
              }

              ## Fabric Server
              (mkIf (srv.type == "fabric") {
                package = pkgs.fabricServers."fabric-${fabricVersion}".override {jre_headless = pkgs.jdk25;};
                symlinks.mods = mkMods srv modData.fabric;
              })

              ## Modded Skyblock Server
              (mkIf (srv.type == "skyblock") (
                let
                  inherit (inputs.minecraft.lib) collectFilesAt;

                  # Ozone Skyblock Reborn 2 (1.21.1)
                  modpack = fetchzip {
                    name = "ozone-skyblock-reborn-2-1.8.1";
                    url = "https://mediafilez.forgecdn.net/files/9480/939/OSR2-1.8.1-Server.zip";
                    hash = "sha256-zrXQmXdRLTNLLizxvjQdj/eYNcoQFqYXcu+7bZO0aak=";
                  };
                in {
                  package = pkgs.neoforgeServers.neoforge-1_21_1.override {jre_headless = pkgs.jdk21;};
                  symlinks = collectFilesAt modpack "mods";
                  files =
                    (collectFilesAt modpack "config")
                    // (collectFilesAt modpack "kubejs")
                    // {"default-server.properties" = "${modpack}/default-server.properties";};
                }
              ))
            ];
          })
          cfg
        );
      };
    };
  };
}
