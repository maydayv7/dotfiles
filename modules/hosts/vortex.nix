# Vortex - Dell Inspiron 15 5000
{
  config,
  inputs,
  lib,
  ...
}: let
  inherit (config.flake.modules) nixos homeManager;

  hmModules =
    lib.attrVals [
      "secrets"
      "ssh"
      "shell-utils"
      "prompt"
      "security"
      "libvirt"
      "discord"
      "firefox"
      "brave"
      "thunderbird"
      "teams"
      "whatsapp"
      "zoom"
      "office"
      "calibre"
      "libreoffice"
      "onlyoffice"
      "pdf"
      "gimp"
      "handbrake"
      "inkscape"
      "wine"
      "gnome"
    ]
    homeManager;
in {
  configurations.nixos.vortex = {
    system = "x86_64-linux";
    module = _: {
      imports =
        lib.attrVals
        [
          "v7"
          "security"
          "laptop"
          "printer"
          "libvirt"
          "shell-utils"
          "prompt"
          "office"
          "wine"
          "gnome"
        ]
        nixos
        ++ lib.attrVals ["dell-inspiron-5509"] inputs.hardware.nixosModules;

      networking.hostId = builtins.substring 0 8 (builtins.hashString "md5" "vortex");

      time.timeZone = "Asia/Kolkata";
      i18n.defaultLocale = "en_IN";

      services.fwupd.enable = true;

      system = {
        scheme = "secure";
        fs = {
          scheme = "advanced";
          disk = "/dev/disk/by-id/disko-placeholder";
        };

        kernel = "xanmod";
        kernelModules = [
          "nvme"
          "thunderbolt"
        ];

        nix = {
          index = true;
          tools = true;
        };
      };

      hardware.cpu = {
        model = "intel";
        cores = 8;
      };

      gui = {
        display = "eDP-1";
        wallpaper = "Thread";
        fancy = true;
      };

      # User
      users.users.v7.extraGroups = [
        "wheel"
        "networkmanager"
        "lp"
        "scanner"
        "kvm"
        "libvirtd"
      ];

      home-manager.users.v7.imports = hmModules ++ [homeManager.v7];
    };
  };

  configurations.homeManager."v7@vortex" = {
    module = {
      imports = hmModules ++ [homeManager.v7];
      home = {
        username = "v7";
        homeDirectory = "/home/v7";
      };
    };
    system = "x86_64-linux";
  };
}
