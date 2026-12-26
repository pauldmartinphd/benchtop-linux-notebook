# GNOME Shell extensions

[Notebook](../../README.md) · [Desktop and input](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I distinguish extensions I package from those I installed while evaluating the desktop. The [scheduler and themes repositories](../Build%20and%20Packaging/README.md#source-repositories) supply Benchtop Focus Priority and Benchtop Theme Switcher. A slow extension can affect the entire Shell, so I also consider [its effect on responsiveness](../Performance/Application%20Responsiveness.md).

## Recorded extension set

I recorded these extensions on a working desktop. I have yet to check the complete list against a clean installation. I keep the [August 2025 inventory](../../Personal/Flatpaks.md#gnome-extensions) separately.

| Extension | Notes and references |
|---|---|
| Alphabetical App Grid, AppIndicator and KStatusNotifierItem Support, ScreenToSpace, Weather o’Clock | Present in my original list |
| [Bluetooth Battery Meter](https://extensions.gnome.org/extension/6670/bluetooth-battery-meter/) | Battery status |
| Blur My Shell | [Issue 455](https://github.com/aunetx/blur-my-shell/issues/455) and [issue 757](https://github.com/aunetx/blur-my-shell/issues/757) |
| Coverflow Alt-tab | [Issue 13](https://github.com/dsheeler/CoverflowAltTab/issues/13) |
| Dash to Dock | [Launch feedback](https://github.com/micheleg/dash-to-dock/issues/49), [pull request 574](https://github.com/micheleg/dash-to-dock/pull/574) and [issue 1029](https://github.com/micheleg/dash-to-dock/issues/1029) |

### Dock integration idea

I want to compare launch feedback in Dash to Dock and [Dash to Panel](https://github.com/home-sweet-gnome/dash-to-panel/issues/2218). I am also considering [dynamic calendar, clock and weather icons](https://extensions.gnome.org/extension/8640/dynamic-calendar-clocks-and-weather-icons-reborn/) and the behavior of Dash2Dock Animated. I would like to combine the features I use in one dock.

### Drop to Shell

[Drop to Shell](https://gitlab.com/gunwald/drop-to-shell) replaces the top bar’s dropdowns with a Quick Settings pane and a Today page. I reviewed the [author’s description](https://www.reddit.com/r/gnome/comments/1xuepz4/drop_to_shell_applying_gnomes_hig_to_the_shell_or/) of November 13, 2026, marked as LLM-assisted. The extension targeted GNOME 50 and 51 under GPL-2.0 (`drop-to-shell@gunwald.gitlab.com`). At the time it was absent from extensions.gnome.org.

* The system indicators or Super+S open a resizable pane on the right. Windows move to make room. The pane remains open when focus changes. Super+S or Escape closes it.
* The clock or Super+M opens the Today page with notifications, a month view, events, the day’s schedule, weather and world clocks.
* The extension reuses GNOME’s widgets. The author reported that other Quick Settings toggles still worked, Blur My Shell could blur the pane, and sections collapsed as space ran out. The pane, Today page and StatusNotifierItem tray icons have separate switches. Glean and Tally add other controls.

I need to test the pane with Tiling Shell, compare the tray icons with AppIndicator and decide whether keeping the pane open helps when changing one setting. One commenter found the extra step of closing it inconvenient. The extension uses Shell internals and includes tests that run in a headless Shell.

### Glean

I selected [Glean](https://gitlab.com/gunwald/glean) to replace Pano on November 6, 2026. It keeps clipboard and middle-click selection history through locking and restarts, supports quick notes and inserts a chosen entry at the cursor. I can use it independently or as a drawer in Drop to Shell. The extension ID is `glean@gunwald.gitlab.com` (GNOME 50 and 51, GPL-2.0).

### GTK4 Desktop Icons Next Generation (DING)

I would include the extension and leave it off by default.

### Phone integration

[GSConnect](https://extensions.gnome.org/extension/1319/gsconnect/) uses KDE Connect for Android. I am considering [Tether](https://github.com/zackb/tether) for iPhones. Its [author describes](https://zackbartel.com/blog/2026/08/tether/) clipboard synchronization, file transfers, SMS and iMessage, notifications and calls on Wayland.

I would like to provide a common interface for connecting either phone. Tether runs a daemon and a GTK application, with Flatpak and AppImage builds under the MIT license. I would first evaluate distribution through Flathub. I have yet to decide whether to use it.

### Just Perfection

* Click to Close Overview (replaces click-to-close-overview@l3nn4rt.github.io)
* Restore Desktop Thumbnails (replaces GNOME 4X UI Improvements)

### Rounded Window Corners Reborn

* Unround the bottom corners (not currently possible)
* Corner radius of 15 for consistency between GTK3 and libadwaita
* https://github.com/flexagoon/rounded-window-corners/issues/36
* https://gitlab.gnome.org/GNOME/gnome-shell/-/issues/7903
* https://github.com/flexagoon/rounded-window-corners/issues/43

### Quick Settings Tweaks

On November 14 I decided to replace Quick Settings Tweaks with Drop to Shell and Tally. The Today page covers notifications, Tally provides media controls and the pane serves the purpose of the overlay layout. I have little use for hiding, reordering or recoloring items. I still need a per-application volume mixer. I can use a separate extension until one of the replacements provides it.

### Tally

[Tally](https://gitlab.com/gunwald/tally) comes from the author of Glean and Drop to Shell. I recorded the extension ID `tally@gunwald.gitlab.com` for GNOME 50 and 51 (GPL-2.0). On November 14 it was absent from extensions.gnome.org. Each widget has a separate switch.

* Media controls occupy a row per player under the system buttons.
* The system indicator shows CPU and memory use. It opens graphs for CPU, memory, network and disks covering the preceding minute. It reads the counters while Quick Settings or the pane is open.
* The file widget shows copy, move and deletion progress with pause and cancel controls and a top-bar indicator. It requires a version of Files that [exposes the operations over D-Bus](https://gitlab.gnome.org/GNOME/nautilus/-/issues/4358). The widget defaults to off and stays hidden with incompatible versions.

With Drop to Shell the widgets remain visible in its pane.

### Search and window management

I want to try Search Light with Blur My Shell. For Tiling Shell and Transparent Window Moving, I want to test switching workspaces while dragging a window, both by holding it at the screen edge and by using the keyboard.

## Also installed in the August 2025 prototype

I keep the identifiers of the additional extensions I used on Galactus with [my August 2025 desktop inventory](../../Personal/Flatpaks.md#gnome-extensions).

## Under Consideration

* Caffeine (caffeine@patapon.info)
* Clipboard Indicator (clipboard-indicator@tudmotu.com)
* AlphabeticalAppGrid@stuarthayhurst
* Always-Show-Titles-In-Overview
* applications-overview-tooltip@RaphaelRochet
* Gnome Fuzzy App Search
* ESP (Extension Search Provider)
* WSP (Window Search Provider)
* [Maximize to Empty Workspace](https://extensions.gnome.org/extension/8226/maximize-to-empty-workspace-2025/)
* WiFi QR Code
* Bangs Search
