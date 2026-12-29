_: {
  flake.modules.nixos.navya = {pkgs, ...}: {
    users.users.navya = {
      isNormalUser = true;
      description = "Navya";
      uid = 1000;
      group = "users";
      shell = pkgs.zsh;
    };
  };

  flake.modules.homeManager.navya = _: {
    id.name = "Navya";
  };
}
