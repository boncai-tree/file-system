#!/usr/bin/env bash
set -euo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

WATCH_DIR="$1"

if [[ ! -d "$WATCH_DIR" ]]; then
  echo "Error: Directory '$WATCH_DIR' does not exist" >&2
  exit 1
fi

OUTPUT_FILE="${2:-}"

log_event() {
  local filepath="$1"
  local event="$2"
  local timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
  local output="[$timestamp] $filepath $event"
  if [[ -n "$OUTPUT_FILE" ]]; then
    echo "$output" >>"$OUTPUT_FILE"
  else
    echo "$output"
  fi
}

# -m (--monitor) - непрерывный мониторинг
# -r (--recursive) - рекурсивно мониторим поддиректории
# -e (--event) - список событий для отслеживания
# %w - путь, %f - имя файла, %e - событие
inotifywait -m -r -e create -e delete -e modify -e move \
  --format '%w%f %e' "$WATCH_DIR" |
  while read -r filepath event; do
    case "$event" in
      CREATE)
        log_event "$filepath" "CREATED"
        ;;
      DELETE)
        log_event "$filepath" "DELETED"
        ;;
      MODIFY)
        log_event "$filepath" "MODIFIED"
        ;;
      MOVED_FROM)
        log_event "$filepath" "MOVED_FROM"
        ;;
      MOVED_TO)
        log_event "$filepath" "MOVED_TO"
        ;;
    esac
  done
