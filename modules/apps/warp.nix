## Cloudflare WARP ##
{
  flake.modules.nixos.warp = {config, ...}: {
    services.cloudflare-warp = {
      enable = true;
      openFirewall = true;
    };

    environment.persist.directories = [config.services.cloudflare-warp.rootDir];
    home-manager.sharedModules = [
      {
        home.persist.directories = [
          ".local/share/warp"
          ".local/share/cloudflare-warp-gui"
        ];
      }
    ];
  };
}
