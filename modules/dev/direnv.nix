## Directory Environments ##
{inputs, ...}: {
  flake.modules.homeManager.direnv = {
    config,
    pkgs,
    ...
  }: {
    imports = [inputs.direnv-instant.homeModules.direnv-instant];

    home.persist.directories = [".local/share/direnv"];

    programs = {
      direnv = {
        enable = true;
        nix-direnv = {
          enable = true;
          package = pkgs.nix-direnv.override {nix = config.nix.package;};
        };
      };

      direnv-instant = {
        enable = true;
        enableKittyIntegration = false;
      };
    };
  };
}
