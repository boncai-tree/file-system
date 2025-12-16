#!/usr/bin/env bash
set -euo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

BACKUP_ROOT="$HOME/Backups"

COMPRESS=false
CHECK_ONLY=false
SOURCE_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --compress)
      COMPRESS=true
      shift
      ;;
    --check)
      CHECK_ONLY=true
      shift
      ;;
    *)
      [[ -z "$SOURCE_DIR" ]] && SOURCE_DIR="$1"
      shift
      ;;
  esac
done

SOURCE_DIR="$(realpath "$SOURCE_DIR")"
DIR_NAME="$(basename "$SOURCE_DIR")"
TODAY="$(date +%Y-%m-%d)"
BACKUP_DIR="$BACKUP_ROOT/${DIR_NAME}-${TODAY}"
VERSIONS_DIR="$BACKUP_DIR/.versions"

NEW_FILES=() UPDATED_FILES=() SKIPPED_FILES=() CHANGED_FILES=() UNCHANGED_FILES=()

file_changed() {
  local src_file="$1" backup_file="$2"

  [[ ! -e "$backup_file" ]] && return 0

  local src_inode=$(stat -c %i "$src_file")
  local backup_inode=$(stat -c %i "$backup_file")

  [[ "$src_inode" == "$backup_inode" ]] && return 1

  local src_mtime=$(stat -c %Y "$src_file")
  local backup_mtime=$(stat -c %Y "$backup_file")
  local src_size=$(stat -c %s "$src_file")
  local backup_size=$(stat -c %s "$backup_file")

  [[ "$src_mtime" == "$backup_mtime" && "$src_size" == "$backup_size" ]] && return 1

  return 0
}

if [[ "$CHECK_ONLY" == false ]]; then
  mkdir -p "$BACKUP_DIR"
  echo "$SOURCE_DIR" >"$BACKUP_DIR/.source_path"
fi

while read -r -d '' src_file; do
  rel_path="${src_file#$SOURCE_DIR/}"
  backup_file="$BACKUP_DIR/$rel_path"
  filename="$(basename "$src_file")"

  if [[ "$CHECK_ONLY" == true ]]; then
    if [[ ! -e "$backup_file" ]]; then
      NEW_FILES+=("$filename")
    elif file_changed "$src_file" "$backup_file"; then
      CHANGED_FILES+=("$filename")
    else
      UNCHANGED_FILES+=("$filename")
    fi
  else
    if [[ ! -e "$backup_file" ]]; then
      mkdir -p "$(dirname "$backup_file")"
      cp -p "$src_file" "$backup_file"
      NEW_FILES+=("$filename")
    elif file_changed "$src_file" "$backup_file"; then
      mkdir -p "$VERSIONS_DIR"
      timestamp="$(date +%Y-%m-%d_%H-%M-%S)"
      version_path="$VERSIONS_DIR/${rel_path}@${timestamp}"
      mkdir -p "$(dirname "$version_path")"
      mv "$backup_file" "$version_path"
      cp -p "$src_file" "$backup_file"
      UPDATED_FILES+=("$filename")
    else
      SKIPPED_FILES+=("$filename")
    fi
  fi
done < <(find "$SOURCE_DIR" -type f -print0)

if [[ "$COMPRESS" == true && "$CHECK_ONLY" == false && -d "$VERSIONS_DIR" ]]; then
  cd "$BACKUP_DIR"
  if [[ -f "versions.tar.gz" ]]; then
    gunzip versions.tar.gz
    tar -rf versions.tar .versions
    gzip versions.tar
  else
    tar -czf versions.tar.gz .versions
  fi
  rm -rf .versions
fi

if [[ "$CHECK_ONLY" == true ]]; then
  [[ ${#CHANGED_FILES[@]} -gt 0 ]] && echo "Changed: $(
    IFS=,
    echo "${CHANGED_FILES[*]}"
  )"
  [[ ${#NEW_FILES[@]} -gt 0 ]] && echo "New: $(
    IFS=,
    echo "${NEW_FILES[*]}"
  )"
  [[ ${#UNCHANGED_FILES[@]} -gt 0 ]] && echo "Unchanged: $(
    IFS=,
    echo "${UNCHANGED_FILES[*]}"
  )"
else
  echo "=== Backup | $TODAY ==="
  [[ ${#NEW_FILES[@]} -gt 0 ]] && echo "New: $(
    IFS=,
    echo "${NEW_FILES[*]}"
  )"
  [[ ${#UPDATED_FILES[@]} -gt 0 ]] && echo "Updated: $(
    IFS=,
    echo "${UPDATED_FILES[*]}"
  )"
  [[ ${#SKIPPED_FILES[@]} -gt 0 ]] && echo "Skipped: $(
    IFS=,
    echo "${SKIPPED_FILES[*]}"
  )"
  echo "---------------------------"
  echo "Summary: added ${#NEW_FILES[@]}, updated ${#UPDATED_FILES[@]}, skipped ${#SKIPPED_FILES[@]}"
  echo "==========================="
fi
