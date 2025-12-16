#!/usr/bin/env bash
set -euo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

TRASH_DIR="$HOME/.trash"
TRASH_LOG="$HOME/.trash.log"

VERBOSE=false
PROMPT=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    -v)
      VERBOSE=true
      shift
      ;;
    -p)
      PROMPT=true
      shift
      ;;
    *)
      break
      ;;
  esac
done

log() {
  [[ "$VERBOSE" == true ]] && echo "$1" || true
}

# Create trash directory if not exists
if [[ ! -d "$TRASH_DIR" ]]; then
  mkdir -p "$TRASH_DIR"
  log "Created trash directory: $TRASH_DIR"
fi

# Create trash log file if not exists
if [[ ! -f "$TRASH_LOG" ]]; then
  touch "$TRASH_LOG"
  log "Created trash log: $TRASH_LOG"
fi

# Process each file
for file in "$@"; do
  # Check if it's a regular file
  if [[ ! -f "$file" ]]; then
    echo "Warning: '$file' is not a regular file, skipping" >&2
    continue
  fi

  original_path="$(realpath "$file")"

  # Prompt for confirmation if -p flag is set
  if [[ "$PROMPT" == true ]]; then
    echo "Delete '$original_path'? [y/n] "
    read -r answer
    if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
      log "Skipped: $original_path"
      continue
    fi
  fi

  file_name="$(basename "$file")"
  timestamp="$(date +%Y-%m-%d_%H-%M-%S)"
  inode="$(stat -c %i "$original_path")"
  size="$(stat -c %s "$original_path")"

  link_name="${file_name}@${timestamp}@${inode}"
  link_path="$TRASH_DIR/$link_name"

  log "Processing: $original_path"
  log "  inode: $inode, size: $size"

  # Create hard link in trash
  if ln "$original_path" "$link_path"; then
    log "  Created hard link: $link_path"
  else
    # If hard link fails (e.g., cross-device), copy the file
    cp "$original_path" "$link_path"
    log "  Copied file to: $link_path (hard link failed)"
  fi

  # Add entry to log
  echo "$original_path | $link_name | $inode | $size | $timestamp" >>"$TRASH_LOG"
  log "  Logged to: $TRASH_LOG"

  # Remove original file
  rm "$original_path"
  log "  Removed original: $original_path"
done
