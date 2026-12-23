#!/usr/bin/env sh
set -eu
root=$(cd "$(dirname "$0")" && pwd)/system/copy
fd --type f --hidden . "$root" | while IFS= read -r src; do
  sudo install -D -m 644 -o root -g root "$src" "${src#"$root"}"
done
