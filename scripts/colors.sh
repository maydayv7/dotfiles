#! /usr/bin/env nix
#! nix shell nixpkgs#bash -c bash

# Print Color Map
for i in {0..255}; do
  printf '\e[48;5;%sm  \e[0m\e[38;5;%sm%03d\e[0m ' "$i" "$i" "$i"
  if ((i % 6 == 3)); then
    printf '\n'
  fi
done
