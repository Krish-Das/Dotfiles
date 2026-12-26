# silent

Run a program detached from the terminal with no output. If the program fails within about half a second, `silent` prints its output and exits with the program's status.

The script is [`bin/silent`](../silent).

## Requirements

- POSIX shell (`sh`)
- `setsid`, `timeout`, and `mktemp`

## Install

This repo uses stow. From the repo root:

```sh
cd ~/dots/bin && stow bin
```

The script links to `~/.local/bin/silent`. Make sure `~/.local/bin` is in your `PATH`.

## Usage

```sh
silent command [args...]
```

Examples:

```sh
silent footclient
silent qs -p /path/to/config
```

## Optional tab completion

```sh
# ~/.zshrc, after compinit
compdef _precommand silent

# ~/.bashrc, needs the bash-completion package
complete -F _command silent
```

## Behavior and caveats

- On success, `silent` prints nothing.
- It waits about half a second to catch early failures.
- If the program fails within that window, `silent` prints the captured output to stderr and exits with the program's status.
- If the program is still running after that window, `silent` exits 0 and leaves it running.
- Output is kept for 1 second, then discarded. It does not fill the disk.
- While a program runs, a small `sh` helper and a `cat` process may appear alongside it. Leave them running.
- The program runs in its own session with no controlling terminal.
- Exit status is `2` for missing arguments, `127` for a missing command, `1` if launch cannot be confirmed, or the program's own status for an early failure.
