{
  lib,
  inputs,
  pkgs,
  files,
  ...
}:
with files; let
  inherit (inputs) self;

  list = attrs: builtins.foldl' (x: y: x + y + " ") "" (builtins.attrNames attrs);
  devShells = list self.devShells."${pkgs.stdenv.system}";
  nixosConfigurations = list self.nixosConfigurations;

  # Usage Description
  usage = {
    script = ''
      # Legend #
        xxx - Command
        [ ] - Optional                  - Description
        ' ' - Variable

      # Usage #
        apply [ --'option' ]            - Applies device and user config
        cache 'command'                 - Pushes binary output to Cachix
        check [ --trace ]               - Checks system configuration [ Displays error trace ]
        clean [ --all ]                 - Cleans and optimises Nix Store [ including 'nix-direnv' ]
        explore                         - Opens interactive shell to explore syntax and config
        iso 'variant' [ --burn 'path' ] - Builds image for specified device [ Burns '.iso' to USB ]
        list [ 'pattern' ]              - Lists all installed packages [ Returns matches ]
        locate 'package'                - Locates installed package
        run [ 'path' ] 'command'        - Runs specified command [ from 'path' ] (Wraps 'nix run')
        search 'term' [ 'source' ]      - Searches for packages [ providing 'term' ] or config options
        secret 'choice' [ 'name' ]      - Manages configuration secrets
        setup                           - Sets up system after install
        shell [ 'name' ]                - Opens desired Nix Developer Shell
        update [ 'repo' / --'option' ]  - Manages system package updates
    '';

    apply = ''
      # Usage #
        'specialisation'             - Activates specified system specialisation
        --activate [ home ]          - Activates current [ home ] config
        --boot                       - Applies config on boot
        --rollback [ 'generation' ]  - Reverts to last [ or specified ] build
        --test                       - Tests config build
    '';

    search = ''
      # Usage #
        cmd.'command'              - Searches for package providing 'command'
        pkgs.'package' [ 'repo' ]  - Searches for 'package' [ In Repository ]
        'term'                     - Searches for packages and config option (matching 'term')
    '';

    secret = ''
      # Usage #
        create 'name'  - Creates a declared secret
        edit 'name'    - Edits an existing secret
        list           - Lists encrypted files
        show 'name'    - Prints the selected secret
        update 'name'  - Re-encrypts a secret
        All commands may be followed with [ 'identity file' ]
    '';

    update = ''
      # Usage #
        --pkgs               - Automatically updates custom packages
        --commit             - Updates 'inputs' and commits changes
        'repo' [ 'source' ]  - Updates 'repo' input [ To specified 'source' ]
    '';
  };
