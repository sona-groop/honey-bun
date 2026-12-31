#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Honey Bun for Linux: install it for your user, with a menu entry.
# Copyright (C) 2026 Carol and Josh (jhdrummer3).
#
# From a copy of the source:   bash scripts/build-linux.sh
#
# With Nix (Sona, NixOS) it builds with Nix and adds it to your Nix profile.
# Elsewhere (Arch, Debian, Ubuntu, Fedora) it installs what the app needs with the
# system's own package manager, asking for your password with sudo only when something
# is missing. Then it copies the app into ~/.local/share/honey-bun-program.
# Your shared folders and settings are not touched.
set -euo pipefail

REPO=sona-groop/honey-bun
APP=honey-bun
DATA=${XDG_DATA_HOME:-$HOME/.local/share}
BIN=$HOME/.local/bin
say() { printf '%s\n' "$*"; }
die() { say "Error: $*" >&2; exit 1; }
[ "$(uname -s)" = Linux ] || die "this script is for Linux. Windows has HoneyBun-Setup.exe on the GitHub release page."

# Run from a copy of the source? Then install that copy; else download it.
HERE=$(dirname "${BASH_SOURCE[0]:-/nonexistent/x}")
if [ -f "$HERE/../honey_bun/app.py" ]; then
  SRC=$(cd "$HERE/.." && pwd)
else
  WORK=$(mktemp -d "${TMPDIR:-/tmp}/$APP-build.XXXXXX")
  trap 'rm -rf "${WORK:?}"' EXIT
  say "Downloading Honey Bun from GitHub."
  curl -fsSL --retry 3 "https://github.com/$REPO/archive/refs/heads/main.tar.gz" | tar xz -C "$WORK"
  SRC=$(echo "$WORK"/*/); SRC=${SRC%/}
fi

if command -v nix-build >/dev/null && [ -z "${APP_NO_NIX:-}" ]; then
  say "Nix found. Building with Nix. This can take a few minutes."
  OUT=$(nix-build -Q "$SRC" --no-out-link)
  NIX="nix --extra-experimental-features nix-command"
  if [ -f "$HOME/.nix-profile/manifest.json" ] && command -v nix >/dev/null; then
    $NIX profile remove "$APP" >/dev/null 2>&1 || true
    $NIX profile add "$OUT" 2>/dev/null || $NIX profile install "$OUT"
  else
    nix-env -i "$OUT" >/dev/null
  fi
  say "Installed. Open Honey Bun from the menu, or run: $APP"
  exit 0
fi

family=$( [ -r /etc/os-release ] && . /etc/os-release; echo " ${ID:-} ${ID_LIKE:-} " )
SU=none
# install_packages "arch names" "debian names" "fedora names"
# It asks for the password only when there is a terminal to type it in, so Daily Updater never waits.
install_packages() {
  local pkgs
  case $family in
    *" arch "*) pkgs=$1 ;;
    *" debian "*|*" ubuntu "*) pkgs=$2 ;;
    *" fedora "*|*" rhel "*) pkgs=$3 ;;
    *) say "This Linux is not one this script knows. Please install these, or what they are called here: $2"; return 0 ;;
  esac
  say "Honey Bun needs these programs from your system's packages: $pkgs"
  if [ "$SU" = none ]; then
    if [ "$(id -u)" = 0 ]; then SU=""
    elif { true </dev/tty; } 2>/dev/null; then say "Installing them needs your password."; SU=sudo
    else SU="sudo -n"; fi
  fi
  # shellcheck disable=SC2086
  case $family in
    *" arch "*) $SU pacman -S --needed --noconfirm $pkgs 2>/dev/null || $SU pacman -Sy --needed --noconfirm $pkgs ;;
    *" debian "*|*" ubuntu "*) $SU apt-get update -qq || true; $SU env DEBIAN_FRONTEND=noninteractive apt-get install -y $pkgs ;;
    *) $SU dnf install -y $pkgs ;;
  esac || say "They could not be installed by this script."
}
have() { command -v "$1" >/dev/null 2>&1; }

python_ok() {
  have python3 && python3 -c 'import gi, sqlite3, wx
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk' >/dev/null 2>&1
}
# wxPython makes the window, spd-say speaks, pw-play plays, xdg-utils opens files and mail.
if ! python_ok || ! have spd-say || ! have pw-play || ! have xdg-open; then
  install_packages "python python-wxpython python-gobject gtk3 speech-dispatcher pipewire-audio xdg-utils" \
    "python3 python3-wxgtk4.0 python3-gi gir1.2-gtk-3.0 speech-dispatcher pipewire-bin xdg-utils" \
    "python3 python3-wxpython4 python3-gobject gtk3 speech-dispatcher speech-dispatcher-utils pipewire-utils xdg-utils"
fi
python_ok || die "Python with wxPython and GTK 3 is missing. Install it, then run this again."
have spd-say || say "Note: spd-say is missing, so Honey Bun cannot speak its messages."
have pw-play || say "Note: pw-play is missing, so Honey Bun plays no sounds."

D=$DATA/$APP-program
say "Installing into $D."
rm -rf "${D:?}.new"
mkdir -p "$D.new" "$BIN" "$DATA/applications"
cp -r "$SRC/honey_bun" "$SRC/data" "$SRC/LICENSE" "$D.new/"
rm -rf "${D:?}"; mv "$D.new" "$D"
# These may be links: --remove-destination never writes through a link.
cat > "$D/start" <<SH
#!/bin/sh
HONEY_BUN_COMMAND="$BIN/$APP"; export HONEY_BUN_COMMAND
exec python3 "$D/honey_bun/__main__.py" "\$@"
SH
cat > "$D/start-server" <<SH
#!/bin/sh
exec python3 "$D/honey_bun/server.py" "\$@"
SH
cp --remove-destination "$D/start" "$BIN/$APP"
cp --remove-destination "$D/start-server" "$BIN/$APP-server"
chmod +x "$BIN/$APP-server"
chmod +x "$BIN/$APP"
sed "s|^Exec=.*|Exec=$BIN/$APP|" "$D/data/honey-bun.desktop" > "$DATA/applications/honey-bun.desktop"
if have update-desktop-database; then update-desktop-database "$DATA/applications" 2>/dev/null || true; fi
say "Installed. Open Honey Bun from the menu, or run: $BIN/$APP"
case ":$PATH:" in *":$BIN:"*) ;; *) say "Note: $BIN is not on your PATH, so use the menu or the full path above." ;; esac
