#! /usr/bin/env nix
#! nix shell nixpkgs#bash nixpkgs#coreutils nixpkgs#findutils nixpkgs#libpst -c bash

# Script to convert '.pst' Files to '.mbox' #

set -euo pipefail

# File Conversion
read -rp "Enter Path to '.pst' File: " DIR
MAIL=$(mktemp -d "./convert-$(date '+%H-%M_%d-%m-%y')-XXXXXXXX")
echo "Converting '.pst' to '.mbox'"
readpst -o "$MAIL" -r "$DIR"

find "$MAIL" -mindepth 1 -depth -type d -print0 |
  while IFS= read -r -d '' folder; do
    mv -T -- "$folder" "$folder.sbd"
    if [[ -f "$folder.sbd/mbox" ]]; then
      mv -- "$folder.sbd/mbox" "$folder"
    else
      touch -- "$folder"
    fi
  done
find "$MAIL" -mindepth 1 -type d -empty -delete
echo "Conversion complete, files are present in $MAIL"

# Mail Import
read -rp "Do you want to import the Mails into Thunderbird? (Y/*): " choice
case $choice in
[Yy]*)
  read -rp "Enter name of Thunderbird Profile: " PROFILE
  if ! cp -r -- "$MAIL"/. "$HOME/.thunderbird/$PROFILE/Mail/Local Folders/Converted/"; then
    echo "Import failed. Converted mail remains in $MAIL" >&2
    exit 1
  fi
  rm -rf -- "$MAIL"
  echo "Successfully Imported"
  ;;
esac
