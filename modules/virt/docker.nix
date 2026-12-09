## Docker Containers ##
_: {
  flake.modules.nixos.docker = {pkgs, ...}: {
    virtualisation.docker = {
      enable = true;
      enableOnBoot = false;
      daemon.settings = {
        bip = "10.203.0.1/24";
        "default-address-pools" = [
          {
            base = "10.204.0.0/16";
            size = 24;
          }
        ];
      };
    };

    environment = {
      persist.directories = ["/var/lib/docker"];
      systemPackages = [pkgs.docker-compose];
    };

    # ? # Use '--add-host=host.docker.internal:host-gateway' to create containers
    networking = {
      firewall.trustedInterfaces = ["docker0"];
      extraHosts = "127.0.0.1 host.docker.internal";
    };
  };
}
