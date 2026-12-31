## Mapping Functions ##
lib: rec {
  optional = {
    __functor = self: self.apply lib.id;
    apply = transform: attrs: path: let
      value = lib.attrByPath path null attrs;
    in
      lib.mkIf (value != null) (transform value);
  };

  # File discovery
  files = {
    directory,
    extension,
    apply ? lib.id,
    check ? (_: true),
  }: let
    isNix = extension == ".nix";
    path = name: "${toString directory}/${name}";

    include = name: type:
      !lib.hasPrefix "_" name
      && (
        if type == "regular"
        then
          lib.hasSuffix extension name
          && (!isNix || !builtins.elem name ["default.nix" "flake.nix"])
          && check (path name)
        else
          builtins.elem type ["directory" "symlink"]
          && (!isNix || builtins.pathExists "${path name}/default.nix")
      );

    entry = name: type: {
      name =
        if type == "regular"
        then lib.removeSuffix extension name
        else name;
      value = apply (path name);
    };
  in
    lib.pipe (builtins.readDir directory) [
      (lib.filterAttrs include)
      (lib.mapAttrs' entry)
      (lib.filterAttrs (_: value: value != null))
    ];

  # Module imports
  modules = {
    __functor = _: directory: apply:
      files {
        inherit directory apply;
        extension = ".nix";
        check = path: builtins.elem (builtins.typeOf (import path)) ["set" "lambda"];
      };

    list = path: builtins.attrValues (modules path lib.id);
    name = path: builtins.attrNames (modules path lib.id);
  };
}
