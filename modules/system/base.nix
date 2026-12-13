## Base Configuration ##
{
  config,
  inputs,
  ...
}: let
  inherit (config.flake) files modules;
in {
  flake.modules = {
    nixos.base-cli = {
      config,
      lib,
      pkgs,
      ...
    }: {
      system.stateVersion = lib.mkDefault lib.trivial.release;

      imports = [
        inputs.impermanence.nixosModule
        (lib.mkAliasOptionModule ["environment" "persist"] ["environment" "persistence" files.path.persist])
      ];

      # Privilege Escalation
      security = {
        sudo.enable = false;
        run0 = {
          enable = true;
          sudo-shim.enable = true;
        };
      };
      system.tools.nixos-rebuild.enableRun0Elevation = true;

      environment = {
        persist.enable = lib.mkDefault false;

        sessionVariables."LC_ALL" = with config.i18n;
          defaultLocale + lib.optionalString (!lib.hasInfix "." defaultLocale) ".${defaultCharset}";

        # Essential Utilities
        systemPackages = with pkgs; [
          custom.os
          curl
          file
          killall
          man-pages
          mkpasswd
          net-tools
          rsync
          unrar
          unzip
          wget
        ];
      };
    };

    nixos.base = {
      config,
      options,
      pkgs,
      lib,
      ...
    }: let
      cfg = config.system;
      nyxKernels = lib.mapAttrs' (name: packages:
        lib.nameValuePair "nyx_${lib.removePrefix "linuxPackages_" name}" packages)
      (lib.filterAttrs (name: _: lib.hasPrefix "linuxPackages_" name) pkgs.nyxpkgs);
    in {
      imports = [modules.nixos.base-cli];

      options.system = {
        kernel = lib.mkOption {
          description = "Linux Kernel Variant to be used";
          default = "lts";
          type = lib.types.enum (
            ["lts"]
            ++ builtins.attrNames nyxKernels
            ++ (map (name: lib.removePrefix "linux_" name)
              (builtins.attrNames pkgs.linuxKernel.kernels))
          );
        };

        kernelModules = lib.mkOption {
          description = "Linux Kernel Modules to load";
          type = with lib.types; listOf str;
          default = [];
        };
      };

      config = {
        # Kernel Configuration
        boot = {
          kernelPackages =
            if cfg.kernel == "lts"
            then options.boot.kernelPackages.default
            else nyxKernels.${cfg.kernel} or pkgs.linuxKernel.packages."linux_${cfg.kernel}";

          zfs.package = lib.mkIf (lib.hasPrefix "nyx_cachyos" cfg.kernel) pkgs.nyxpkgs.zfs_cachyos;

          initrd.availableKernelModules = lib.optionals (cfg.kernelModules != []) (
            cfg.kernelModules
            ++ [
              "ahci"
              "sd_mod"
              "usbhid"
              "usb_storage"
              "xhci_pci"
            ]
          );
        };

        environment = {
          etc."specialisation" =
            lib.mkIf (lib.hasPrefix "special." cfg.nixos.label)
            {text = lib.removePrefix "special." cfg.nixos.label;};

          # Essential Utilities
          systemPackages = with pkgs; [
            cryptsetup
            inxi
            ntfsprogs
            parted
            pciutils
            sdparm
            smartmontools
            usbutils
            alsa-utils
          ];
        };

        # Console
        console = {
          earlySetup = true;
          packages = [pkgs.terminus_font];
          font = "${pkgs.terminus_font}/share/consolefonts/ter-132n.psf.gz";
        };

        # Drivers
        security.rtkit.enable = true;
        hardware = {
          graphics.enable = true;
          enableRedistributableFirmware = true;
        };

        services.pulseaudio.enable = lib.mkForce false;
        services.pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
        };

        # Wireless
        networking = {
          networkmanager.enable = true;
          firewall.enable = true;
        };
        systemd.network.wait-online.enable = false;

        hardware.bluetooth = {
          enable = true;
          powerOnBoot = true;
          settings.General.Experimental = true;
        };

        # Memory
        systemd.oomd.enable = false;
        services.earlyoom = {
          enable = true;
          enableNotifications = true;
          freeMemThreshold = 5;
          freeSwapThreshold = 15;
        };

        environment.persist.directories = [
          "/etc/NetworkManager"
          "/var/lib/alsa"
          "/var/lib/bluetooth"
        ];

        # Recovery Account
        specialisation.recovery.configuration = {
          home-manager.verbose = true;

          users.extraUsers.recovery = {
            name = "recovery";
            description = "Recovery Account";
            isNormalUser = true;
            uid = 1100;
            group = "users";
            extraGroups = ["wheel"];
            useDefaultShell = true;
            initialHashedPassword = lib.mkDefault (lib.fileContents ../../secrets/passwords/default);
          };

          security.polkit.extraConfig = ''
            polkit.addRule(function(action, subject) {
              if (action.id == "org.freedesktop.systemd1.manage-units" && subject.user == "recovery") {
                return polkit.Result.YES;
              }
            });
          '';
        };
      };
    };

    homeManager.base = {lib, ...}: {
      home.stateVersion = lib.mkDefault lib.trivial.release;
    };
  };
}
