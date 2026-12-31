## Builder Functions ##
lib: let
  mimeTypes = import ./_mime.nix;
  base16 = builtins.genList (n: "base0${lib.toHexString n}") 16;
in {
  # MIME associations
  mime =
    lib.concatMapAttrs (group: apps:
      lib.genAttrs (mimeTypes.${group} or []) (_: apps));

  # Theme placeholders
  theme = {
    file,
    colors ? null,
    fonts ? null,
    accent ? "base0D",
  }: let
    replacements =
      lib.optionalAttrs (colors != null) (
        lib.getAttrs base16 colors
        // {
          accent = colors.${accent};
          white = "FFFFFF";
        }
      )
      // lib.optionalAttrs (fonts != null) {
        font = fonts.sansSerif.name;
        monospace = fonts.monospace.name;
      };
  in
    if replacements == {}
    then throw "One of 'colors' or 'fonts' must be declared"
    else
      builtins.replaceStrings
      (map (name: "@${name}") (builtins.attrNames replacements))
      (builtins.attrValues replacements)
      file;
}
