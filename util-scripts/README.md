## Script usage

### `rename-grub-entries.sh` script

Give each Unified Kernel Image (UKI) its own name in the GRUB menu. The default `/etc/grub.d/15_uki` gives the Linux and LTS kernels the same name.

The script also puts the Linux kernel above the LTS kernel.

**Requirements:** `fd`, `grub` and root access.

**Setup:**

If your EFI system partition (ESP) is at `/efi`, change `esp` in the script. The default is `/boot`.

Run the script as root:

```sh
sudo sh rename-grub-entries.sh
```

Run it again if you add, remove, or rename a UKI.

Stop pacman from installing `15_uki` again. Add this line below `[options]` in `/etc/pacman.conf`:

```toml
NoExtract = etc/grub.d/15_uki
```

---

**Verify:**

```sh
pacman-conf NoExtract
sudo rg '^\s*(menuentry|submenu|uki)\b' /boot/grub/grub.cfg
```

The first command must show `etc/grub.d/15_uki`. The second must show one `Arch Linux (...)` entry for each UKI.

---

**Revert:**

```sh
sudo rm /etc/grub.d/15_uki_named
sudo chmod +x /etc/grub.d/15_uki
sudo sed -i '\|^NoExtract = etc/grub.d/15_uki$|d' /etc/pacman.conf
sudo pacman -Syu grub
sudo grub-mkconfig -o /boot/grub/grub.cfg
```
