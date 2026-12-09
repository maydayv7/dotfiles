## GPU Configuration ##
_: {
  flake.modules.nixos.gpu = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.hardware.gpu;
    mode = config.hardware.cpu.mode != "powersave";
    gamemode = config.programs.gamemode.enable;
  in {
    options.hardware.gpu = {
      enable = lib.mkEnableOption "Discrete GPU Support";
      model = lib.mkOption {
        description = "Discrete GPU Model";
        type = lib.types.nullOr (lib.types.enum ["nvidia"]);
        default = null;
      };
    };

    config = lib.mkMerge [
      (lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = cfg.model != null;
            message = "GPU model must be set when GPU is enabled";
          }
        ];
      })

      (lib.mkIf (cfg.enable && cfg.model == "nvidia") (
        let
          hybrid = with config.hardware.nvidia.prime; (amdgpuBusId != "" || intelBusId != "");
        in {
          services.xserver.videoDrivers = lib.mkForce ["nvidia"];
          services.udev.extraRules = lib.mkIf hybrid ''
            SUBSYSTEM=="drm", ENV{DEVTYPE}=="drm_minor", KERNEL=="card[0-9]*", DRIVERS=="nvidia", SYMLINK+="dri/nvidia-dgpu"
            SUBSYSTEM=="drm", ENV{DEVTYPE}=="drm_minor", KERNEL=="card[0-9]*", DRIVERS=="amdgpu|i915|xe", SYMLINK+="dri/integrated-gpu"
          '';

          environment = {
            systemPackages = [pkgs.btop-cuda];
            sessionVariables = {
              "__GLX_VENDOR_LIBRARY_NAME" = lib.mkIf mode "nvidia";
              "GAMEMODERUNEXEC" = lib.mkIf (hybrid && gamemode && !mode) "nvidia-offload";
            };
          };

          boot = {
            blacklistedKernelModules = ["nouveau"];
            kernelModules = [
              "nvidia"
              "nvidia_drm"
              "nvidia_modeset"
              "nvidia_uvm"
            ];
            kernelParams = ["nvidia-drm.fbdev=1"];
            extraModprobeConfig = ''
              # PAT Support
              options nvidia NVreg_UsePageAttributeTable=1

              # DDC/CI Support
              options nvidia NVreg_RegistryDwords=RMUseSwI2c=0x01;RMI2cSpeed=100
            '';
          };

          # Wayland Support
          hardware.nvidia = {
            modesetting.enable = lib.mkForce true;
            nvidiaSettings = lib.mkForce true;
            dynamicBoost.enable = true;
            powerManagement.enable = true;
            prime = lib.mkIf hybrid {
              sync.enable = lib.mkForce mode;
              offload = {
                enable = lib.mkForce (!mode);
                enableOffloadCmd = lib.mkForce (!mode);
              };
            };
          };
        }
      ))

      (lib.mkIf (!cfg.enable && cfg.model == "nvidia") {
        boot.blacklistedKernelModules = [
          "nvidia"
          "nvidia_drm"
          "nvidia_modeset"
          "nvidia_uvm"
        ];
      })
    ];
  };
}
