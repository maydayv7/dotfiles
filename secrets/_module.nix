## Secrets Management ##
{
  config,
  inputs,
  ...
}: let
  inherit (config.flake.files) path;

  recipients = lib: name: let
    file = path.keys + "/${name}.age.pub";
  in
    lib.optional (builtins.pathExists file) (lib.fileContents file);

  common = lib: name: {
    enable = true;
    storage = ./.;
    storagePath = "${path.system}/secrets";
    defaultRecipients = recipients lib name;
  };
in {
  flake.modules = {
    # Host Secrets
    nixos.secrets = {
      config,
      lib,
      ...
    }: let
      host = config.networking.hostName;
      advanced = (config.system.fs.scheme or null) == "advanced";
      accounts = ["root"] ++ builtins.attrNames config.home-manager.users;
      password = user: "hosts/${host}/passwords/${user}";
      cfg = config.security.nix-secrets;
    in {
      imports = [inputs.secrets.nixosModules.default];

      config = lib.mkMerge [
        {
          security.nix-secrets =
            common lib host
            // {
              identityPaths = ["${lib.optionalString advanced path.persist}/var/lib/nix-secrets/identities.txt"];
            };
        }
        (lib.mkIf cfg.enable {
          environment.persist.directories = ["/var/lib/nix-secrets"];
          security.nix-secrets.secrets = lib.genAttrs (map password accounts) (_: {neededForUsers = true;});

          users.users = lib.genAttrs accounts (user: {
            hashedPasswordFile = cfg.secrets.${password user}.path;
          });
        })
      ];
    };

    # Per-User Secrets
    homeManager.secrets = {
      config,
      lib,
      ...
    }: {
      imports = [inputs.secrets.homeManagerModules.default];

      home.persist.directories = [
        {
          directory = ".config/nix-secrets";
          mode = "0700";
        }
      ];

      security.nix-secrets = common lib config.home.username // {defaultGroup = "users";};

      # First login
      systemd.user.services.nix-secrets-activate.Unit.ConditionPathExists = "${config.xdg.configHome}/nix-secrets/identities.txt";
    };
  };
}
