## Website Configuration ##
_: {
  perSystem = {
    lib,
    pkgs,
    ...
  }: {
    # Website
    packages.website = pkgs.callPackage ./. {inherit lib pkgs;};

    # 'git' Frontend
    packages.stagit = pkgs.callPackage ./git/stagit {};
    apps.gitsite = {
      type = "app";
      program = lib.getExe (pkgs.callPackage ./git {inherit lib pkgs;});
    };

    # Development Shell
    devShells.website = import ./shell.nix {inherit pkgs;};

    # Formatting
    treefmt.config = let
      templates = ["site/templates/*.html" "site/templates/**/*.html"];
    in {
      programs.prettier.excludes = templates;
      programs.djlint = {
        enable = true;
        includes = templates;
        indent = 2;
      };
      settings.formatter.djlint.options = ["--profile=tera" "--warn"];
    };
  };
}
