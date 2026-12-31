{
  config,
  inputs,
  lib,
  ...
}: let
  inherit (config) util;
in {
  flake.files = rec {
    # File Paths
    path = rec {
      toplevel = ./.;
      keys = ../secrets/keys;

      system = "/etc/nixos";
      persist = "/nix/state";

      data = "/data";
      files = "${data}/files";

      cache = "maydayv7-dotfiles";
      flake = "github:maydayv7/dotfiles";
      repo = "https://github.com/maydayv7/dotfiles";
    };

    # Interactive Nix Shell
    repl = ./repl.nix;

    # Directory Bookmarks
    bookmarks = ''
      file://${path.files} Files
      file:/// Computer
    '';

    # Base16 Color Schemes
    colors = util.map.files {
      directory = ./colors;
      extension = ".yaml";
    };

    # Fastfetch
    fetch = builtins.readFile ./fastfetch.jsonc;

    # Git Version Control
    git.hooks = ./git/hooks;

    # GNOME Desktop
    gnome = util.map.files {
      directory = ./gnome;
      extension = ".json";
    };

    # Pictures
    images =
      {nixos = ./images/nixos.svg;}
      // util.map.files {
        directory = ./images;
        extension = ".png";
      };

    # Password Manager
    keepassxc = builtins.readFile ./keepassxc.ini;

    # Kitty Terminal
    kitty.tabs = ./kitty/tab_bar.py;

    # Nano Text Editor
    nano = builtins.readFile ./nanorc;

    # Nix Configuration
    nix = ./nix.conf;

    # Noctalia Desktop
    noctalia = {
      plugins = inputs.filters.lib.filter {
        root = ./noctalia;
        include = [./noctalia/keyhelp];
      };
      shaders = util.map.files {
        directory = "${./noctalia/shaders}";
        extension = ".glsl";
      };
      xed = builtins.readFile ./noctalia/xed.xml;
    };

    # Custom Proprietary Files
    proprietary = inputs.proprietary.files;
    inherit (proprietary) wallpapers;

    # Bash Scripts
    scripts = util.map.files {
      directory = ../scripts;
      extension = ".sh";
      apply = file:
        lib.pipe (builtins.readFile file) [
          (lib.splitString "\n")
          (builtins.filter (line: line != "" && !lib.hasPrefix "#!" line))
          (lib.concatStringsSep "\n")
        ];
    };

    # Document Templates
    templates = ./templates;

    # Visual Studio Code Editor
    vscode = util.map.files {
      directory = ./vscode;
      apply = lib.importJSON;
      extension = ".json";
    };

    # My Personal Website
    website = ../site;

    # YouTube
    youtube = builtins.readFile ./ytmusic.json;

    # Zed Editor
    zed = util.map.files {
      directory = ./zed;
      apply = lib.importJSON;
      extension = ".json";
    };

    # Terminal Multiplexer
    zellij = builtins.readFile ./zellij.kdl;
  };
}
