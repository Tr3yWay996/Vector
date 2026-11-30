#!/usr/bin/env bash
# slime.sh - pixel art in the terminal with 24-bit colour.
# Usage: ./slime.sh [--animate]

set -u
WIDTH=16

GRID=(
  '................'
  '.....kkkkkk.....'
  '...kkllllllkk...'
  '..kllllgggggggk.'
  '.kllllgggggggggk'
  '.kllwwggggwwgggk'
  '.kllwkggggwkgggk'
  '.kgggggggggggggk'
  '.kgggkkkkkkggggk'
  '.kgggggggggggggk'
  '.kgggggggggggggk'
  '.kkkkkkkkkkkkkkk'
)

# letter -> RRGGBB  ('.' = transparent)
color_of() {
  case $1 in
    k) COLOR='1a1c2c' ;;  # outline
    g) COLOR='38b764' ;;  # body
    l) COLOR='a7f070' ;;  # highlight
    w) COLOR='f4f4f4' ;;  # eye white
    *) COLOR=''       ;;
  esac
}

hex2rgb() {  # "1a1c2c" -> R G B
  local h=$1
  R=$((16#${h:0:2})); G=$((16#${h:2:2})); B=$((16#${h:4:2}))
}

draw() {
  local rows=${#GRID[@]} y x top bot fg bg line

  for (( y = 0; y < rows; y += 2 )); do
    line=''
    for (( x = 0; x < WIDTH; x++ )); do
      top=${GRID[y]:x:1}
      if (( y + 1 < rows )); then bot=${GRID[y+1]:x:1}; else bot='.'; fi

      if [[ $top == '.' && $bot == '.' ]]; then
        line+=' '                      # fully transparent cell
        continue
      fi

      fg=$'\e[39m'; bg=$'\e[49m'       # sensible defaults
      if [[ $top != '.' ]]; then
        color_of "$top"; hex2rgb "$COLOR"
        printf -v fg '\e[38;2;%d;%d;%dm' "$R" "$G" "$B"
      fi
      if [[ $bot != '.' ]]; then
        color_of "$bot"; hex2rgb "$COLOR"
        printf -v bg '\e[48;2;%d;%d;%dm' "$R" "$G" "$B"
      fi

      line+="$fg$bg▀"                  # fg = top half, bg = bottom half
    done
    printf '%s\e[0m\n' "$line"
  done
}

lines=$(( (${#GRID[@]} + 1) / 2 ))

if [[ ${1-} == '--animate' ]]; then
  printf '\e[?25l'                                  # hide cursor
  trap 'printf "\e[0m\e[?25h\n"' EXIT
  for (( f = 0; f < 8; f++ )); do
    shift=$(( f % 2 ))
    (( shift )) && printf '\n'                      # bob down one row
    draw
    sleep 0.3
    printf '\e[%dA\e[J' $(( lines + shift ))        # rewind + clear
  done
  draw
  printf '\e[?25h'
else
  draw
fi