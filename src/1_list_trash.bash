#!/usr/bin/env bash
set -euo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

TRASH_LOG="$HOME/.trash.log"

LIMIT=""
SORT_BY=""
GREP_PATTERN=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n)
      LIMIT="$2"
      shift 2
      ;;
    -s)
      SORT_BY="size"
      shift
      ;;
    -t)
      SORT_BY="time"
      shift
      ;;
    --grep)
      GREP_PATTERN="$2"
      shift 2
      ;;
    *) break ;;
  esac
done

# Format: original_path | link_name | inode | size | timestamp
data=$(awk -F ' \\| ' '{print $1"|"$2"|"$3"|"$4"|"$5}' "$TRASH_LOG") # -F - field separator

if [[ -n "$GREP_PATTERN" ]]; then
  data=$(echo "$data" | grep "$GREP_PATTERN" || true)
fi

case "$SORT_BY" in
  size) data=$(echo "$data" | sort -t'|' -k4 -n -r) ;;
  time) data=$(echo "$data" | sort -t'|' -k5 -r) ;;
esac

if [[ -n "$LIMIT" ]]; then
  data=$(echo "$data" | head -n "$LIMIT")
fi

printf "%-50s %-40s %-12s %-12s %-20s\n" "ORIGINAL PATH" "LINK NAME" "INODE" "SIZE" "DELETED AT"
printf '=%.0s' {1..140}

echo "$data" | while IFS='|' read -r orig link ino sz ts; do
  deleted_at="${ts//_/ }"
  printf "%-50s %-40s %-12s %-12s %-20s\n" "$orig" "$link" "$ino" "$sz" "$deleted_at"
done
