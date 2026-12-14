## Laptop Configuration ##
_: {
  flake.modules.nixos.laptop = _: {
    services.logind.settings.Login = {
      KillUserProcesses = true;

      # Power Button
      HandlePowerKey = "poweroff";
      HandlePowerKeyLongPress = "reboot";

      # Lid
      HandleLidSwitch = "lock";
      HandleLidSwitchDocked = "ignore";
    };

    # Touchpad
    services.libinput = {
      enable = true;
      touchpad = {
        tapping = true;
        tappingDragLock = true;
        middleEmulation = true;
        naturalScrolling = false;
        disableWhileTyping = true;
        scrollMethod = "twofinger";
        accelSpeed = "0.7";
      };
    };

    # Battery
    powerManagement = {
      enable = true;
      powertop.enable = true;
    };
  };
}
