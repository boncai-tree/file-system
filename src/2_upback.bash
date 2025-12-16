#!/usr/bin/env bash
set -euo pipefail
# ВНИМАНИЕ: строки выше удалять нельзя!

BACKUP_ROOT="$HOME/Backups"

TARGET_DIR=""
BACKUP_VERSION=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --to)
      TARGET_DIR="$2"
      shift 2
      ;;
    *)
      [[ -z "$BACKUP_VERSION" ]] && BACKUP_VERSION="$1"
      shift
      ;;
  esac
done

BACKUP_DIR="$BACKUP_ROOT/$BACKUP_VERSION"

if [[ -n "$TARGET_DIR" ]]; then
  RESTORE_DIR="$TARGET_DIR"
else
  RESTORE_DIR="$(cat "$BACKUP_DIR/.source_path")"
fi

mkdir -p "$RESTORE_DIR"

restore_file() {
  local src_file="$1" dest_file="$2"
  mkdir -p "$(dirname "$dest_file")"

  if [[ -e "$dest_file" ]]; then
    echo "File '$dest_file' already exists."
    echo "Overwrite? [y/n] "
    read -r answer
    if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
      echo "Skipped: $dest_file"
      return 0
    fi
  fi

  cp -p "$src_file" "$dest_file"
  echo "Restored: $dest_file"
}

echo "Restoring backup '$BACKUP_VERSION' to '$RESTORE_DIR'..."

while IFS= read -r -d '' src_file <&3; do
  rel_path="${src_file#$BACKUP_DIR/}"

  [[ "$rel_path" == .versions* || "$rel_path" == "versions.tar.gz" || "$rel_path" == ".source_path" ]] && continue

  restore_file "$src_file" "$RESTORE_DIR/$rel_path"
done 3< <(find "$BACKUP_DIR" -type f -print0)

echo "Restore complete."
