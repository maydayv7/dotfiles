## Development
_: {
  nixos = {pkgs, ...}: {
    # VPN Tunnel
    services.tailscale = {
      enable = true;
      openFirewall = true;
      #authKeyFile = config.sops.secrets."tailscale.secret".path;
    };

    environment = {
      persist.directories = ["/var/lib/tailscale"];

      # Tools
      systemPackages = with pkgs; [
        gcc
        mongodb-compass
        openfortivpn

        # Node
        nodejs
        npm-check-updates
        pnpm
      ];
    };

    networking.firewall = {
      allowedUDPPorts = [7777];
      allowedTCPPorts = [7777];
    };
  };

  home = _: {
    home = {
      persist.directories = [
        ".mongodb"
        ".npm"
        ".config/MongoDB Compass"
      ];

      # NPM
      sessionPath = ["$HOME/.npm/packages/bin"];
      sessionVariables = {
        NPM_CONFIG_USERCONFIG = "$HOME/.npm/npmrc";
        NPM_CONFIG_PREFIX = "$HOME/.npm/packages";
        NPM_CONFIG_CACHE = "$HOME/.npm/cache";
      };
    };
  };
}
