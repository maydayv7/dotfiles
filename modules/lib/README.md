### Custom Library Functions

[This](./default.nix) module exposes these helpers through the read-only `config.util` option in [flake-parts](https://flake.parts/).

#### [`util.map`](./_map.nix)

- `optional attrs path` defines a module option only when the value at `path` exists and is non-null. Use `optional.apply transform attrs path` to transform that value first.
- `files { directory, extension, ... }` maps matching files by name without the extension. It skips names starting with `_` and includes directories and symlinks without descending into them. Use `check` to filter regular files by path and `apply` to transform each selected path.
- `modules directory apply` discovers Nix modules and applies a function to their paths. It skips `default.nix` and `flake.nix` at the top level and includes directories with a `default.nix`.
  - `modules.list directory` returns the module paths for imports.
  - `modules.name directory` returns the module names.

#### [`util.build`](./_build.nix)

- `mime` expands [MIME groups](./_mime.nix) into application associations for `xdg.mimeApps`.
- `theme` replaces placeholders in the text passed as `file`. Supply `colors`, `fonts`, or both. Placeholders for an omitted group stay unchanged.
  - `colors` supplies `@base00` through `@base0F`, `@white` (`FFFFFF`), and `@accent` (defaults to `base0D`). Add `#` in the template where needed.
  - `fonts` supplies `@font` from `sansSerif.name` and `@monospace` from `monospace.name`.

#### [`util.types`](./_types.nix)

- `configuration` defines the shared `module`, `system`, and `defaults` options for `configurations.nixos` and `configurations.homeManager`.
