#!/usr/bin/env bash
# Runs once per clipboard change under `wl-paste --watch`, with the new
# content on stdin. Prints one JSON line describing the copy, or nothing.
# $1 is the data directory. Images and long text are saved there by hash.
dir=$1
umask 077

# wl-paste sets CLIPBOARD_STATE to: data | nil | clear | sensitive
[[ ${CLIPBOARD_STATE:-} == data ]] || exit 0

tmp=$(mktemp -p "$dir" .capture.XXXXXX) || exit 0
trap 'rm -f -- "$tmp"' EXIT

# Skip copies from password managers.
types=$(timeout 1s wl-paste --list-types 2>/dev/null)
grep -qx x-kde-passwordManagerHint <<<"$types" && exit 0

# The owner streams the copy and can stall; a cut-off copy is dropped.
timeout 2s cat >"$tmp" 2>/dev/null || exit 0

hash_of() { local h; h=$(md5sum <"$1") && echo "${h%% *}"; }

# Images: fetch the image representation itself.
image=$(grep -m1 -xE 'image/(png|jpeg|webp|gif|bmp)' <<<"$types")
if [[ $image ]]; then
  timeout 2s wl-paste --type "$image" >"$tmp" 2>/dev/null && [[ -s $tmp ]] || exit 0
  hash=$(hash_of "$tmp") || exit 0
  ext=${image#image/}; [[ $ext == jpeg ]] && ext=jpg
  file=$dir/$hash.$ext
  [[ -e $file ]] || mv -- "$tmp" "$file" || exit 0
  jq -cn --arg mime "$image" --arg path "$file" --arg hash "$hash" \
    --argjson bytes "$(stat -c %s -- "$file")" \
    '{type:"image", mime:$mime, path:$path, hash:$hash, bytes:$bytes}'
  exit 0
fi

# Text.
grep -qE '^(text/|UTF8_STRING$|STRING$|TEXT$)' <<<"$types" || exit 0
[[ -s $tmp ]] && grep -q '[^[:space:]]' "$tmp" || exit 0
bytes=$(stat -c %s -- "$tmp")
hash=$(hash_of "$tmp") || exit 0

if (( bytes >= 30720 )); then
  # Long text: keep the full copy in a file, and only a preview in the JSON.
  file=$dir/file-$hash.txt
  [[ -e $file ]] || cp -- "$tmp" "$file" || exit 0
  head -c 30720 -- "$file" | jq -cRs --arg path "$file" --arg hash "$hash" --argjson bytes "$bytes" \
    '{type:"text", text:., mime:"text/plain", path:$path, hash:$hash, bytes:$bytes}'
else
  jq -cRs --arg hash "$hash" --argjson bytes "$bytes" \
    '{type:"text", text:., mime:"text/plain", hash:$hash, bytes:$bytes}' <"$tmp"
fi
