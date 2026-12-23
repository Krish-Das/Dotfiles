#!/usr/bin/env zsh
# vim:fileencoding=utf-8:ft=zsh

_has()  { command -v "$1" >/dev/null 2>&1; }
_warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
_err()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; }

ls() {
  if _has eza; then
    eza --group-directories-first "$@"
  else
    _warn "eza is not installed; using ls"
    command ls "$@"
  fi
}

tree() {
  if _has eza; then
    eza -T "$@"
  else
    _warn "eza is not installed; using ls"
    command ls "$@"
  fi
}

# Search for a package in the pacman repos and the AUR
S() {
  local pkg="$1"

  if [[ -z $pkg ]]; then
    _err "usage: S <package>"
    return 1
  fi

  echo "Searching in pacman repositories:"
  pacman -Ss -- "$pkg"

  echo
  if _has yay; then
    echo "Searching in AUR (via yay):"
    yay -Ss -- "$pkg"
  else
    _warn "yay is not installed; skipping AUR search"
  fi
}

# Load bun completions on demand
buncomp() {
  local file="${BUN_INSTALL:-$HOME/.bun}/_bun"
  [[ -s $file ]] && . "$file"
}

# Edit a dotfile, chosen with fzf
conf() {
  local dir="$HOME/dots" file
  file=$(fd --type f --hidden --no-ignore --exclude .git --exclude node_modules \
    --base-directory "$dir" . |
    fzf --cycle) || return

  if [[ -n $file ]]; then
    "${EDITOR:-vi}" "$dir/$file"
  else
    echo "No file selected." >&2
    return 1
  fi
}

# Cache the SSH key for N seconds (default: 3600)
ssh-cache() {
  local ttl="${1:-3600}"
  local key="$HOME/.ssh/id_ed25519"

  if ssh-add -t "$ttl" "$key" 2>/dev/null; then
    printf '\033[32mCached SSH key for %s seconds.\033[0m\n' "$ttl"
  else
    printf '\033[31mCould not cache SSH key: %s\033[0m\n' "$key" >&2
    return 1
  fi
}

# rsyncr [rsync opts] SRC... DEST
# Run rsync and retry after a dropped connection.
rsyncr() {
  if (( $# < 2 )); then
    _err "usage: rsyncr [rsync opts] SRC... DEST"
    return 2
  fi

  local rc
  while true; do
    rsync -ah --partial-dir=.rsync-partial --timeout=60 --no-inc-recursive \
      --info=progress2,stats2 --itemize-changes --protect-args \
      -e 'ssh -o ServerAliveInterval=15 -o ServerAliveCountMax=4' "$@"
    rc=$?
    case $rc in
      10 | 12 | 30 | 35 | 255)
        _warn "connection lost (exit $rc), retry in 5 s"
        sleep 5
        ;;
      *) return $rc ;;
    esac
  done
}

# Open a project
work() {
  local script="$HOME/.local/bin/work.sh"

  case "$1" in
    -h | --help) "$script" "$@" ;;
    *) cd "$("$script" "$@")" || return 1 ;;
  esac
}

# Run a command in the background with no output
silent() {
  if ! (( $+commands[$1] + $+functions[$1] + $+aliases[$1] + $+builtins[$1] )); then
    printf '\033[31mError: %s is not a valid command.\033[0m\n' "$1" >&2
    return 127
  fi

  "$@" >/dev/null 2>&1 &
  local pid=$!
  disown "$pid"
  printf '\033[32mRan %s in background silently (PID: %d).\033[0m\n' "$*" "$pid"
}
(( $+functions[compdef] )) && compdef _precommand silent # tab completion

# pks [-a] [query...]
# Fuzzy-browse package info. Read-only, no sudo, never installs.
#   -a  include AUR (paru or yay)
# Selected names go to stdout, one per line.
# Exit: 0 selected, 1 no match / listing failed, 2 bad option, 127 missing dep, 130 cancelled.
function pks {
  emulate -L zsh
  local OPTIND=1 OPTARG opt helper=
  local -i use_aur=0
  local -a st

  while getopts ':ah' opt; do
    case $opt in
      a) use_aur=1 ;;
      h) print -r -- 'usage: pks [-a] [query...]   -a: include AUR'; return 0 ;;
      *) print -u2 -r -- "pks: invalid option: -$OPTARG"; return 2 ;;
    esac
  done
  shift $(( OPTIND - 1 ))

  (( $+commands[pacman] )) || { print -u2 'pks: pacman not found'; return 127 }
  (( $+commands[fzf]    )) || { print -u2 'pks: fzf not found';    return 127 }

  if (( use_aur )); then
    if   (( $+commands[paru] )); then helper=paru
    elif (( $+commands[yay]  )); then helper=yay
    else print -u2 'pks: -a needs paru or yay'; return 127
    fi
  fi

  {
    pacman -Slq || return
    if (( use_aur )); then "$helper" --aur -Slq; fi
  } | fzf --multi \
          --layout=reverse \
          --query "$*" \
          --preview "${helper:-pacman} --color always -Si {1}" \
          --preview-window 'right,70%,wrap' \
          --bind 'alt-p:toggle-preview,alt-j:preview-down,alt-k:preview-up'
  st=( $pipestatus )

  # 141 = lister got SIGPIPE because fzf exited first (normal)
  (( st[1] != 0 && st[1] != 141 )) && { print -u2 "pks: package listing failed (exit $st[1])"; return 1 }
  return $st[2]
}
