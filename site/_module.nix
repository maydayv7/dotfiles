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
      programs = {
        prettier.excludes = templates;
        djlint = {
          enable = true;
          includes = templates;
          indent = 2;
        };
      };

      settings = {
        formatter.djlint.options = ["--profile=tera" "--warn"];
        global.excludes = [
          "site/public/**"
          "site/static/processed_images/**"
          "site/static/giallo.css"
          "site/static/fuse.min.js"
          "site/static/js/katex.js"
          "site/static/math/**"
        ];
      };
    };
  };
}
