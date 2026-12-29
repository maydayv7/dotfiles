_: prev: {
  # ! # https://github.com/keepassxreboot/keepassxc/pull/13522
  keepassxc = prev.keepassxc.overrideAttrs (old: {
    patches =
      (old.patches or [])
      ++ [
        (prev.fetchurl {
          name = "keepassxc-hybrid-ssh.patch";
          url = "https://github.com/keepassxreboot/keepassxc/commit/da6d9d15281fc446d8ce6a3b1150204d5851196e.diff";
          hash = "sha256-E3LprqLlxRZDVeJ7/lUKxYyqY3ymx1rYnO09B7W4azk=";
        })
      ];
  });
}
