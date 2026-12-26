# GNOME tablet mode

[Notebook](../../README.md) · [Desktop and input](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I want to be able to operate the desktop without a pointer or physical keyboard. Moving a window to an empty workspace when I maximize it would let me switch applications with a gesture. I still need to check the extensions against the GNOME version I distribute.

## Settings

* Evaluate Fly-Pie and an on-screen keyboard with the behavior of the iPad keyboard.
* Enlarge the menu bar and close button. Remove the minimize and maximize buttons in tablet mode.
* Maximize new windows on separate workspaces and disable drag-to-maximize.
* Provide a control to leave tablet mode.

## Extensions to evaluate

* [Maximize To Empty Workspace](https://extensions.gnome.org/extension/3100/maximize-to-empty-workspace/) — Moves windows when maximized to an empty workspace so every window has its workspace

* [Auto Activities](https://extensions.gnome.org/extension/5500/auto-activities/) — Automatically opens Activities view when no windows (changed to App Grid)

* [Always Show Titles in Overview](https://extensions.gnome.org/extension/1689/always-show-titles-in-overview/) — Titles appear even without hovering (also enabled always-show close button option)

* [Improved OSK](https://github.com/nick-shmyrev/improved-osk-gnome-ext) — Extra keys on the onscreen keyboard, panel button, resizable; fixes some OSK bugs

* [Custom Hot Corners - Extended](https://extensions.gnome.org/extension/4167/custom-hot-corners-extended/) — Use fallback hot corner triggers:
    * Top left: Toggle Overview - App Grid
    * Bottom left: Previous workspace
    * Bottom right: Next workspace
    * These gestures work by swiping from screen corners to the rest of the screen

https://www.reddit.com/r/gnome/comments/1f2p0ir/tutorial_how_to_make_gnome_good_for_a_x64_tablet/
