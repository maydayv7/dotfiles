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

  home = _: {
    home.persist.directories = [".config/rog"];
    programs.umbriel.settings.keybinds = let
      run = command: {
        action = "spawn asusctl ${command} -n";
        allow_when_locked = true;
        repeat = false;
      };
    in {
      XF86Launch3 = run "aura";
      XF86Launch4 = run "profile";
    };
  };
}
