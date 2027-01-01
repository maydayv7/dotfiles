## Mobile Devices ##
{
  flake.modules = {
    nixos.mobile = {
      users.groups.adbusers = {};
      services.usbmuxd.enable = true;
    };

    homeManager.mobile = {pkgs, ...}: {
      home.packages = with pkgs; [
        android-tools
        scrcpy
        ifuse
        libimobiledevice
      ];
    };
  };
}
