#!/bin/bash
# Install for the current user and start the service.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
command -v gdctl >/dev/null || { echo "gdctl not found: it ships with mutter 48 or newer" >&2; exit 1; }
install -Dm755 text-scale-by-monitor.sh ~/.local/bin/text-scale-by-monitor.sh
install -Dm644 text-scale-by-monitor.service ~/.config/systemd/user/text-scale-by-monitor.service
systemctl --user daemon-reload
systemctl --user enable --now text-scale-by-monitor.service
systemctl --user restart text-scale-by-monitor.service
echo "Installed. Text scaling now: $(gsettings get org.gnome.desktop.interface text-scaling-factor)"
