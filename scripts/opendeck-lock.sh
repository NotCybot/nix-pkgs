#!/usr/bin/env bash
# Regenerates packages/opendeck-package-lock.json from deno.lock: lock with the pinned
# versions, then relock against the original ranges so npm ci accepts package.json.
set -euo pipefail

repo=$(git rev-parse --show-toplevel)
src=$(nix build --no-link --print-out-paths "$repo#opendeck.src")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cp -r "$src"/. "$work"
chmod -R u+w "$work"
cd "$work"
rm -f package-lock.json

nix shell nixpkgs#nodejs nixpkgs#jq -c bash -euo pipefail -c '
  pins=$(jq "[.specifiers | to_entries[] | select(.key | startswith(\"npm:\"))
    | {(.key | sub(\"^npm:\"; \"\") | sub(\"@[^@]*$\"; \"\")): (.value | sub(\"_.*$\"; \"\"))}] | add" deno.lock)
  cp package.json package.json.orig
  jq --argjson p "$pins" "(.dependencies, .devDependencies) |= with_entries(.value = (\$p[.key] // .value))" \
    package.json.orig > package.json
  npm install --package-lock-only --ignore-scripts --no-audit --no-fund
  mv package.json.orig package.json
  npm install --package-lock-only --ignore-scripts --no-audit --no-fund
'

cp package-lock.json "$repo/packages/opendeck-package-lock.json"
