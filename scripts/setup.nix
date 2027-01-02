{
  lib,
  pkgs,
  files,
  ...
}: let
  inherit (files) path scripts;
in
  pkgs.writeShellApplication {
    name = "os-setup";
    meta = {
      mainProgram = "os-setup";
      description = "Sets up system after install";
      homepage = path.repo;
      license = lib.licenses.gpl3Only;
      maintainers = ["maydayv7"];
    };

    runtimeInputs = with pkgs; [
      age
      coreutils
      diffutils
      openssh
      systemd
    ];

    text = ''
      ${scripts.commands}

      [[ "$EUID" != 0 ]] || error "Run 'os-setup' as your login user"
      user=$(id -un)

      repo=${path.system}
      if [[ ! -f "$repo/flake.nix" ]]; then
        run0 ${pkgs.bash}/bin/bash -ec '
          [[ -f "$1/flake.nix" ]] && exit 0
          umask 007
          ${pkgs.coreutils}/bin/install -d -o root -g keys -m 2770 "$1"
          ${lib.getExe pkgs.git} clone --recurse-submodules --config core.sharedRepository=group ${path.repo} "$1"
          ${lib.getExe pkgs.git} -C "$1" config --local core.fileMode false
        ' setup "$repo"
      fi

      age_pub=
      ssh_pub=
      confirm "Do you want to import your age identity?" && age_pub="$repo/secrets/keys/$user.age.pub"
      confirm "Do you want to import your SSH key?" && ssh_pub="$repo/secrets/keys/$user.ssh.pub"
      [[ -n "$age_pub" || -n "$ssh_pub" ]] || exit 0
      for file in "$age_pub" "$ssh_pub"; do
        [[ -z "$file" || -r "$file" ]] || error "Cannot read public key '$file'"
      done

      read -rp "Path to personal keys for $user: " keys
      [[ -d "$keys" ]] || error "Expected a key directory"
      key=id_mldsa44_ed25519
      if [[ -n "$age_pub" ]]; then
        recipient=$(age-keygen -y "$keys/identities.txt")
        [[ "$recipient" == age1pq* && "$recipient" == "$(<"$age_pub")" ]] || error "Wrong age identity"
      fi
      if [[ -n "$ssh_pub" ]]; then
        sshPublic=$(ssh-keygen -y -f "$keys/$key" | cut -d ' ' -f 1,2)
        [[ "$sshPublic" == ssh-mldsa44-ed25519\ * && "$sshPublic" == "$(cut -d ' ' -f 1,2 "$ssh_pub")" ]] ||
          error "SSH public key does not match"
      fi

      umask 077
      copy_key() {
        if [[ -e "$2" || -L "$2" ]]; then
          if [[ -L "$2" ]] || ! cmp -s "$1" "$2"; then
            error "Refusing to replace $2"
          fi
          chmod "$3" "$2"
        else
          install -m "$3" "$1" "$2"
        fi
      }
      if [[ -n "$ssh_pub" ]]; then
        install -dm0700 "$HOME/.ssh"
        copy_key "$keys/$key" "$HOME/.ssh/$key" 0600
        copy_key "$ssh_pub" "$HOME/.ssh/$key.pub" 0644
      fi
      if [[ -n "$age_pub" ]]; then
        identity="''${XDG_CONFIG_HOME:-$HOME/.config}/nix-secrets"
        install -dm0700 "$identity"
        copy_key "$keys/identities.txt" "$identity/identities.txt" 0600
        systemctl --user restart nix-secrets-activate.service
      fi
    '';
  }
