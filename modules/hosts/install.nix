# Install Media
{
  configurations.nixos.install = {
    system = "x86_64-linux";
    module = {
      lib,
      pkgs,
      ...
    }: {
      imports = [../desktop/_install.nix];

      networking.hostId = builtins.substring 0 8 (builtins.hashString "md5" "install");
      system.kernel = "lts";
      fileSystems."/".fsType = "tmpfs";
      image.modules.iso = {
        image.baseName = lib.mkForce "install";
        system.switch.enable = false;
        isoImage = {
          makeBiosBootable = true;
          makeEfiBootable = true;
          makeUsbBootable = true;
        };
      };

      # Tools
      environment.systemPackages = with pkgs; [
        custom.install
        git
        efibootmgr
        gptfdisk
        nvme-cli
        gparted
      ];

      # Localization
      time.timeZone = "Asia/Kolkata";
      i18n.defaultLocale = "en_IN";

      # Default User
      security.run0.wheelNeedsPassword = false;
      users.users.nixos = {
        isNormalUser = true;
        description = "Default User";
        extraGroups = ["wheel" "networkmanager"];
        password = "nixos";
      };

      # Automatic Login
      services.displayManager.autoLogin = {
        enable = true;
        user = "nixos";
      };

      # Disabled modules
      security.nix-secrets.enable = lib.mkForce false;
      home-manager.sharedModules = lib.mkForce [];
      specialisation = lib.mkForce {};

      documentation.enable = false;
      boot.plymouth.enable = lib.mkForce false;
      fonts = {
        enableDefaultPackages = false;
        packages = [pkgs.dejavu_fonts];
      };

      # Strip firmware
      nixpkgs.overlays = [
        (_: prev: {
          linux-firmware =
            prev.runCommand "install-firmware" {
              meta.priority = prev.linux-firmware.meta.priority;
              passthru.compressFirmware = false;
            } ''
              ${lib.getExe prev.rsync} -rl --chmod=Du+w \
                --exclude=/lib/firmware/{mellanox,mrvl/prestera,netronome,liquidio,qed,bnx2x,cxgb4,vxge} \
                --exclude='/lib/firmware/myri10ge_*' \
                ${prev.compressFirmwareZstd prev.linux-firmware}/ "$out/"
            '';
        })
      ];
    };
  };
}
