### Packages

The `packages` directory contains custom-built packages (can be accessed by `github:maydayv7/dotfiles#packages.${system}`).
Run `./scripts/packages.sh` from the repository root or `os update --pkgs`.

The [package updater](../scripts/packages.sh) checks each `*meta.nix` file, builds changed packages and commits the updated metadata.
For GitHub release assets, set `release = true` and use `hashes` in place of `sha256`.
Use `regex` to filter tags.

The `overlays` directory contains overrides for pre-built packages (See [this](https://wiki.nixos.org/wiki/Overlays) for more information)

It is advisable to use Flake `inputs` as package sources. To pin it to a specific commit/revision add `?rev=` after the `url`. Else you may also specify the source using `fetch` functions  
In case you don't know the hash for the source, set:

```
hash = lib.fakeHash;
sha256 = lib.fakeSha256;
```

Then Nix will fail the build with an `error` message and give the correct hash  
Otherwise run <code>nix hash convert --hash-algo sha256 $(nix-prefetch-url <b>url</b>)</code> to obtain the hash

### Patches

The `nixpkgs` package channel can be patched by simply dropping a valid `.patch` or `.diff` file into the `patches` directory
