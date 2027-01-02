### Scripts

The `scripts` directory contains a combination of custom Bash Scripts (with `nix` shebangs, and can be run using <code><i>./path/to/script</i></code>) as well as ones written in conjunction with the Nix Syntax (which can be accessed by `github:maydayv7/dotfiles#apps.${system}`)

- [`os-install`](./install.nix) installs NixOS from the live image.
- [`os-setup`](./setup.nix) sets up system after install.
- [`os`](./os.nix) manages the system on hosts with `system.nix.tools` enabled. Run `nix run github:maydayv7/dotfiles -- --help` to see its commands.
