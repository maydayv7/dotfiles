# Valkyrie - ASUS ROG Zephyrus G14 (GA402XV)
{
  config,
  inputs,
  ...
} @ args: let
  inherit (config.flake.modules) nixos homeManager;
  inherit (config) util;

  nixosModules = [
    "v7"
    "doc"
    "kmscon"
    "prompt"
    "mobile"
    "printer"
    "docker"
    "ld"
    "appimage"
    "mc-server"
    #"roblox"
    #"vfio"
  ];

  hmModules = [
    "v7-notes"
    "secrets"
    "firefox"
    "brave"
    "thunderbird"
    "libreoffice"
    "onlyoffice"
    "pdf"
    "calibre"
    "gimp"
    "handbrake"
    "inkscape"
    "media"
    "mpv"
    "audio"
    "easyeffects"
    "gearlever"
    "freefilesync"
    "pitivi"
    "stream"
    "discord"
    "slack"
    "teams"
    "whatsapp"
    "zoom"
    "spotify"
    "vscode"
    "zed"
    "codex"
    "antigravity"
    "minecraft"
    "osu"
  ];

  mixedModules = [
    "auth"
    "crypt"
    "security"
    "laptop"
    "mouse"
    "shell-utils"
    "git"
    "network"
    "syncthing"
    "warp"
    "office"
    "obs-studio"
    "games"
    "latex"
    "claude"
    #"flatpak"
    #"wine"
    #"libvirt"
    "hyprland"
  ];

  hmImports =
    util.map.array hmModules homeManager
    ++ util.map.array mixedModules homeManager;

  disk = import ./_disk/dualboot.nix args;
  asus = import ./_asus {};
  dev = import ./_dev.nix {};
  #vm = import ./_vm args;
in {
  configurations.nixos.valkyrie = {
    system = "x86_64-linux";
    module = {
      imports =
        util.map.array nixosModules nixos
        ++ util.map.array mixedModules nixos
        ++ [
          disk.nixos
          (asus.nixos or {})
          (dev.nixos or {})
          #vm.nixos
        ]
        ++ util.map.array [
          "common-cpu-amd-pstate"
          "common-gpu-amd"
          "common-pc-laptop"
          "common-pc-ssd"
        ]
        inputs.hardware.nixosModules;

      networking.hostId = builtins.substring 0 8 (builtins.hashString "md5" "valkyrie");

      # Localization
      time.timeZone = "Asia/Kolkata";
      i18n.defaultLocale = "en_IN";

      system = {
        scheme = "secure";

        # Kernel
        kernel = "nyx_cachyos-lto-znver4";
        kernelModules = [
          "nvme"
          "thunderbolt"
          "asus-armoury"
        ];

        # Nix Tools
        nix = {
          index = true;
          tools = true;
        };
      };

      # Hardware
      hardware = {
        cpu = {
          model = "amd";
          cores = 8;
          mode = "performance";
        };

        gpu = {
          enable = true;
          model = "nvidia";
        };
        nvidia = {
          open = true;
          prime = {
            amdgpuBusId = "PCI:101:0:0";
            nvidiaBusId = "PCI:1:0:0";
          };
        };
      };

      # GUI
      gui = {
        display = "eDP-1";
        wallpaper = "Quasar";
        fancy = true;
      };

      # Minecraft Server
      games.mc-servers = [
        {
          type = "fabric";
          memory = 16;
          port = 25565;
          vc-port = 24454;
          config = {
            gamemode = "survival";
            difficulty = "normal";
            online-mode = false;
            server-ip = "0.0.0.0";
            spawn-protection = 0;
            motd = "My World";
          };
        }
      ];

      # Virtualisation
      # virt.vfio = {
      #   setup = true;
      #   passthrough = [
      #     "10de:28e0" # Graphics
      #     "10de:22be" # Audio
      #   ];
      #   isolate = "2-4,10-12";
      #   hugepages = 16;
      # };

      # User
      users.users.v7.extraGroups = [
        "wheel"
        "keys"
        "adbusers"
        "docker"
        "networkmanager"
        "wireshark"
        "i2c"
        "input"
        "video"
        "lp"
        "scanner"
        "systemd-journal"
        "gamemode"
        "minecraft"
        "kvm"
        #"libvirtd"
      ];

      home-manager.users.v7.imports =
        hmImports
        ++ [
          homeManager.v7
          (asus.home or {})
          (dev.home or {})
        ];
    };
  };

  configurations.homeManager."v7@valkyrie" = {
    module = {
      imports = hmImports ++ [homeManager.v7];
      home = {
        username = "v7";
        homeDirectory = "/home/v7";
      };
    };
    system = "x86_64-linux";
  };
}
