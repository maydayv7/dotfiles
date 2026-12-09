_: {
  nixos = {
    config,
    lib,
    ...
  }: let
    perf = config.hardware.cpu.mode == "performance";
  in {
    # ! # https://gitlab.freedesktop.org/drm/amd/-/issues/3388
    hardware.amdgpu.dcDebugMask.disablePsr = perf;

    boot = {
      plymouth.extraConfig = "DeviceScale=2";
      kernelParams =
        [
          "amdgpu.abmlevel=0"
          "pcie_aspm.policy=powersupersave"
        ]
        ++ lib.optional perf "usbcore.autosuspend=-1";
    };

    environment.etc."xdg/uwsm/env-hyprland" = lib.mkIf (config.hardware.gpu.enable && perf) {
      text = "export AQ_DRM_DEVICES=/dev/dri/nvidia-dgpu:/dev/dri/integrated-gpu";
    };

    services = {
      fwupd.enable = true;
      kmscon.config.font-size = lib.mkForce 24;

      # Remap Keys
      udev.extraHwdb = ''
        evdev:name:ASUSTek Computer Inc. N-KEY Device:*
          KEYBOARD_KEY_ff31007c=f20 # Mic mute -> F20
          KEYBOARD_KEY_7003f=sysrq  # F6 -> Print Screen
      '';

      # ASUS Software
      asusd = {
        enable = true;
        asusdConfig.text = builtins.readFile ./asusd.ron;
        auraConfigs."19b6".text = builtins.readFile ./aura.ron;
        fanCurvesConfig.text = builtins.readFile ./fan_curves.ron;
      };
    };
  };

  home = {lib, ...}: {
    home.persist.directories = [".config/rog"];

    # Keybinds
    wayland.windowManager.hyprland.settings.bind = let
      inline = lib.generators.mkLuaInline;
      locked = {locked = true;};
    in [
      {_args = ["XF86Launch3" (inline ''hl.dsp.exec_cmd("asusctl aura -n")'') locked];}
      {_args = ["XF86Launch4" (inline ''hl.dsp.exec_cmd("asusctl profile -n")'') locked];}
    ];
  };
}
