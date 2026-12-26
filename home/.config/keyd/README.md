# keyd application remapping

Map keys per application with `keyd-application-mapper`. The configuration is [`app.conf`](app.conf).

## Install

This repo uses stow. From the repo root:

```sh
cd ~/dots/home && stow home
```

The config links to `~/.config/keyd/app.conf`.

Add your user to the `keyd` group, then log out and log in:

```sh
sudo usermod -aG keyd "$USER"
```

## Usage

The current config maps tab shortcuts in Helium:

```ini
[helium]
alt.- = C-S-tab
alt.= = macro(C-tab)
alt.[ = C-S-tab
alt.] = macro(C-tab)
```

- `Alt+-` and `Alt+[` go to the previous tab.
- `Alt+=` and `Alt+]` go to the next tab.

Start the mapper:

```sh
keyd-application-mapper -d
```

The [Hyprland config](../hypr/hyprland.lua) starts the mapper at login, so no manual command is normally needed. Edit `app.conf` to change the mappings.

## Behavior and caveats

- The file must be `~/.config/keyd/app.conf`, not `/etc/keyd/app.conf`.
- Section headers match the normalized window class: lowercase, with runs of symbols replaced by `-`. For example, `Helium` becomes `helium`.
- Only one mapper instance can run at a time.
- The mapper reloads `app.conf` when you switch windows after saving the file.
- In daemon mode, logs go to `~/.config/keyd/app.log`.

## Troubleshooting

Stop the running mapper, then start it in verbose mode:

```sh
pkill -f keyd-application-mapper
keyd-application-mapper -v
```

Focus the target window. The output shows `Active window: <class>|<title>`. Put `<class>` in the section header in `app.conf`.

If you see a socket or permission error, add your user to the `keyd` group and log out and in. See Install.
