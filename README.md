# Dotfiles

Personal dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

![Screenshot](assets/screenshots/20261220_181106.png)

## Install

Run stow from inside each package. Each package has its own `.stowrc`, and stow only reads it from the current directory.

```sh
cd ~/dots/home && stow home   # links to ~
cd ~/dots/bin && stow bin     # links to ~/.local/bin
```

Add `-n -v` to preview the changes first. Use `-D` to remove the links.

### System files

Copy the files in `system/copy/` to `/` as root. This needs `fd` and `sudo`.

```sh
~/dots/install-system.sh
```

## Layout

- `home/`: stow package for `~`
- `bin/`: stow package for `~/.local/bin`
- `util-scripts/`: scripts to run when needed, not stowed
- `system/`: system files (`link/` is linked, `copy/` is installed as root)

## Guides

1. Set default apps for folders and terminal: [docs/set-default-terminal-app.md](docs/set-default-terminal-app.md)
2. Hyprland keybindings: [home/.config/hypr/KEYBINDINGS.md](home/.config/hypr/KEYBINDINGS.md)
3. bin scripts: [bin/README.md](bin/README.md)
4. util-scripts: [util-scripts/README.md](util-scripts/README.md)
