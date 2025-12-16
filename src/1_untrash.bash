#!/usr/bin/env bash
set -euo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

TRASH_DIR="$HOME/.trash"
TRASH_LOG="$HOME/.trash.log"
RESTORE_LOST="$HOME/restore-lost"

MODE="ignore"
TARGET_DIR=""
PATTERN=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ignore)
      MODE="ignore"
      shift
      ;;
    --overwrite)
      MODE="overwrite"
      shift
      ;;
    --unique)
      MODE="unique"
      shift
      ;;
    --to)
      TARGET_DIR="$2"
      shift 2
      ;;
    *)
      [[ -z "$PATTERN" ]] && PATTERN="$1"
      shift
      ;;
  esac
done

generate_unique_name() {
  local dir="$1"
  local filename="$2"
  local base="${filename%.*}"
  local ext="${filename##*.}"
  local counter=1

  [[ "$base" == "$filename" ]] && ext=""

  while true; do
    if [[ -n "$ext" ]]; then
      new_name="${base}(${counter}).${ext}"
    else
      new_name="${filename}(${counter})"
    fi
    [[ ! -e "$dir/$new_name" ]] && {
      echo "$new_name"
      return
    }
    ((counter++))
  done
}

restore_file() {
  local original_path="$1" link_name="$2"
  local link_path="$TRASH_DIR/$link_name"

  local dest_dir
  if [[ -n "$TARGET_DIR" ]]; then
    dest_dir="$TARGET_DIR"
  else
    dest_dir="$(dirname "$original_path")"
  fi

  if [[ ! -d "$dest_dir" ]]; then
    [[ -n "$TARGET_DIR" ]] && mkdir -p "$dest_dir" || {
      dest_dir="$RESTORE_LOST"
      mkdir -p "$dest_dir"
    }
  fi

  local filename="$(basename "$original_path")"
  local dest_path="$dest_dir/$filename"

  if [[ -e "$dest_path" ]]; then
    case "$MODE" in
      ignore)
        echo "Cannot restore: '$dest_path' already exists"
        return 0
        ;;
      overwrite) rm -f "$dest_path" ;;
      unique)
        filename=$(generate_unique_name "$dest_dir" "$filename")
        dest_path="$dest_dir/$filename"
        ;;
    esac
  fi

  cp "$link_path" "$dest_path"
  rm "$link_path"

  local temp_log=$(mktemp)
  grep -v "^$original_path | $link_name |" "$TRASH_LOG" >"$temp_log" || true
  mv "$temp_log" "$TRASH_LOG"

  echo "Restored: $dest_path"
}

while IFS='|' read -r original_path link_name inode size timestamp <&3 || [[ -n "$original_path" ]]; do
  original_path="${original_path%% }"
  original_path="${original_path## }"
  link_name="${link_name%% }"
  link_name="${link_name## }"
  timestamp="${timestamp%% }"
  timestamp="${timestamp## }"

  filename="$(basename "$original_path")"

  if [[ "$filename" == $PATTERN ]] || [[ "$original_path" == *"$PATTERN"* ]]; then
    deleted_at="${timestamp:0:10} ${timestamp:11:2}:${timestamp:14:2}"

    echo "Found: $original_path (deleted at $deleted_at)"
    echo "Restore? [y/n] "
    read -r answer

    [[ "$answer" == "y" || "$answer" == "Y" ]] && restore_file "$original_path" "$link_name"
  fi
done 3<"$TRASH_LOG"