in
  lib.recursiveUpdate
  {
    meta = {
      mainProgram = "os";
      description = "System Management Script";
      homepage = path.repo;
      license = lib.licenses.gpl3Only;
      maintainers = ["maydayv7"];
    };
  }
  (
    pkgs.writeShellApplication {
      name = "os";
      runtimeInputs = with pkgs; [
        coreutils
        gnugrep
        gnused
        git
        age
        diffutils
        findutils
        secrets
        openssh
        systemd

        nixFlakes
        cachix
        manix
        nh
        nix-output-monitor
      ];

      text = ''
        set +eu
        export NH_ELEVATION_STRATEGY=run0
        ${scripts.commands}

        installed() { nix-store -q -R /run/current-system | sed -n -e 's/\/nix\/store\/[0-9a-z]\{32\}-//p' | sort | uniq; }

        missing() {
          if nix search nixpkgs#"$1" &>/dev/null; then
            error "Package '$1' is not installed"
          else
            error "$2"
          fi
        }

        if [[ -n $IN_NIX_SHELL ]]; then
          warn "You are in a Nix Developer Shell" "This script may not work here properly\n"
        fi

        case $1 in
        "") error "Expected an option" "${usage.script}" ;;
        help | --help | -h) echo -e "## Tool for NixOS System Management ##\n${usage.script}" ;;
        "apply")
          case $2 in
          help | --help | -h) echo "${usage.apply}" ;;
          "")
            echo "Applying Configuration..."
            nh os switch ${path.system}
            ;;
          "--activate")
            case $3 in
            "")
              SPEC=$(cat /etc/specialisation 2>/dev/null || true)
              if [ -z "$SPEC" ]; then
                echo "Activating Configuration..."
                run0 /nix/var/nix/profiles/system/bin/switch-to-configuration switch
              else
                echo "Activating Configuration ($SPEC)..."
                run0 /nix/var/nix/profiles/system/specialisation/"$SPEC"/bin/switch-to-configuration switch
              fi
              ;;
            "home")
              echo "Applying Home Configuration..."
              run0 systemctl restart "home-manager-$USER"
              ;;
            *) error "Unknown option '$3'" ;;
            esac
            ;;
          "--boot")
            echo "Applying Configuration..."
            if nh os boot ${path.system}; then
              restart
            else
              error "Couldn't build generation successfully"
            fi
            ;;
          "--test")
            echo "Testing Configuration..."
            nh os test ${path.system}
            ;;
          "--rollback")
            case $3 in
            "")
              echo "Applying Rollback..."
              nixos-rebuild switch --rollback --elevate=run0
              ;;
            "list")
              echo "# System Generations #"
              nixos-rebuild list-generations
              ;;
            *)
              echo "Rolling Back to Generation '$3'..."
              run0 nix-env --switch-generation "$3" -p "/nix/var/nix/profiles/system" && os apply --activate
              ;;
            esac
            ;;
          *)
            SPECIALISATIONS=$(ls -1 /nix/var/nix/profiles/system/specialisation)
            if grep -wq "$2" <<<"$SPECIALISATIONS" &>/dev/null; then
              echo "Applying Configuration ($2)..."
              nh os switch ${path.system} -s "$2"
            else
              error "Unknown option '$2'\n${usage.apply}" "# Available Specialisations #\n$SPECIALISATIONS"
            fi
            ;;
          esac
          ;;
        "cache")
          if [ -z "$2" ]; then
            error "Expected a build command"
          else
            echo "Executing command '" "''${@:2}" "'..."
            token="''${XDG_DATA_HOME:-$HOME/.local/share}/nix-secrets/secrets/users/$(id -un)/cachix-token"
            [[ -s "$token" ]] || error "Missing Cachix token"
            export CACHIX_AUTH_TOKEN
            CACHIX_AUTH_TOKEN=$(<"$token") || exit 1
            cachix watch-exec ${path.cache} "''${@:2}"
          fi
          ;;
        "check")
          echo "Formatting Code..."
          (cd ${path.system} && nix fmt) || exit $?
          case $2 in
          "") nix flake check ${path.system} --keep-going ;;
          "--trace") nix flake check ${path.system} --keep-going --show-trace ;;
          *) nix flake check "$2" --keep-going ;;
          esac
          ;;
        "clean")
          if [ "$EUID" -ne 0 ] && [ "$2" != "--all" ]; then
            echo "Running Garbage Collection..."
            nh clean user --no-direnv --optimise || exit $?
            warn "Run as 'root' to clean system generations"
          elif [ "$2" == "--all" ]; then
            echo "Running Garbage Collection..."
            nh clean all --optimise
          else
            echo "Running Garbage Collection..."
            nh clean all --no-direnv --optimise
          fi
          ;;
        "explore")
          case $2 in
          "") nix repl --arg host true --arg path ${path.system} --file ${repl} ;;
          *) nix repl --arg path "$(readlink -f "$2" | sed 's|/flake.nix||')" --file ${repl} ;;
          esac
          ;;
        "iso")
          [[ -n "$2" ]] || error "Expected a device name"
          [[ " ${nixosConfigurations}" == *" $2 "* ]] || error "Unknown device '$2'" "# Available devices #\n ${nixosConfigurations}"
          case $3 in
          "") ;;
          "--burn") [[ -n "$4" ]] || error "Expected 'path' to USB" ;;
          *) error "Unknown option '$3'" ;;
          esac

          echo "Building '$2' Image..."
          output=$(nom build --print-out-paths "${path.system}#nixosConfigurations.$2.config.system.build.images.iso") || exit $?
          if [[ "$3" == "--burn" ]]; then
            [[ -n "$output" && -d "$output/iso" ]] || error "Build did not return an ISO output directory"
            shopt -s nullglob
            images=("$output"/iso/*.iso)
            [[ ''${#images[@]} -eq 1 && -f "''${images[0]}" ]] || error "Expected exactly one ISO in '$output/iso'"
            run0 dd if="''${images[0]}" of="$4" status=progress bs=1M conv=fsync
          else
            echo "The '--burn' option can be used to flash the image to a USB"
          fi
          ;;
        "list")
          case $2 in
          "") installed ;;
          *)
            find=$(installed | grep "$2")
            if [ -z "$find" ]; then
              missing "$2" "Package '$2' not found"
            else
              echo "$find"
            fi
            ;;
          esac
          ;;
        "locate")
          case $2 in
          "") error "Expected package name" ;;
          *)
            package=$(installed | grep "$2")
            if [ -z "$package" ]; then
              location=$(find /nix/store -maxdepth 1 -type d -name "*$2*")
              if [ -n "$location" ]; then
                if (($(grep -c . <<<"$location") > 1)); then
                  echo -e "Locations:\n$location"
                else
                  echo -e "Location: $location"
                fi
              else
                missing "$2" "Package '$2' is invalid"
              fi
            else
              if (($(grep -c . <<<"$package") > 1)); then
                locations=$(find /nix/store -maxdepth 1 -type d -name "*$2*")
                echo -e "Locations:\n$locations"
              else
                echo "Package $package found"
                nix search nixpkgs#"$2" &>/dev/null && location=$(nix eval nixpkgs#"$2".outPath 2>/dev/null | sed 's/"//g') || location=$(find /nix/store -maxdepth 1 -type d -name "*$package")
                echo "Location: $location"
              fi
            fi
            ;;
          esac
          ;;
        "run")
          export NIXPKGS_ALLOW_UNFREE=1
          [[ -n "$2" ]] || error "Expected a command"
          if [[ "$2" == *#* ]]; then
            nix run "$2" --impure -- "''${@:3}"
          elif [[ "$2" == *[:/]* || " ${list inputs}" == *" $2 "* ]]; then
            nix run "$2''${3:+#$3}" --impure -- "''${@:4}"
          else
            nix run ${path.system}#"$2" --impure -- "''${@:3}"
          fi
          ;;
        "search")
          case $2 in
          "") error "Expected an option" "${usage.search}" ;;
          help | --help | -h) echo "${usage.search}" ;;
          cmd.*)
            command="''${2//cmd\./}"
            echo "Searching for Package providing command '$command'..."
            output=$(nix-locate --whole-name --type x --type s --no-group --top-level --at-root "/bin/$command")
            if [ -z "$output" ]; then
              error "Command '$command' not found"
            else
              echo "$output"
            fi
            ;;
          pkgs.*)
            package="''${2//pkgs\./}"
            echo "Searching for package '$package'..."
            if [ -z "$3" ]; then
              nix search nixpkgs#"$package"
            else
              nix search "$3#$package"
            fi
            ;;
          *)
            echo "Searching for term '$2'..."
            manix "$2"
            ;;
          esac
          ;;
        "secret")
          set -e
          case $2 in
          help | --help | -h) echo "${usage.secret}"; exit 0 ;;
          list) find ${path.system}/secrets -type f -name '*.enc' -printf '%P\n' | sed 's/\.enc$//' | sort; exit 0 ;;
          create|edit|show|update) ;;
          *) error "Expected a secret command" "${usage.secret}" ;;
          esac

          name=$3
          [[ "$name" =~ ^(hosts|users)/[a-zA-Z0-9_-]+(/[a-zA-Z0-9_-][a-zA-Z0-9_.-]*)+$ && "$name" != *.enc ]] ||
            error "Expected a scoped secret name" "${usage.secret}"
          scope=''${name#*/}
          scope=''${scope%%/*}
          if [[ "$name" == users/* ]]; then
            args=(--flake "${path.system}#$(uname -n)" --home-manager "$scope")
          else
            args=(--flake "${path.system}#$scope")
          fi
          if [[ -n "$4" ]]; then
            args+=(--identity "$4")
          fi

          file="${path.system}/secrets/$name.enc"
          if [[ "$2" == create ]]; then
            [[ ! -e "$file" ]] || error "Secret already exists"
          else
            [[ -f "$file" ]] || error "Unknown secret '$name'"
          fi
          case $2 in
          create|edit) action=edit ;;
          show) action=decrypt ;;
          update) action=rekey ;;
          esac
          nix-secrets "''${args[@]}" --storage "${path.system}/secrets" "$action" "$name"
          ;;
        "setup")
          set -e
          [[ "$EUID" != 0 ]] || error "Run 'os setup' as your login user"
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
          ;;
        "shell")
          case $2 in
          "") nix develop ${path.system} --command "$SHELL" ;;
          *)
            if grep -wq "$2" <<<"${devShells}" &>/dev/null; then
              nix develop ${path.system}#"$2" --command "$SHELL"
            else
              error "Unknown Shell '$2'" "# Available Shells #\n  ${devShells}"
            fi
            ;;
          esac
          ;;
        "update")
          case $2 in
          help | --help | -h) echo "${usage.update}" ;;
          "--pkgs")
            echo "Updating Packages..."
            (cd ${path.system}/packages && bash ${./packages.sh})
            ;;
          "--commit")
            echo "Updating Flake inputs..."
            nix flake update --flake ${path.system} --commit-lock-file
            ;;
          "")
            echo "Updating Flake inputs..."
            nix flake update --flake ${path.system}
            ;;
          *)
            echo "Updating Flake Input '$2'..."
            if [ -z "$3" ]; then
              nix flake update --flake ${path.system} "$2"
            else
              nix flake update --flake ${path.system} "$2" --override-input "$2" "$3"
            fi
            ;;
          esac
          ;;
        *) error "Unknown option '$1'" "${usage.script}" ;;
        esac
      '';
    }
  )
