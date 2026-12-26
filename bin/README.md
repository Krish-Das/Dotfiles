## Script usage

- [silent](docs/silent.md): run a program detached from the terminal with no output.

### `work.sh` script

Pick a project or a worktree from `~/Work` with fzf. The script prints the path.

**Requirements:** `fd` and `fzf`.

**Setup:**

Use stow to link the script to `~/.local/bin`. Make sure the file is executable.

```sh
chmod +x work.sh
```

The script cannot change your directory. The `work` function in `functions.zsh` does this.
If you do not use that file, add this to your `.zshrc`:

```sh
work() {
  case "$1" in
    -h|--help) "$HOME/.local/bin/work.sh" "$@" ;;
    *)         cd "$("$HOME/.local/bin/work.sh" "$@")" || return 1 ;;
  esac
}
```

---

**Usage:**

| Command    | Behaviour                                                  |
| ---------- | ---------------------------------------------------------- |
| `work`     | Pick a project in `~/Work` and go to it                    |
| `work Two` | Pick `[root] Two` or a worktree in `~/Work/_worktree/Two/` |
| `work -h`  | Show help                                                  |
