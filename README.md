# gnome-text-scale-by-monitor

Changes GNOME's text scaling factor when you plug in a big monitor and puts it back when you unplug it.

GNOME has one text scaling factor (`org.gnome.desktop.interface text-scaling-factor`) for every screen. A 32" 4K monitor at 100% display scale has room for bigger text, while a laptop screen at 100% looks right with smaller text. This user service watches the monitor layout and sets:

- `1.25` while a 32" monitor runs at 3840x2160,
- `1.10` otherwise, for example on the laptop screen alone.

It reacts to every monitor change Mutter reports: plugging or unplugging a screen, and changing its scale or mode.

## Requirements

- GNOME on Wayland with Mutter 48 or newer, which ships `gdctl`
- `gdbus` and `gsettings` (part of GLib, installed with GNOME)
- a systemd user session

## Install

```
git clone https://github.com/MarcelloStucchi/gnome-text-scale-by-monitor.git
cd gnome-text-scale-by-monitor
./install.sh
```

This copies the script to `~/.local/bin/` and the unit to `~/.config/systemd/user/`, then enables and starts `text-scale-by-monitor.service`. The service starts with every graphical login.

## Configure

Edit the four variables at the top of `~/.local/bin/text-scale-by-monitor.sh`, then run `systemctl --user restart text-scale-by-monitor`:

| Variable | Default | Meaning |
|---|---|---|
| `NAME_MATCH` | `32"` | text that must appear in the monitor name |
| `MODE_MATCH` | `3840x2160` | resolution the monitor must be running at |
| `BIG_TEXT` | `1.25` | text scaling while a matching monitor is active |
| `NORMAL_TEXT` | `1.10` | text scaling otherwise |

To see the names GNOME gives your monitors, run `gdctl show`. A Dell 32" shows up as `Monitor HDMI-1 (Dell Inc. 32")`, for example. Only active monitors count: a connected but disabled screen has no current mode and is ignored.

## Notes

- If you change the text size by hand (GNOME Tweaks, Settings), the service overwrites it at the next monitor change, scale changes included.
- The display scale itself is not touched. GNOME remembers it for each monitor setup.
- Logs: `journalctl --user -u text-scale-by-monitor`. The service writes a line each time it changes the factor.

## Uninstall

```
./uninstall.sh
```

The text scaling stays at its last value. Run `gsettings reset org.gnome.desktop.interface text-scaling-factor` to go back to GNOME's default.

## License

Copyright (C) 2026 Marcello Stucchi

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version. See [LICENSE](LICENSE) for the full text.
