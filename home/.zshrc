# vim:fileencoding=utf-8:ft=zsh

# Profile startup: uncomment this line and the zprof line at the end
# zmodload zsh/zprof

# --- Bootstrap ---
# Plugin manager (zap)
[ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ] && . "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh"

# --- History ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=1000000
SAVEHIST=1000000

setopt hist_ignore_all_dups   # delete old event when a new one is a duplicate
setopt hist_ignore_space      # skip events that start with a space
setopt hist_save_no_dups      # no duplicates in the history file
setopt hist_verify            # show expanded history before running
setopt inc_append_history     # write to file immediately
setopt share_history          # share history between terminals

# --- Shell options ---
setopt autocd                 # cd by typing the directory name
setopt interactivecomments    # allow # comments in interactive shell

# --- Tools ---
fzf_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/fzf.zsh"
if (( $+commands[fzf] )); then
  if [[ ! -s $fzf_cache || $commands[fzf] -nt $fzf_cache ]]; then
    mkdir -p "${fzf_cache:h}" && fzf --zsh >| "$fzf_cache"
  fi
  source "$fzf_cache"
fi
# eval "$(starship init zsh)"

zsh_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
[ -f "$zsh_dir/prompt.zsh" ] && . "$zsh_dir/prompt.zsh"
[ -f "$zsh_dir/aliases.zsh" ] && . "$zsh_dir/aliases.zsh"
[ -f "$zsh_dir/functions.zsh" ] && . "$zsh_dir/functions.zsh"

# --- Completion ---
# Set zstyle before compinit. Run compinit once, before fzf-tab.
zstyle ':completion:*' menu no
eval "$(dircolors -b)"
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qNmh+24) ]]; then
  compinit
else
  compinit -C
fi
compdef _precommand silent

# --- Plugins ---
# zsh-syntax-highlighting must load after other plugins that bind widgets
plug "zsh-users/zsh-autosuggestions"
plug "zap-zsh/vim"
plug "zsh-users/zsh-history-substring-search"
plug "Aloxaf/fzf-tab"
plug "zsh-users/zsh-syntax-highlighting"

# --- Keybindings ---
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

# Profile output: uncomment to write to /tmp/zprof_dump
# zprof >/tmp/zprof_dump
