#!/bin/bash
# SPDX-FileCopyrightText: 2026 Kal-thor
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Install Peek Strip for the current user (no root needed, any distro with Plasma 6).
#
#   ./install.sh            install, or update an existing install
#   ./install.sh --remove   uninstall
#
# Then right-click your panel → Add or Manage Widgets → "Peek Strip", and drag it to the end.
set -euo pipefail
ID=io.github.kal_thor.peekstrip
here=$(cd -- "$(dirname -- "$0")" && pwd)

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || fail "Run this as your normal user, not with sudo."
command -v kpackagetool6 >/dev/null || fail "kpackagetool6 not found. Peek Strip needs KDE Plasma 6."

case "${1:-}" in
    --remove)
        kpackagetool6 -t Plasma/Applet -r "$ID"
        say "Removed. Take the strip off your panel if it's still shown (it disappears after you log in again)."
        exit 0 ;;
    "") ;;
    -h|--help) sed -n '5,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) fail "Unknown option: $1 (use --remove or --help)" ;;
esac

if kpackagetool6 -t Plasma/Applet -s "$ID" >/dev/null 2>&1; then
    say "Updating Peek Strip"
    kpackagetool6 -t Plasma/Applet -u "$here/package"
    say "Updated. Restart Plasma to load the new version:  systemctl --user restart plasma-plasmashell"
else
    say "Installing Peek Strip"
    kpackagetool6 -t Plasma/Applet -i "$here/package"
    say "Installed. Right-click your panel → Add or Manage Widgets → Peek Strip, then drag it to the end."
fi
