#!/bin/bash
# Set GNOME's text scaling factor from the connected monitors:
# BIG_TEXT while a matching monitor is active, NORMAL_TEXT otherwise.
# Re-checks on every monitor change (plug, unplug, scale or mode change).

# A monitor matches when its name (as gdctl shows it) contains NAME_MATCH
# and its current mode is MODE_MATCH.
NAME_MATCH='32"'
MODE_MATCH='3840x2160'
BIG_TEXT=1.25
NORMAL_TEXT=1.10

has_matching_monitor() {
    # only active monitors have a "Current mode" in gdctl show
    gdctl show 2>/dev/null | awk -v name="$NAME_MATCH" -v mode="$MODE_MATCH" '
        /Monitor / && /\(/ { named = index($0, name) > 0 }
        /Current mode/      { cur = 1; next }
        cur && index($0, mode) && named { found = 1 }
        { cur = 0 }
        END { exit !found }'
}

apply() {
    if has_matching_monitor; then want=$BIG_TEXT; else want=$NORMAL_TEXT; fi
    have=$(gsettings get org.gnome.desktop.interface text-scaling-factor)
    if awk -v a="$have" -v b="$want" 'BEGIN { exit !(a - b > 0.001 || b - a > 0.001) }'; then
        gsettings set org.gnome.desktop.interface text-scaling-factor "$want"
        echo "text-scaling-factor $have -> $want"
    fi
}

apply
gdbus monitor --session --dest org.gnome.Mutter.DisplayConfig --object-path /org/gnome/Mutter/DisplayConfig |
    while read -r line; do
        case $line in
            *MonitorsChanged*) sleep 1; apply ;;
        esac
    done
