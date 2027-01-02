{
  lib,
  pkgs,
  files,
  ...
}:
with files.path; let
  inherit (lib) licenses recursiveUpdate;
in
  recursiveUpdate
  {
    meta = {
      mainProgram = "os-install";
      description = "System Install Script";
      homepage = repo;
      license = licenses.gpl3Only;
      maintainers = ["maydayv7"];
    };
  }
  (
    pkgs.writeShellApplication {
      name = "os-install";
      runtimeInputs = with pkgs; [
        age
        coreutils
        disko.disko
        git
        jq
        netcat
        nixFlakes
        nixos-install-tools
        openssh
        util-linux
        zfs
      ];

      text = ''
        set -euo pipefail
        ${files.scripts.commands}

        TRIES=5
        CLEAN_TARGET=false

        cleanup() {
          rm -rf -- "$stage"
          if [ "$CLEAN_TARGET" = true ]; then
            umount -R /mnt 2>/dev/null || true
            if [[ "$scheme" == advanced ]]; then
              zpool export fspool 2>/dev/null || true
            fi
            CLEAN_TARGET=false
          fi
        }

        install_system() {
          local attempt=0
          while [ "$attempt" -lt "$TRIES" ]; do
            attempt=$((attempt + 1))
            if nixos-install --no-root-passwd --root /mnt --flake "$URL#$HOST"; then
              return 0
            fi
            newline
            info "Couldn't finish installation (attempt $attempt/$TRIES)"
          done
          return 1
        }

        if [ "$EUID" -ne 0 ]; then
          error "This Command must be Executed as 'root'"
        fi
        internet

        stage=$(mktemp -d /run/os-install.XXXXXXXX)
        trap cleanup EXIT

        # Target device and repo
        read -rp "Enter Name of Device to Install: " HOST
        [[ "$HOST" =~ ^[a-zA-Z0-9_-]+$ ]] || error "Invalid device name"

        read -rp "Enter Path to Repository (path/URL): " URL
        if [ -z "$URL" ]; then
          URL=${flake}
        fi

        URL=$(nix flake prefetch --json "$URL" | jq -er '.storePath')
        target="$URL#nixosConfigurations.$HOST.config"

        # Target disk
        echo "Resolving target disk for '$HOST'..."
        if ! DISK=$(nix eval --raw "$target.disko.devices.disk" --apply \
          'disks: assert builtins.attrNames disks == ["main"]; disks.main.device'); then
          error "Expected a whole-disk Disko layout for '$HOST'"
        fi
        if [ ! -b "$DISK" ]; then
          error "'$DISK' is not a valid block device" "Set 'system.fs.disk' for '$HOST' to this device's disk"
        fi
        if [ "$(lsblk --nodeps --noheadings --output TYPE "$DISK" | tr -d '[:space:]')" != "disk" ]; then
          error "'$DISK' is not a whole-disk block device"
        fi

        mountpoint -q /mnt && error "Unmount /mnt before installing"

        # Stage host keys in RAM
        nix eval --raw "$target.system.build.toplevel.drvPath" >/dev/null
        storage=$(nix eval --raw "$target.security.nix-secrets.storage")
        scheme=$(nix eval --raw "$target.system.fs.scheme")
        ssh=$(nix eval --json "$target.services.openssh.enable")

        read -rp "Path to host keys: " keys
        [[ -n "$keys" ]] || error "Missing host keys"
        install -m 0600 "$keys/identities.txt" "$stage/identities.txt"
        recipient=$(age-keygen -y "$stage/identities.txt")
        [[ "$recipient" == age1pq* && "$recipient" == "$(<"$storage/keys/$HOST.age.pub")" ]] ||
          error "Wrong identity for $HOST"
        for secret in "$storage/hosts/$HOST/passwords/"*.enc; do
          age -d -i "$stage/identities.txt" "$secret" >/dev/null
        done

        if [[ "$ssh" == true ]]; then
          install -m 0600 "$keys/ssh_key" "$stage/ssh_key"
          ssh-keygen -y -P "" -f "$stage/ssh_key" > "$stage/ssh_key.pub"
          [[ $(<"$stage/ssh_key.pub") == ssh-mldsa44-ed25519\ * ]] || error "Expected a hybrid SSH host key"
        fi

        # Destructive wipe
        lsblk --nodeps --output NAME,PATH,SIZE,MODEL,SERIAL "$DISK"
        warn "ALL DATA on '$DISK' will be PERMANENTLY ERASED"
        read -rp "Type the Disk path to confirm: " CONFIRM
        if [ "$CONFIRM" != "$DISK" ]; then
          error "Confirmation did not match '$DISK', aborting"
        fi

        CLEAN_TARGET=true
        echo "Partitioning and formatting '$DISK'..."
        disko --mode destroy,format,mount --flake "$URL#$HOST"
        mountpoint -q /mnt || error "Target root is not mounted"
        newline

        # Install
        root=/mnt
        if [[ "$scheme" == advanced ]]; then
          root="/mnt${persist}"
          mountpoint -q "$root" || error "Persistent state is not mounted"
        fi
        install -dm0700 "$root/var/lib/nix-secrets"
        install -Dm0600 "$stage/identities.txt" "$root/var/lib/nix-secrets/identities.txt"
        if [[ "$ssh" == true ]]; then
          install -Dm0600 "$stage/ssh_key" "$root/etc/ssh/ssh_key"
          install -Dm0644 "$stage/ssh_key.pub" "$root/etc/ssh/ssh_key.pub"
        fi
        newline

        echo "Installing System '$HOST' from '$URL' onto '$DISK'..."
        newline
        until install_system; do
          confirm "Installation failed after $TRIES attempts. Try again?" || error "Installation cancelled"
          newline
          info "Retrying installation..."
        done
        newline

        cleanup
        info "Run 'os-setup' after rebooting to finish the install."
        restart
      '';
    }
  )
