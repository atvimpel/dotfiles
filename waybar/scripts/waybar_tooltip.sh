# Shared tooltip look for the waybar bash scripts in this folder. Source it.
# Every tooltip is a card: a big hero value (tinted by state), a label under it,
# faint sublines, an optional bar, then a small faint footer. No rules or borders.
# Bars fill from the left.

TT_BAR_CELLS=10
TT_FOOT_SEP="   ·   "

# Colours from the Material palette in theme.css (matugen), falling back to colors.css.
# Parsed at source time so they track theme changes automatically.
TT_THEME="$HOME/.config/waybar/theme.css"
TT_COLORS="$HOME/.config/waybar/colors.css"

theme_get() {
  local name="$1" path
  local val=""
  for path in "$TT_THEME" "$TT_COLORS"; do
    [ -f "$path" ] || continue
    val="$(grep -E "^@define-color[[:space:]]+${name}[[:space:]]+" "$path" \
           | head -1 | awk '{print $3}' | tr -d ';')"
    [ -n "$val" ] && break
  done
  printf '%s' "$val"
}

TT_OK="#8ad0ef"
TT_WARN="#2e2d4d"
TT_ALERT="#ffb4ab"
[ -n "$(theme_get primary)" ] && TT_OK="$(theme_get primary)"
[ -n "$(theme_get error)" ] && TT_ALERT="$(theme_get error)"
[ -n "$(theme_get on_tertiary)" ] && TT_WARN="$(theme_get on_tertiary)"

# Slightly brighter than the matugen palette, for both files.
brighten() {
  local hex="$1" factor=115
  hex="${hex#\#}"
  [ ${#hex} -eq 3 ] && hex="${hex:0:1}${hex:0:1}${hex:1:1}${hex:1:1}${hex:2:1}${hex:2:1}"
  local r=$((16#${hex:0:2}))
  local g=$((16#${hex:2:2}))
  local b=$((16#${hex:4:2}))
  r=$(( r * factor / 100 )); [ $r -gt 255 ] && r=255
  g=$(( g * factor / 100 )); [ $g -gt 255 ] && g=255
  b=$(( b * factor / 100 )); [ $b -gt 255 ] && b=255
  printf '#%02x%02x%02x' "$r" "$g" "$b"
}

TT_OK="$(brighten "$TT_OK")"
TT_WARN="$(brighten "$TT_WARN")"
TT_ALERT="$(brighten "$TT_ALERT")"

tt_esc() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

# tt_hero VALUE [COLOR]
tt_hero() {
  local tint=""
  [ -n "$2" ] && tint=" foreground='$2' background='$2' bgalpha='18%'"
  printf "<span size='xx-large' weight='bold'%s>%s</span>" "$tint" "$(tt_esc "$1")"
}

tt_head() { printf "<span size='large' weight='bold'>%s</span>" "$(tt_esc "$1")"; }
tt_sub()  { printf "<span alpha='75%%'>%s</span>" "$(tt_esc "$1")"; }
tt_dot()  { printf "<span foreground='%s'>●</span> " "$1"; }

tt_footer() {
  local out="" item
  for item in "$@"; do
    [ -z "$item" ] && continue
    [ -n "$out" ] && out+="$TT_FOOT_SEP"
    out+="$(tt_esc "$item")"
  done
  [ -n "$out" ] && printf "<span alpha='45%%' size='small'>%s</span>" "$out"
}

tt_bar() {
  local filled=$1 total=${2:-$TT_BAR_CELLS} off="" on="" i
  ((filled < 0)) && filled=0
  ((filled > total)) && filled=$total
  for ((i = filled; i < total; i++)); do off+="━"; done
  for ((i = 0; i < filled; i++)); do on+="━"; done
  if [ -n "$off" ]; then
    printf "<span alpha='25%%'>%s</span>%s" "$off" "$on"
  else
    printf '%s' "$on"
  fi
}

# Joins lines with a literal \n, which is valid inside the JSON string.
tt_join() {
  local out="" line first=1
  for line in "$@"; do
    if ((first)); then first=0; else out+='\n'; fi
    out+="$line"
  done
  printf '%s' "$out"
}

# text must already be JSON-safe; tooltip comes from tt_join.
tt_emit() {
  printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' "$1" "$2" "$3"
}
