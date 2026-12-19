#!/usr/bin/env bash
# Download only the pinned stable source, then apply the local enhancement.
set -euo pipefail
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-$BASE/mytv-smart-source}"
COMMIT=49f4232e961f316240721b34180ce2906017c571
if [[ -e "$DEST" ]]; then
  echo "Target already exists: $DEST. Choose a fresh path; this script never overwrites an existing project." >&2
  exit 1
fi
mkdir -p "$DEST"
git -C "$DEST" init
git -C "$DEST" remote add origin https://github.com/mytv-android/mytv-android.git
git -C "$DEST" fetch --depth=1 origin "$COMMIT"
git -C "$DEST" checkout -b smart-live FETCH_HEAD
git -C "$DEST" submodule update --init --recursive
git -C "$DEST" apply --check "$BASE/mytv-smart-live.patch"
git -C "$DEST" apply "$BASE/mytv-smart-live.patch"
printf '\nSource prepared: %s\n' "$DEST"
