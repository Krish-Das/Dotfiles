# Set default apps for folders and terminal

Set Yazi as the default app for folders, and open it in foot. Yazi is a terminal app, so you must also set which terminal opens it.

```bash
# 1. Install yazi, the terminal launcher and foot
sudo pacman -S --needed yazi xdg-terminal-exec foot

# 2. Check the exact desktop entry names
fd foot /usr/share/applications

# 3. Start the server on demand (only footclient needs this)
systemctl --user enable --now foot-server.socket

# 4. Set the order (use the names from step 2)
printf '%s\n' footclient.desktop foot.desktop > ~/.config/xdg-terminals.list

# 5. Test (use the app ID, not the path)
gtk-launch yazi

# 6. Make yazi the default for folders
xdg-mime default yazi.desktop inode/directory
xdg-open ~/dots
```

Then restart Vicinae and press Enter on a folder.

To confirm the terminal that opens Yazi, run this. It must print `foot.desktop`.

```bash
xdg-terminal-exec --print-id
```

If you switched the list to `footclient.desktop`, confirm the server instead. Run this while Yazi is open. The status must show `active (running)`.

```bash
systemctl --user status foot-server.service
```

**Why**

- `gtk-launch` takes a desktop entry name such as `yazi`, not a full path.
- GLib uses `xdg-terminal-exec` before other terminals for `Terminal=true` apps.
- `xdg-terminal-exec` uses the first valid entry in the list. `foot` is first, so it always works. `footclient` is second: it connects to the foot server and fails if the server is not running. The socket in step 3 starts the server on the first connection.
- `xdg-mime default` in step 6 writes `inode/directory=yazi.desktop` to `~/.config/mimeapps.list`. That file is stowed from `home/.config/mimeapps.list` in this repository, so edit the tracked file instead, or the command will change a tracked file.
- If `~/.config/hyprland-xdg-terminals.list` exists, it has priority over `xdg-terminals.list`.

To track the list with stow, put it in `~/dots/home/.config/`.