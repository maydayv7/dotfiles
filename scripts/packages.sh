#! /usr/bin/env nix
#! nix shell nixpkgs#bash nixpkgs#coreutils nixpkgs#jq -c bash
# shellcheck shell=bash

unset NIX_PATH
set -euo pipefail

# Script to Automatically Update Packages #
COMMIT_PREFIX="chore(packages): Update"
fakeHash="sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="

# Logic
set_field() {
  local field="$1" value="$2"
  local key
  field="${field//./\\.}"
  field="${field//+/\\+}"
  key="(^|[[:space:];{])${field}[[:space:]]*=[[:space:]]*"
  grep -Eq "$key\"[^\"]*\"" "$metadata" || {
    echo "Missing literal field $1 in $metadata" >&2
    return 1
  }
  sed -i -E "s~($key)\"[^\"]*\"~\\1\"$value\"~" "$metadata"
}

update_assets() {
  local file hash
  while IFS= read -r file; do
    if [[ ! "$file" =~ ^[[:alnum:]_][[:alnum:]_.+-]*$ ]]; then
      echo "Invalid release filename '$file' in $metadata" >&2
      return 1
    fi
    hash="$(nix store prefetch-file --json "$repo/releases/download/$newrev/$file" | jq -er .hash)"
    set_field "\"$file\"" "$hash"
  done <<<"$hashes"
}

update_hash() {
  local field="$1" newHash
  set_field "$field" "$fakeHash"

  if nix build --no-link "..#$upattr" >"$tmpdir/build.log" 2>&1; then
    echo "Expected a hash mismatch for $metadata ($field)" >&2
    return 1
  fi
  newHash="$(awk -v fake="$fakeHash" '
    $1 == "specified:" { expected = ($2 == fake || $2 ~ /^sha256:0+$/) }
    expected && $1 == "got:" { print $2; exit }
  ' "$tmpdir/build.log")"
  if [[ -z "$newHash" ]]; then
    cat "$tmpdir/build.log" >&2
    return 1
  fi
  newHash="$(nix hash convert --hash-algo sha256 "$newHash")"
  set_field "$field" "$newHash"
}

update() (
  metadata="$1"
  pkgname="$(basename "$(dirname "$metadata")")"

  # Extraction
  # Each *meta.nix file tracks one source
  info="$(nix eval -f "$metadata" --json)"
  rev="$(jq -er .rev <<<"$info")"
  sha256="$(jq -r .sha256 <<<"$info")"
  repo="$(jq -r '.repo // empty' <<<"$info")"
  hashes="$(jq -r '.hashes // {} | keys[]' <<<"$info")"                 # Optional
  branch="$(jq -r '.branch // "main"' <<<"$info")"                      # Optional
  release="$(jq -r .release <<<"$info")"                                # Optional
  regex="$(jq -r '.regex // "."' <<<"$info")"                           # Optional
  cargoHash="$(jq -r .cargoHash <<<"$info")"                            # Optional
  vendorHash="$(jq -r .vendorHash <<<"$info")"                          # Optional
  skip="$(jq -r .skip <<<"$info")"                                      # Optional
  upattr="$(jq -r --arg name "$pkgname" '.upattr // $name' <<<"$info")" # Optional

  if [[ "$skip" == true ]]; then
    echo "Skipping '${pkgname}' (pinned to '${rev}')"
    return
  fi
  if [[ -z "$repo" || ("$sha256" == null && -z "$hashes") ]]; then
    echo "Expected 'repo' and either 'sha256' or 'hashes' in $metadata" >&2
    return 1
  fi
  if [[ -n "$hashes" && ("$release" != true || "$sha256" != null) ]]; then
    echo "Release assets in $metadata require 'release = true' and replace 'sha256'" >&2
    return 1
  fi

  # Latest Revision
  if [[ "$release" == true ]]; then
    newrev="$(git ls-remote --refs --sort=version:refname --tags "$repo" |
      cut -d/ -f3- | grep -E "$regex" | tail -n1)"
  else
    newrev="$(git ls-remote "$repo" "refs/heads/$branch" | awk '{print $1}')"
  fi

  if [[ ! "$newrev" =~ ^[[:alnum:]_@.+/-]+$ ]]; then
    echo "Could not determine a valid revision for '${pkgname}'" >&2
    return 1
  fi

  # Early Quit
  if [[ "$rev" == "$newrev" && -n "$sha256" && "${FORCE_RECHECK:-}" != true ]]; then
    echo "'${pkgname}' already up to date ('${rev}')"
    return
  fi

  echo "Updating '${pkgname}' from '${rev}' to '${newrev}'"
  git add -N -- "$metadata"
  tmpdir="$(mktemp -d)"
  cp "$metadata" "$tmpdir/original"
  trap 'if (( $? != 0 )); then cp "$tmpdir/original" "$metadata"; fi
        rm -rf "$tmpdir"' EXIT
  set_field rev "$newrev"

  # SHA
  if [[ -n "$hashes" ]]; then
    update_assets
  else
    update_hash sha256
  fi

  # Cargo SHA
  if [[ "$cargoHash" != null ]]; then
    update_hash cargoHash
  fi

  # Vendor SHA
  if [[ "$vendorHash" != null ]]; then
    update_hash vendorHash
  fi

  nix build --no-link "..#$upattr"

  # Commit
  if ! git diff --quiet HEAD -- "$metadata"; then
    git commit -q -n -m "${COMMIT_PREFIX} \`${pkgname}\`" -m "${rev} ---> ${newrev}" -- "$metadata"
  fi
  echo "Finished Updating '${pkgname}' ('${rev}' ---> '${newrev}')"
)

# Execution
if (($# > 1)); then
  echo "Usage: $0 [path]" >&2
  exit 1
fi
path="${1:-$(dirname "${BASH_SOURCE[0]}")/..}"
if [[ -f "$path/flake.nix" ]]; then
  path="$path/packages"
fi
cd -- "$path"
if [[ ! -f ../flake.nix || "${PWD##*/}" != packages ]]; then
  echo "Expected a flake root or its packages directory" >&2
  exit 1
fi

echo "Checking for updates..."
shopt -s nullglob
for metadata in ./*/*meta.nix; do
  [[ -f "$metadata" && ! -L "$metadata" ]] || continue
  update "$metadata"
done
