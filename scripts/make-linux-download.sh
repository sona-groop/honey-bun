#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Carol and Josh (jhdrummer3).
# Builds the Linux files for a release: dist/HoneyBun-Linux.tar.gz and dist/HoneyBun-Linux-Installer.sh
#   bash scripts/make-linux-download.sh [COMMIT]     (default: HEAD)
# The starter "honey-bun" at the top of the download starts the app.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=dist; mkdir -p "$OUT"
W=$(mktemp -d); trap 'rm -rf "${W:?}"' EXIT
git archive --prefix=HoneyBun/ "${1:-HEAD}" | tar x -C "$W"
# Only the starter and the .sh scripts may be marked as programs.
find "$W/HoneyBun" -type f -exec chmod a-x {} +
chmod +x "$W/HoneyBun/honey-bun"
find "$W/HoneyBun" -name '*.sh' -exec chmod +x {} +
tar czf "$OUT/HoneyBun-Linux.tar.gz" --owner=0 --group=0 --sort=name -C "$W" HoneyBun
cp "$W/HoneyBun/scripts/linux-installer.sh" "$OUT/HoneyBun-Linux-Installer.sh"
ls -l "$OUT"
