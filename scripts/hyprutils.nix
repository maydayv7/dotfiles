{
  lib,
  pkgs,
  files,
  ...
}: let
  inherit (lib) licenses recursiveUpdate;

  help = ''
    # Legend #
      xxx - Command [action]         - Description

    # Usage #
      help                           - Show this information
      gamemode                       - Toggle Game Mode
      shader                         - Toggle Compositor Shader
  '';
in
  recursiveUpdate
  {
    meta = {
      mainProgram = "hyprutils";
      description = "Hyprland Utility Script";
      homepage = files.path.repo;
      license = licenses.gpl3Only;
      maintainers = ["maydayv7"];
    };
  }
  (
    pkgs.writeShellApplication {
      name = "hyprutils";
      runtimeInputs = with pkgs; [
        coreutils
        zenity
        hyprshade
        hyprland
      ];

      text = ''
        set +eu
        ${files.scripts.commands}

        hyprnotify() {
          hyprctl notify "$1" 1500 0 "  $2  "
        }

        fail() {
          error "$1" "Try 'hyprutils help' for more information"
        }

        temp hyprutils-gamemode 3
        GAMEMODE_STATE="$TEMP"
        game_mode_active() {
          [ -d "$GAMEMODE_STATE" ]
        }

        case "$1" in
          "") error "Expected an Option" "${help}";;
          "help") echo -e "## Hyprland Utility Script ##\n${help}";;
          "gamemode")
            if game_mode_active
            then
              if pypr gamemode
              then
                temp hyprutils-gamemode 2
              fi
            elif pypr gamemode
            then
              temp hyprutils-gamemode 1
              hyprctl eval 'hl.config({ cursor = { zoom_factor = 1 }, plugin = { dynamic_cursors = { enabled = false } } })'
              hyprshade off
            fi
          ;;
          "shader")
            if game_mode_active
            then
              hyprnotify 0 "Shaders disabled in Game Mode"
            else
              hyprshade off
              mapfile SHADERS < <(hyprshade ls)
              SHADER=$(zenity --list --title="Compositor Shader Toggle" --width=500 --height=400 --column="Shaders" "''${SHADERS[@]}" | sed "s/^[ \t]*//")
              hyprshade on "$SHADER" && hyprctl seterror ""
            fi
          ;;
          *) fail "Unexpected Option '$1'" ;;
        esac
      '';
    }
  )
