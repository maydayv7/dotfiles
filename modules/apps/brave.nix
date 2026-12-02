## Brave Browser Configuration ##
{
  flake.modules.homeManager.brave = {
    config,
    lib,
    ...
  }: {
    home.persist.directories = [
      ".config/BraveSoftware"
      ".cache/BraveSoftware"
    ];

    programs.brave = {
      enable = true;
      extensions =
        [
          "djflhoibgkdhkhhcedjiklpkjnoahfmg" # User Agent Switcher
          "oofgbpoabipfcfjapgnbbjjaenockbdp" # SetupVPN
          "jghecgabfgfdldnmbfkhmffcabddioke" # Volume Booster
          "jaioibhbkffompljnnipmpkeafhpicpd" # Tab Auto Refresh
          "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
          "clngdbkpkpeebahjckkjfobafhncgmne" # Stylus
        ]
        # KeePassXC
        ++ lib.optional config.programs.keepassxc.enable "oboonakemofpalcgghocfoadofidjkkk";
    };
  };
}
