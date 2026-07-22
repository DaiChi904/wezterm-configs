#!/usr/bin/env bash

set -euo pipefail

TEST_DIR="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$TEST_DIR")"

source "$REPO_DIR/apply.sh"

TEST_TMP_BASE="${TMPDIR:-/tmp}"
TEST_TMP_BASE="${TEST_TMP_BASE%/}"
TEST_ROOT="$(mktemp -d "$TEST_TMP_BASE/wezterm-apply-test.XXXXXX")"

remove_test_root() {
  case "$TEST_ROOT" in
    "$TEST_TMP_BASE"/wezterm-apply-test.*) rm -rf "$TEST_ROOT" ;;
    *) echo "Refusing to remove unexpected test path: $TEST_ROOT" >&2 ;;
  esac
}

trap remove_test_root EXIT

assert_matches() {
  local actual="$1"
  local expected="$2"

  if ! cmp -s "$actual" "$expected"; then
    echo "Expected $actual to match $expected" >&2
    exit 1
  fi
}

assert_missing() {
  local path="$1"

  if [ -e "$path" ]; then
    echo "Expected path to be removed: $path" >&2
    exit 1
  fi
}

INCOMPLETE_ROOT="$TEST_ROOT/incomplete-backup"
TARGET_DIR="$INCOMPLETE_ROOT/target"
BACKUP_ROOT="$INCOMPLETE_ROOT/backup"
BACKUP_DIR="$BACKUP_ROOT/wezterm"
STAGING_ROOT=''
BACKUP_READY=0
TARGET_REPLACEMENT_STARTED=0
APPLY_COMPLETE=0

mkdir -p "$TARGET_DIR" "$BACKUP_DIR"
cp "$REPO_DIR/.gitignore" "$TARGET_DIR/config"
cp "$REPO_DIR/Makefile" "$BACKUP_DIR/config"

cleanup 0

assert_matches "$TARGET_DIR/config" "$REPO_DIR/.gitignore"
assert_missing "$BACKUP_ROOT"

UNTOUCHED_ROOT="$TEST_ROOT/untouched-target"
TARGET_DIR="$UNTOUCHED_ROOT/target"
BACKUP_ROOT="$UNTOUCHED_ROOT/backup"
BACKUP_DIR="$BACKUP_ROOT/wezterm"
STAGING_ROOT=''
BACKUP_READY=1
TARGET_REPLACEMENT_STARTED=0
APPLY_COMPLETE=0

mkdir -p "$TARGET_DIR" "$BACKUP_DIR"
cp "$REPO_DIR/.gitignore" "$TARGET_DIR/config"
cp "$REPO_DIR/Makefile" "$BACKUP_DIR/config"

cleanup 0

assert_matches "$TARGET_DIR/config" "$REPO_DIR/.gitignore"
assert_missing "$BACKUP_ROOT"

RESTORE_ROOT="$TEST_ROOT/restore-target"
TARGET_DIR="$RESTORE_ROOT/target"
BACKUP_ROOT="$RESTORE_ROOT/backup"
BACKUP_DIR="$BACKUP_ROOT/wezterm"
STAGING_ROOT="$RESTORE_ROOT/staging"
BACKUP_READY=1
TARGET_REPLACEMENT_STARTED=1
APPLY_COMPLETE=0

mkdir -p "$TARGET_DIR" "$BACKUP_DIR" "$STAGING_ROOT"
cp "$REPO_DIR/Makefile" "$TARGET_DIR/config"
cp "$REPO_DIR/.gitignore" "$BACKUP_DIR/config"

cleanup 0

assert_matches "$TARGET_DIR/config" "$REPO_DIR/.gitignore"
assert_missing "$BACKUP_ROOT"
assert_missing "$STAGING_ROOT"
