###############################################
#           ▗▄▄▄       ▗▄▄▄▄    ▄▄▄▖          #
#           ▜███▙       ▜███▙  ▟███▛          #
#            ▜███▙       ▜███▙▟███▛           #
#             ▜███▙       ▜██████▛            #
#      ▟█████████████████▙ ▜████▛     ▟▙      #
#     ▟███████████████████▙ ▜███▙    ▟██▙     #
#            ▄▄▄▄▖           ▜███▙  ▟███▛     #
#           ▟███▛             ▜██▛ ▟███▛      #
#          ▟███▛               ▜▛ ▟███▛       #
# ▟███████████▛                  ▟██████████▙ #
# ▜██████████▛                  ▟███████████▛ #
#       ▟███▛ ▟▙               ▟███▛          #
#      ▟███▛ ▟██▙             ▟███▛           #
#     ▟███▛  ▜███▙           ▝▀▀▀▀            #
#     ▜██▛    ▜███▙ ▜██████████████████▛      #
#      ▜▛     ▟████▙ ▜████████████████▛       #
#            ▟██████▙       ▜███▙             #
#           ▟███▛▜███▙       ▜███▙            #
#          ▟███▛  ▜███▙       ▜███▙           #
#          ▝▀▀▀    ▀▀▀▀▘       ▀▀▀▘           #
#   ---------------------------------------   #
#     Author  -> V 7 <mail@maydayv7.dev>      #
#     License -> GPL-3.0                      #
#     URL     -> github:maydayv7/dotfiles     #
#   ---------------------------------------   #
###############################################
{
  description = ''
    My declarative, hermetic, reproducible, automated, extensible, multi-host
    NixOS Configuration and 'dotfiles'
  '';

  ## Repositories ##
  inputs = {
    ## Package Repositories ##
    # NixOS Packages Repository
    nixpkgs.follows = "stable";
    stable.url = "github:NixOS/nixpkgs?ref=nixos-26.11";

    # Unstable Packages Repository
    unstable.url = "github:NixOS/nixpkgs?ref=nixos-unstable";

    # Chaotic Nyx
    nyx.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    # Proprietary Software
    proprietary = {
      url = "github:maydayv7/proprietary";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # VS Code Extensions
    vscode = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # LLM Agents
    llm.url = "github:numtide/llm-agents.nix";

    # Noctalia Desktop
    noctalia.url = "github:noctalia-dev/noctalia/v5.8.0";
    umbriel.url = "github:noctalia-dev/umbriel/v1.1.0";
    luciole.url = "github:noctalia-dev/luciole/v1.3.0";

    # Desktop Icons
    dicons = {
      url = "github:maydayv7/dicons";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "formatter";
      };
    };

    ## Configuration Modules ##
    ## Language Addendum
    # Supported Architectures
    systems = {
      url = "github:maydayv7/dotfiles/systems";
      flake = false;
    };

    # Flakes Framework
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # Module Tree Import Functions
    import-tree.url = "github:denful/import-tree";

    # Source Filter Functions
    filters.url = "github:numtide/nix-filter";

    # Syntax Formatter
    formatter = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ## Feature Modules
    # Hardware Support
    hardware.url = "github:NixOS/nixos-hardware";

    # User Home Manager
    home-manager = {
      url = "github:nix-community/home-manager?ref=release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secure Boot
    boot = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secrets Manager
    secrets = {
      url = "github:unnamed-systems/nix-secrets/v0.13.1";
      inputs.nixpkgs.follows = "unstable";
    };

    # Windows Subsystem for Linux
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL?ref=release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative Disk Partitioning
    disko = {
      url = "github:nix-community/disko/v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Filesystem State Handler
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Nix Index Database
    index = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Asynchronous Direnv Hooks
    direnv-instant = {
      url = "github:Mic92/direnv-instant";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    # Application Sandboxing
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    # Declarative Flatpak Wrapper
    flatpak.url = "github:gmodena/nix-flatpak/latest";

    # Declarative VM Management
    nixvirt = {
      url = "github:AshleyYakeley/NixVirt/v0.6.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Discord Module
    nixcord = {
      url = "github:4evy/nixcord";
      inputs = {
        nixpkgs.follows = "unstable";
        home-manager.follows = "home-manager";
        treefmt-nix.follows = "formatter";
      };
    };

    # Minecraft Server
    minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };

    ## Theming
    # Base16 Theming Module
    stylix = {
      url = "github:nix-community/stylix?ref=release-26.11";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
      };
    };

    # Spicetify Module
    spicetify = {
      url = "github:Gerg-L/spicetify-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };

    # Catppuccin Theme
    catppuccin = {
      url = "github:catppuccin/nix?ref=release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  ## Configuration ##
  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;}
    {
      imports = [
        (inputs.import-tree ./modules)
        ./files/_module.nix
        ./packages/_module.nix
        ./secrets/_module.nix
        ./site/_module.nix
      ];
    };
}
