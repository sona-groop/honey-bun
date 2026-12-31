#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Carol and Josh (jhdrummer3).
# Tests the Linux files in dist/ in a private container (rootless Podman).
# Nothing touches the real screen, sound or home folder.
#   nix-shell -p podman --run 'bash tests/distro-test.sh debian:stable'
# Also tried with: ubuntu:24.04 ubuntu:latest fedora:latest archlinux:latest
set -u
cd "$(dirname "$0")/.."
case $1 in
  debian*|ubuntu*) PREP="export DEBIAN_FRONTEND=noninteractive; apt-get update -qq && apt-get install -y -qq sudo curl ca-certificates xvfb xdotool dbus >/dev/null 2>&1" ;;
  fedora*) PREP="dnf install -y -q sudo curl xorg-x11-server-Xvfb xdotool dbus-daemon findutils diffutils >/dev/null 2>&1" ;;
  archlinux*) PREP="pacman -Syu --noconfirm --needed sudo curl xorg-server-xvfb xdotool dbus diffutils >/dev/null 2>&1" ;;
  *) echo "unknown image"; exit 1 ;;
esac
podman run --rm --memory 2500m --pids-limit 600 -v "$PWD/dist:/dist:ro" -v "$PWD/tests:/tests:ro" "docker.io/library/$1" bash -c "
$PREP || { echo 'the container could not be prepared'; exit 1; }
d=/srv/gh/sona-groop/honey-bun/releases/latest/download; mkdir -p \$d; cp /dist/* \$d/
useradd -m t; echo 't ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/t
su - t -c 'bash /tests/distro-inside.sh'"
