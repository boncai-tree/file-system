#!/usr/bin/env bash
set -uo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

TARGET_DIR="$(realpath "$1")"
CURRENT_TIME="$(date '+%Y-%m-%d %H:%M:%S')"

TOTAL_FILES=$(find "$TARGET_DIR" -type f | wc -l)
TOP_10=$(find "$TARGET_DIR" -type f -printf '%s %p\n' | sort -rn | head -10)

LOG_SIZE=0
TEMP_SIZE=0
HIDDEN_SIZE=0
TOTAL_SIZE=0

while read -r -d '' file; do
  size=$(stat -c %s "$file")
  filename=$(basename "$file")

  TOTAL_SIZE=$((TOTAL_SIZE + size))

  [[ "$filename" == *.log ]] && LOG_SIZE=$((LOG_SIZE + size))
  [[ "$filename" == *.tmp ]] && TEMP_SIZE=$((TEMP_SIZE + size))
  [[ "$filename" == .* ]] && HIDDEN_SIZE=$((HIDDEN_SIZE + size))
done < <(find "$TARGET_DIR" -type f -print0)

echo "=== Disk Report | $CURRENT_TIME ==="
echo "Files: $TOTAL_FILES"
echo "Top-10:"

counter=1
while IFS=' ' read -r size filepath; do
  printf "  %d. %s (%s B)\n" "$counter" "$filepath" "$size"
  ((counter++))
done <<<"$TOP_10"

echo "Logs: $LOG_SIZE B"
echo "Temp: $TEMP_SIZE B"
echo "Hidden: $HIDDEN_SIZE B"
echo "--------------------------------------"
echo "Total: $TOTAL_SIZE B"
echo "======================================"
