{pkgs ? import ../packages, ...}:
with pkgs;
  mkShell {
    name = "devShell";
    packages = [
      nixFlakes
      manix
      deadnix
      statix

      git
      openssh
      age
      secrets

      jq
      figlet
      fastfetch
    ];

    shellHook = ''
      echo -e "\e[36m## Default Developer Shell ##"
      echo -e "\e[34m   Version: $(nix --version)"
    '';
  }
