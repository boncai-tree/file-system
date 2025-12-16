#!/usr/bin/env bash
set -euo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

BACKUP_ROOT="$HOME/Backups"

LIMIT=""
SORT_BY=""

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
    *) break ;;
  esac
done

data=""

for backup_dir in "$BACKUP_ROOT"/*/; do

  backup_name="$(basename "$backup_dir")"

  [[ "$backup_name" =~ -([0-9]{4}-[0-9]{2}-[0-9]{2})$ ]] && backup_date="${BASH_REMATCH[1]}"
  total_size=$(du -sb "$backup_dir" | cut -f1)
  file_count=$(find "$backup_dir" -type f | wc -l)
  mtime=$(stat -c %Y "$backup_dir")

  [[ -n "$data" ]] && data+=$'\n'
  data+="$backup_name|$backup_date|$total_size|$file_count|$mtime"
done

case "$SORT_BY" in
  size) data=$(echo "$data" | sort -t'|' -k3 -n -r) ;;
  time) data=$(echo "$data" | sort -t'|' -k5 -n -r) ;;
esac

[[ -n "$LIMIT" ]] && data=$(echo "$data" | head -n "$LIMIT")

format_size() {
  local size="$1"
  if [[ $size -ge 1073741824 ]]; then
    awk "BEGIN {printf \"%.2f GB\", $size/1073741824}"
  elif [[ $size -ge 1048576 ]]; then
    awk "BEGIN {printf \"%.2f MB\", $size/1048576}"
  elif [[ $size -ge 1024 ]]; then
    awk "BEGIN {printf \"%.2f KB\", $size/1024}"
  else
    echo "$size B"
  fi
}

printf "%-40s %-12s %-15s %-10s\n" "BACKUP NAME" "DATE" "SIZE" "FILES"
printf '=%.0s' {1..80}

echo "$data" | while IFS='|' read -r name date size files mtime; do
  printf "%-40s %-12s %-15s %-10s\n" "$name" "$date" "$(format_size "$size")" "$files"
done
