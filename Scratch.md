# Scratch notes

Unsorted references and ideas. The older scratch block is preserved in [Imported Notes](Reference/Imported%20Notes.md); material already assigned to a topic should be maintained on that page.

## GNOME extensions
https://github.com/NarkAgni/dhruva
https://github.com/bjuergens/whatcable-gnome
https://github.com/AnnoyingTechnology/gnome-extension-cool-my-ryzen-ai-max

## Applications
https://github.com/wimpysworld/sidra

For Paul to look at, not for Benchtop:

* https://github.com/n4n0GH/Indeks (a document manager for KDE Plasma in the spirit of DEVONthink and EagleFiler; it indexes folders in place. Qt 6 and Kirigami, GPL-2.0-or-later, Flatpak and AppImage from its own releases)
* https://github.com/oxcar/mapache (a native desktop OpenStreetMap editor with iD's presets, checks while editing and an optional 3D view; in beta. GPL-3.0, releases for Linux, macOS and Windows)
* https://taara-apps.github.io/din/ (Din, a calendar for GNOME from Taara: local, Google, Microsoft 365, Exchange, Nextcloud, iCloud and CalDAV calendars, with tasks and weather. GPL-3.0-or-later; a Flatpak file from its own site, not on Flathub yet)

## Hardware families to investigate

The original list named Apple MacBook, Microsoft Surface, ASUS ROG/ProArt, Razer Blade, Lenovo ThinkPad, Dell Precision/Latitude/XPS, HP EliteBook, and HP ZBook. These are evaluation candidates, not a supported-model list. Any selected model must meet the [hardware baseline](README.md#supported-hardware-baseline); the family name alone does not establish CPU architecture or compatibility.

The earlier instruction to disable `/tmp` on tmpfs is superseded: keep tmpfs, limited to 20% of RAM; see [Storage and I/O](Performance/Storage%20and%20IO.md).
