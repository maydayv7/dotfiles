## SSH Configuration ##
_: {
  flake.modules = {
    nixos.sshd = {lib, ...}: {
      environment.persist.directories = ["/etc/ssh"];
      systemd.services = {
        sshd-keygen.unitConfig.RequiresMountsFor = "/etc/ssh";
        sshd.unitConfig.RequiresMountsFor = "/etc/ssh";
      };

      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = lib.mkForce "no";
          HostKeyAlgorithms = "ssh-mldsa44-ed25519";
          PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
        };

        hostKeys = [
          {
            comment = "Host SSH Key";
            type = "mldsa44-ed25519";
            path = "/etc/ssh/ssh_key";
          }
        ];
      };
    };

    homeManager.ssh = _: {
      home.persist.directories = [
        {
          directory = ".ssh";
          mode = "0700";
        }
      ];

      services.ssh-agent = {
        enable = true;
        defaultMaximumIdentityLifetime = 3600;
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings."*" = {
          ForwardAgent = false;
          AddKeysToAgent = "ask";
          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";
          ControlMaster = "no";
        };
      };
    };
  };
}
