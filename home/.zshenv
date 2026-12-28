# vim:fileencoding=utf-8:ft=zsh

# Read by every zsh, including non-interactive shells.
zsh_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
[ -f "$zsh_dir/exports.zsh" ] && . "$zsh_dir/exports.zsh"
