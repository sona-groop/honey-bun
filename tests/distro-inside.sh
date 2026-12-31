#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Carol and Josh (jhdrummer3).
# Run by distro-test.sh, inside a container, as an ordinary user. Never by hand.
[ -d /srv/gh ] && [ "$(id -un)" = t ] || exit 1
bad=0; ok() { if [ "$2" = 0 ]; then echo "ok: $1"; else echo "FAILED: $1"; bad=1; fi; }
Xvfb :5 -screen 0 1100x800x24 -nolisten tcp >/dev/null 2>&1 & sleep 2
export DISPLAY=:5 NO_AT_BRIDGE=1 GDK_BACKEND=x11
INSTALLER_GITHUB=file:///srv/gh bash /dist/HoneyBun-Linux-Installer.sh > ~/install.log 2>&1; r=$?; ok "the installer" $r; [ $r = 0 ] || tail -20 ~/install.log
grep -E '^(Note|Error|They could|The voices|The natural|Installed)' ~/install.log
B=~/.local/bin/honey-bun
grep -qx "Exec=$B" ~/.local/share/applications/honey-bun.desktop; ok "the menu entry" $?
window() {   # the window opens; then stop only what was started here
  dbus-run-session -- bash -c '"$0" & p=$!; for i in $(seq 60); do xdotool search --name "Honey Bun" >/dev/null 2>&1 && { kill $p; exit 0; }; sleep 0.5; done; kill $p; exit 1' "$1" > ~/window.log 2>&1
}
window "$B"; r=$?; ok "the installed app opens its window" $r; [ $r = 0 ] || tail -15 ~/window.log
# The unpacked download, started through a link, as Daily Updater does.
mkdir ~/u && tar xzf /dist/HoneyBun-Linux.tar.gz -C ~/u && ln -s ~/u/HoneyBun/honey-bun ~/link
window ~/link; r=$?; ok "the unpacked download opens its window" $r; [ $r = 0 ] || tail -15 ~/window.log
cd ~/u/HoneyBun && timeout 300 bash tests/run.sh > ~/tests.log 2>&1; r=$?; ok "the server and sync tests" $r; tail -5 ~/tests.log
exit $bad
