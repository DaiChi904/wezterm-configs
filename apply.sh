#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/wezterm"
TARGET_DIR="$HOME/.config/wezterm"
TARGET_NAME="$(basename "$TARGET_DIR")"
STAGING_ROOT=''
BACKUP_ROOT=''
BACKUP_DIR=''
BACKUP_READY=0
TARGET_REPLACEMENT_STARTED=0
APPLY_COMPLETE=0

cleanup() {
  local exit_status="$1"
  local restored=0

  if [ "$APPLY_COMPLETE" -ne 1 ] && [ "$TARGET_REPLACEMENT_STARTED" -eq 1 ] && [ -d "$BACKUP_DIR" ]; then
    rm -rf "$TARGET_DIR" 2>/dev/null || true
    mkdir -p "$TARGET_DIR" 2>/dev/null || true

    if cp -R "$BACKUP_DIR/." "$TARGET_DIR" 2>/dev/null; then
      restored=1
    else
      echo "Failed to restore original directory from backup: $BACKUP_DIR" >&2
    fi
  fi

  if [ -n "$STAGING_ROOT" ] && [ -d "$STAGING_ROOT" ]; then
    rm -rf "$STAGING_ROOT"
  fi
  if [ -n "$BACKUP_ROOT" ] && [ -d "$BACKUP_ROOT" ]; then
    if [ "$BACKUP_READY" -ne 1 ] ||
      [ "$TARGET_REPLACEMENT_STARTED" -ne 1 ] ||
      [ "$APPLY_COMPLETE" -eq 1 ] ||
      [ "$restored" -eq 1 ]
    then
      rm -rf "$BACKUP_ROOT"
    else
      echo "Backup preserved at: $BACKUP_ROOT" >&2
    fi
  fi

  return "$exit_status"
}

main() {
  trap 'cleanup $?' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  if [ ! -d "$SOURCE_DIR" ]; then
    echo "Source directory not found: $SOURCE_DIR" >&2
    exit 1
  fi

  if [ ! -e "$TARGET_DIR" ]; then
    echo "Target directory does not exist: $TARGET_DIR" >&2
    exit 1
  fi

  if [ -L "$TARGET_DIR" ]; then
    echo "Target path is a symlink. Refusing to overwrite: $TARGET_DIR" >&2
    exit 1
  fi

  if [ ! -d "$TARGET_DIR" ]; then
    echo "Target path is not a directory: $TARGET_DIR" >&2
    exit 1
  fi

  STAGING_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/${TARGET_NAME}.staging.XXXXXX")"
  STAGED_DIR="$STAGING_ROOT/$TARGET_NAME"
  mkdir "$STAGED_DIR"
  cp -R "$SOURCE_DIR/." "$STAGED_DIR"

  BACKUP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/${TARGET_NAME}.backup.XXXXXX")"
  BACKUP_DIR="$BACKUP_ROOT/$TARGET_NAME"
  mkdir "$BACKUP_DIR"
  cp -R "$TARGET_DIR/." "$BACKUP_DIR"
  BACKUP_READY=1

  TARGET_REPLACEMENT_STARTED=1
  rm -rf "$TARGET_DIR"
  mkdir "$TARGET_DIR"
  cp -R "$STAGED_DIR/." "$TARGET_DIR"
  APPLY_COMPLETE=1

  echo "Applied WezTerm config to $TARGET_DIR"
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  main "$@"
fi
