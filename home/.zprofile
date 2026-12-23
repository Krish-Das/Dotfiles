# vim:fileencoding=utf-8:ft=zsh

[ -f "$HOME/.profile" ] && emulate sh -c '. "$HOME/.profile"'

# --- Local Secrets ---
[ -f "$HOME/.config/secrets/local.env" ] && . "$HOME/.config/secrets/local.env"
