# ssha

Add an SSH key with a lifetime and get a desktop notification when the key expires.

The script is [`bin/ssha`](../ssha). It works like `ssh-add -t`, and it starts a small background watcher for each key.

## Requirements

- OpenSSH `ssh-agent` with `SSH_AUTH_SOCK` set
- `ssh-add` and `ssh-keygen`
- `rg`
- `notify-send`
- `systemd` user session (`systemd-run` and `systemctl`)

## Setup

Use stow to link the script to `~/.local/bin`. Make sure the file is executable.

```sh
chmod +x ssha
```

## Usage

```sh
ssha -t LIFETIME KEYFILE
```

```sh
ssha -t 1h ~/.ssh/id_ed25519
```

`LIFETIME` is a number of seconds or a list of units: `s`, `m`, `h`, `d`, `w`. Examples: `90`, `30m`, `1h30m`, `1d`.

## How it works

1. `ssha` adds the key with `ssh-add -t`.
2. `ssha` starts a transient `systemd --user` service named after the key fingerprint.
3. The watcher checks `ssh-add -l` every 30 seconds.
4. The watcher does one of these:

| Event                                  | Result                           |
| -------------------------------------- | -------------------------------- |
| Key goes away at or after its end time | Send a notification, then stop   |
| Key goes away before its end time      | Stop, no notification            |
| You run `ssha` again for the same key  | New watcher replaces the old one |
| Agent stops                            | Stop, no notification            |

The watcher reads the real agent state. A suspend can change when a key expires, so a plain timer could send a wrong alert.

## Monitoring

If this lists no units, the watcher has stopped:

```sh
systemctl --user list-units --all 'ssha-*'
```

While it runs:

```sh
# State, PID, command and recent logs
systemctl --user status 'ssha-*'

# Live view, updated every 2 s
watch -n 2 "systemctl --user list-units --all 'ssha-*'"

# Logs, also after it stops
journalctl --user-unit='ssha-*' -e
```

In the `status` output, the command line shows `--watch <fingerprint> <end> <key name>`. `<end>` is in epoch seconds. To read it as a time:

```sh
date -d @<end>
```

The [`status` command](https://www.freedesktop.org/software/systemd/man/262/systemctl.html) accepts patterns such as `'ssha-*'`. Keep the quotes, so your shell does not expand the `*`.

## Limits

- The notification can be up to about 30 seconds late.
- A key that you remove in the last 2 seconds before its end time can cause a notification.
- A logout or restart can stop the watcher.
- After `ssh-add -D`, the watcher can take up to 30 seconds to stop. It stops with no notification if you removed the key before its end time.
- Keys that you add with `ssh-add` directly get no notification.
- GNOME and GPG agents can behave differently.
