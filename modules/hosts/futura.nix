# Futura - Dell Inspiron 11 3000
{
  config,
  inputs,
  lib,
  ...
}: let
  inherit (config.flake.modules) nixos homeManager;

  sharedHmModules =
    lib.attrVals [
      "firefox"
      "office"
      "libreoffice"
      "onlyoffice"
      "pdf"
      "gimp"
    ]
    homeManager;
in {
  configurations.nixos.futura = {
    system = "x86_64-linux";
    module = _: {
      imports =
        lib.attrVals [
          "navya"
          "security"
          "laptop"
          "office"
          "flatpak"
          "gnome"
        ]
        nixos
        ++ lib.attrVals [
          "common-pc"
          "common-pc-laptop"
          "common-cpu-intel"
        ]
        inputs.hardware.nixosModules;

      networking.hostId = builtins.substring 0 8 (builtins.hashString "md5" "futura");

      time.timeZone = "Asia/Kolkata";
      i18n.defaultLocale = "en_IN";

      system = {
        kernel = "lts";
        scheme = "efi";
        fs = {
          scheme = "simple";
          disk = "/dev/disk/by-id/disko-placeholder";
        };
      };

      hardware.cpu = {
        model = "intel";
        cores = 4;
      };

      # Auto-upgrade
      system.autoUpgrade = {
        enable = true;
        dates = "weekly";
        flake = "github:maydayv7/dotfiles";
      };

      # User
      users.users.navya.extraGroups = [
        "wheel"
        "networkmanager"
      ];

      home-manager.users.navya.imports =
        sharedHmModules
        ++ [
          homeManager.navya
          homeManager.gnome
        ];

      services.displayManager.autoLogin = {
        enable = true;
        user = "navya";
      };
    };
  };

  configurations.homeManager."navya@futura" = {
    module = {
      imports =
        sharedHmModules
        ++ [
          homeManager.navya
          homeManager.gnome
        ];
      home = {
        username = "navya";
        homeDirectory = "/home/navya";
      };
    };
    system = "x86_64-linux";
  };
}
