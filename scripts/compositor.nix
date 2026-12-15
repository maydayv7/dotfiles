{
  lib,
  pkgs,
  inputs,
  files,
  ...
}:
pkgs.writeShellApplication {
  name = "compositor";
  meta = {
    mainProgram = "compositor";
    description = "Umbriel desktop utilities";
    homepage = files.path.repo;
    license = lib.licenses.gpl3Only;
    maintainers = ["maydayv7"];
  };

  runtimeInputs = let
    inherit (pkgs.stdenv.hostPlatform) system;
  in [
    inputs.umbriel.packages.${system}.default
    inputs.noctalia.packages.${system}.default
    pkgs.coreutils
    pkgs.jq
    pkgs.util-linux
  ];

  text = ''
    usage() {
      cat <<'HELP'
    Usage: compositor COMMAND

      gamemode   Toggle game mode and restore the previous filter on exit
      shader     Choose a screen filter through Noctalia or press Escape to clear it
      touchpad   Toggle the touchpad
      help       Show this help
    HELP
    }

    fail() {
      printf 'compositor: %s\n' "$1" >&2
      exit 1
    }

    notify() {
      local payload
      payload=$(jq -cn --arg summary "$1" '{summary: $summary, timeout_ms: 1500}')
      noctalia msg notification-show "$payload" ||
        printf 'compositor: notification failed (%s)\n' "$1" >&2
    }

    read_boolean() {
      local value
      value=$(umbriel config get "$1" --json | jq -r "''${2:-.value}") || fail "Could not read $1"
      case "$value" in
        true|false) printf '%s\n' "$value" ;;
        *) fail "Unexpected value for $1: $value" ;;
      esac
    }

    clear_override() {
      local overridden
      overridden=$(read_boolean "$1" .override)
      if [[ "$overridden" == true ]]; then
        umbriel config unset "$1"
      fi
    }

    toggle_touchpad() {
      local enabled
      enabled=$(read_boolean input.touchpad.enabled)
      if [[ "$enabled" == true ]]; then
        umbriel config set input.touchpad.enabled false
        notify "Touchpad disabled"
      else
        umbriel config set input.touchpad.enabled true
        notify "Touchpad enabled"
      fi
    }

    lock_effects() {
      state="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is required}/umbriel-gamemode"
      exec 9>"$state.lock"
      flock 9
      animations=$(read_boolean animation.enabled)
    }

    game_mode_active() {
      [[ -f "$state" && "$animations" == false ]]
    }

    set_filter() {
      umbriel config set effects.screen "\"$1\""
    }

    declare -A game_settings=(
      [appearance.blur.enabled]=false
      [appearance.shadow.enabled]=false
      [layout.gap]=0
      [appearance.corner_radius]=0
      [effects.screen]='""'
    )

    restore_effects() {
      local key previous
      previous=$(<"$state")
      for key in "''${!game_settings[@]}"; do
        clear_override "$key"
      done
      if [[ -n "$previous" ]]; then
        set_filter "$previous"
      fi
      clear_override animation.enabled
      rm -f "$state"
    }

    toggle_game_mode() {
      local previous key
      lock_effects
      if game_mode_active; then
        restore_effects
        notify "Game mode off"
        return
      fi

      previous=$(umbriel config get effects.screen)
      printf '%s\n' "$previous" > "$state"
      trap 'restore_effects' EXIT
      umbriel config set animation.enabled false
      for key in "''${!game_settings[@]}"; do
        umbriel config set "$key" "''${game_settings[$key]}"
      done
      umbriel msg zoom-reset
      trap - EXIT
      notify "Game mode on"
    }

    pick_shader() {
      local selection shader
      local shaders=(${lib.escapeShellArgs (builtins.attrNames files.noctalia.shaders)})
      lock_effects
      if game_mode_active; then
        notify "Shaders disabled in Game Mode"
        return
      fi

      clear_override effects.screen
      flock -u 9
      if ! selection=$(printf '%s\n' "''${shaders[@]}" | noctalia dmenu -p "Screen filter" 2>&1); then
        # Noctalia returns 1 with no output on Escape.
        [[ -z "$selection" ]] && return 0
        fail "$selection"
      fi
      lock_effects
      for shader in "''${shaders[@]}"; do
        if [[ "$selection" == "$shader" ]]; then
          if [[ "$animations" == true ]]; then
            set_filter "$shader"
          fi
          return
        fi
      done
      fail "Unknown screen filter: $selection"
    }

    if (( $# != 1 )); then
      usage >&2
      exit 2
    fi
    case "$1" in
      help|-h|--help) usage ;;
      touchpad) toggle_touchpad ;;
      gamemode) toggle_game_mode ;;
      shader) pick_shader ;;
      *)
        printf 'compositor: unknown command %s\n' "$1" >&2
        usage >&2
        exit 2
        ;;
    esac
  '';
}
