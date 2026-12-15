#!/bin/bash
# Stop the service and remove the installed files. The current text scaling stays as it is.
set -uo pipefail
systemctl --user disable --now text-scale-by-monitor.service 2>/dev/null
rm -f ~/.local/bin/text-scale-by-monitor.sh ~/.config/systemd/user/text-scale-by-monitor.service
systemctl --user daemon-reload
echo "Removed. Reset the text size with: gsettings reset org.gnome.desktop.interface text-scaling-factor"
