#!/bin/sh
set -eu

esp=/boot
out=/etc/grub.d/15_uki_named

uuid=$(findmnt -no UUID -t vfat "$esp")
files=$(fd -e efi . "$esp/EFI/Linux" | LC_ALL=C sort -r)
[ -n "$files" ] || {
  echo "No UKI files found" >&2; exit 1
}

{
  printf '#!/bin/sh\nexec tail -n +3 "$0"\n'
  for f in $files; do
    cat <<EOF
menuentry "Arch Linux ($(basename "$f" .efi))" {
    insmod fat
    insmod chain
    search --no-floppy --fs-uuid --set=root $uuid
    chainloader ${f#"$esp"}
}
EOF
  done
} >"$out"

chmod +x "$out"
chmod -x /etc/grub.d/15_uki
grub-mkconfig -o /boot/grub/grub.cfg
