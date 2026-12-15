{
  config,
  inputs,
  ...
}: let
  inherit (config) util;
in {
  flake.files = rec {
    # File Paths
    path = rec {
      toplevel = ./.;

      system = "/etc/nixos";
      persist = "/nix/state";

      gpg = "/etc/gpg";
      sops = "${system}/secrets/secrets.yaml";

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

    # 'git' Version Control
    git.hooks = ./git/hooks;

    # Gitea Code Hosting
    gitea = util.map.files {
      directory = ./gitea;
      apply = builtins.readFile;
      extension = ".css";
    };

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
      apply = util.build.script;
      extension = ".sh";
    };

    # Document Templates
    templates = ./templates;

    # Visual Studio Code Editor
    vscode = util.map.files {
      directory = ./vscode;
      apply = file: builtins.fromJSON (builtins.readFile file);
      extension = ".json";
    };

    # My Personal Website
    website = ../site;

    # YouTube
    youtube = builtins.readFile ./ytmusic.json;

    # Zed Editor
    zed = util.map.files {
      directory = ./zed;
      apply = file: builtins.fromJSON (builtins.readFile file);
      extension = ".json";
    };

    # Terminal Multiplexer
    zellij = builtins.readFile ./zellij.kdl;
  };
}
