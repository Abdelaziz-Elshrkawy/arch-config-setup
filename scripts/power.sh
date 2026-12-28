#!/bin/bash
# Waybar battery popup: pick a charge mode to toggle. Modes come from the
# kernel ideapad-laptop `charge_types` and are mutually exclusive in the
# driver: writing Fast also turns conservation (Long_Life) off, writing
# Long_Life also turns Fast off, Standard turns both off.
PWR=${BAT_SYS:-/sys/class/power_supply}
bat=""
for d in "$PWR"/BAT*; do [ -e "$d/charge_types" ] && bat=$d && break; done
[ -n "$bat" ] || exit 0
ct_file="$bat/charge_types"
cur=$(sed -n 's/.*\[\([^]]*\)\].*/\1/p' "$ct_file" 2>/dev/null)

onoff() { [ "$cur" = "$1" ] && echo ON || echo off; }
opt_cons="Conservation (Long_Life): $(onoff Long_Life)"
opt_fast="Fast charge: $(onoff Fast)"
opt_std="Standard (both off): $(onoff Standard)"

choice=$(printf '%s\n%s\n%s\n' "$opt_cons" "$opt_fast" "$opt_std" \
  | wofi --dmenu --prompt "Battery mode" --lines 3)
[ -n "$choice" ] || exit 0

case "$choice" in
  "$opt_cons") target=Long_Life; [ "$cur" = Long_Life ] && target=Standard ;;
  "$opt_fast") target=Fast;      [ "$cur" = Fast ] && target=Standard ;;
  "$opt_std")  target=Standard ;;
  *) exit 0 ;;
esac
[ "$target" = "$cur" ] && exit 0
pkexec sh -c 'printf %s "$1" > "$2"' sh "$target" "$ct_file"
