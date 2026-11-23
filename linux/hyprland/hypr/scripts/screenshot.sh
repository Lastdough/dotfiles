#!/usr/bin/env bash
# area | full  -> saved to ~/Pictures/Screenshots and copied to clipboard
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
case "$1" in
  area) geom=$(slurp) || exit 0; grim -g "$geom" "$file" ;;
  *)    grim "$file" ;;
esac
wl-copy < "$file"
notify-send -i "$file" "Screenshot saved" "$(basename "$file") (copied to clipboard)"
