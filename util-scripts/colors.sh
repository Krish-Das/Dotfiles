#!/usr/bin/env bash
# Print terminal color tests: 16 ANSI colors, 256-color palette, truecolor gradient.

usage() {
  cat <<EOF
Usage: ${0##*/} [OPTION]...

Print terminal color tests. With no option, print all of them.

Options:
  -a, --ansi         show the 16 ANSI colors with their SGR codes
  -p, --palette      show the 256-color palette
  -t, --truecolor    show a 24-bit gradient
  -w, --width N      gradient width (default: terminal width)
  -h, --help         show this help
EOF
}

ansi() {
  local -a rows=(
    "39:Default:49:Default:37:Light gray:47:Light gray"
    "30:Black:40:Black:90:Dark gray:100:Dark gray"
    "31:Red:41:Red:91:Light red:101:Light red"
    "32:Green:42:Green:92:Light green:102:Light green"
    "33:Yellow:43:Yellow:93:Light yellow:103:Light yellow"
    "34:Blue:44:Blue:94:Light blue:104:Light blue"
    "35:Magenta:45:Magenta:95:Light magenta:105:Light magenta"
    "36:Cyan:46:Cyan:96:Light cyan:106:Light cyan"
  )
  local row c1 n1 c2 n2 c3 n3 c4 n4
  for row in "${rows[@]}"; do
    IFS=: read -r c1 n1 c2 n2 c3 n3 c4 n4 <<<"$row"
    printf '|%03d| \e[%sm%-14s\e[m |%03d| \e[%sm%-14s\e[m |%03d| \e[%sm%-14s\e[m |%03d| \e[%sm%-14s\e[m\n' \
      "$c1" "$c1" "$n1" "$c2" "$c2" "$n2" "$c3" "$c3" "$n3" "$c4" "$c4" "$n4"
  done
}

palette() {
  local i
  for i in {0..255}; do
    printf '\e[48;5;%sm%3d\e[0m ' "$i" "$i"
    if ((i == 15 || (i > 15 && (i - 15) % 6 == 0))); then
      printf '\n'
    fi
  done
}

truecolor() {
  awk -v cols="$1" 'BEGIN {
    s = "/\\"
    for (i = 0; i < cols; i++) {
      r = 255 - i * 255 / cols
      g = i * 510 / cols
      b = i * 255 / cols
      if (g > 255) g = 510 - g
      printf "\033[48;2;%d;%d;%dm\033[38;2;%d;%d;%dm%s\033[0m", r, g, b, 255 - r, 255 - g, 255 - b, substr(s, i % 2 + 1, 1)
    }
    printf "\n"
  }'
}

main() {
  local do_ansi=0 do_palette=0 do_true=0 width=

  while (($#)); do
    case $1 in
    -a | --ansi) do_ansi=1 ;;
    -p | --palette) do_palette=1 ;;
    -t | --truecolor) do_true=1 ;;
    -w | --width)
      width=${2:-0}
      shift $(($# > 1))
      ;;
    -h | --help)
      usage
      return 0
      ;;
    *)
      printf '%s: unknown option: %s\n' "${0##*/}" "$1" >&2
      usage >&2
      return 2
      ;;
    esac
    shift
  done

  if [[ -n $width && ! $width =~ ^[1-9][0-9]*$ ]]; then
    printf '%s: invalid width: %s\n' "${0##*/}" "$width" >&2
    return 2
  fi
  : "${width:=$(tput cols 2>/dev/null || echo 80)}"

  if ((! do_ansi && ! do_palette && ! do_true)); then
    do_ansi=1 do_palette=1 do_true=1
  fi

  ((do_ansi)) && ansi
  ((do_ansi && do_palette)) && echo
  ((do_palette)) && palette
  ((do_palette && do_true || do_ansi && do_true)) && echo
  ((do_true)) && truecolor "$width"
  return 0
}

main "$@"
