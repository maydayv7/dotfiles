## Network & USB Capture ##
{
  flake.modules.nixos.wireshark = {pkgs, ...}: {
    programs.wireshark = {
      enable = true;
      package = pkgs.wireshark;
      dumpcap.enable = true;
      usbmon.enable = true;
    };

    home-manager.sharedModules = [
      {home.persist.directories = [".config/wireshark"];}
    ];
  };
}
