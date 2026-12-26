# Desktop themes

[Notebook](../../README.md) · [Desktop and input](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I need a style change to reach GTK and Qt applications both on the host and in Flatpak runtimes. On November 5 I verified the patched Kvantum style in a Qt 6 test under Xvfb. That result left two questions open. I still needed to check which theme a running application on silversurfer had selected and whether a Flatpak application received the same change.

## In TCBL (November 5, 2026)

The themes below are built from their GitHub upstreams in benchtop-themes (see [Build Configuration](../Build%20and%20Packaging/README.md)), all installed by the base pattern.

- GTK 3: adw-gtk3 is the default theme (tc-benchtop-settings' GSettings override), so GTK 3 applications match libadwaita ones. Flatpak applications cannot see the host's themes; `tcbl-default-applications.service` (a user service, at every login) installs Flathub's `org.gtk.Gtk3theme.adw-gtk3` and `adw-gtk3-dark` into each user's installation, once.
- Yaru, Ubuntu's themes, version 26.10.3, in place of openSUSE's 24.04.0: GTK 3 and 4, GNOME Shell, icons and cursors, sounds, GtkSourceView styles, in every accent color, and upstream's "Yaru" session in the login screen's session list. Inside Flatpak applications only Flathub's Yaru extensions of April 2022, without the accent colors, exist; a TCBL Flatpak repository for them is planned.
- Qt: Kvantum, with KvLibadwaita (the default) and KvYaru-Colors. Host applications get the Kvantum style from systemd's user environment (`QT_STYLE_OVERRIDE=kvantum-auto`, TCBL's patched kvantum, below); Flatpak applications get `kvantum` from each user's own Flatpak override (set once per user by `tcbl-default-applications.service`), which also lets them read `~/.config/Kvantum` (Flatpak binds it into each application's own configuration folder); a system-wide override would reach only applications in the system installation, and TCBL installs them per user. `tcbl-default-applications.service` installs Flathub's `org.kde.KStyle.Kvantum` for each KDE runtime branch that Flathub still supports and each one the user has (where Flathub builds Kvantum for it: 5.15-25.08 and 6.10 on November 6, not 6.11), copies the Kvantum themes into `~/.config/Kvantum`, and selects KvLibadwaita when the user has chosen no theme.
- Dark style: Benchtop Theme Switcher, TCBL's fork of Legacy (GTK3) Theme Scheme Auto Switcher, switches the GTK 3 theme (`Name`, `Name-dark`) and the Kvantum theme (`Name`, `NameDark`) with the system's style. GTK 3 applications and Qt 6 applications on the host change at once (`kvantum-auto`); Qt 5 applications and Flatpak Qt applications change when they start.
- Fonts: Ubuntu Sans and Ubuntu Sans Mono, in [Fonts](Fonts.md).

## Adwaita Ecosystem

* https://github.com/eylles/adw-gtk2-colorizer
* https://github.com/lassekongo83/adw-gtk3
* https://github.com/dp0sk/adw-gimp3
* https://github.com/RichardSepsi/adw-inkscape
* https://github.com/nukusaba/Libadwaita-KDE/
* https://github.com/GabePoel/KvLibadwaita
* https://github.com/rafaelmardojai/firefox-gnome-theme
* https://github.com/rafaelmardojai/thunderbird-gnome-theme
* https://github.com/tkashkin/Adwaita-for-Steam
* https://github.com/piousdeer/vscode-adwaita
* https://github.com/ricewind012/discord-gnome-theme
* https://github.com/birneee/obsidian-adwaita-theme

### Firefox and the GNOME theme

- Wanted: when the system uses the Adwaita style (adw-gtk3, the default), each user's Firefox (the Flatpak from Flathub, installed by `tcbl-default-applications.service`) gets the Firefox GNOME theme (rafaelmardojai/firefox-gnome-theme) exactly as Add Water installs it, and the theme is kept up to date, without Add Water's application being installed.
- Add Water (Flathub `dev.qwery.AddWater`, GPL-3.0-or-later, <https://github.com/largestgithubuseronearth/addwater>) installs that theme into Firefox profiles, supports the Flatpak Firefox, and updates the theme in the background. How it installs into a profile, and how it updates, has not been read yet.
- Not decided: how TCBL does this (no solution yet).
- Yaru (checked November 7, 2026): the theme follows Adwaita only. Its Yaru variant, a community contribution that changed only the accent color, was removed in April 2023 (commit e342c05, issue #535), and Add Water has no Yaru option. Its colors take the accent from Firefox's `AccentColor`, which in Firefox's own interface on Linux follows the GTK theme (Mozilla bug 2044760 says so in passing; not tested). Under a Yaru GTK theme Firefox should therefore get Yaru's accent by itself, which is all the removed variant changed. The Flatpak Firefox sees a GTK theme only through a Flatpak GTK theme extension, so this needs the Yaru GTK 3 extensions planned for the TCBL Flatpak repository; without them it falls back to Adwaita's blue. If `AccentColor` does not follow, a two-line override of the theme's `--gnome-accent-bg` and `--gnome-accent` would do the same. To check on the laptop with Yaru selected.
- Firefox ESR: the theme's releases follow Firefox's (tags v153, v157, v157.1 on November 7), and Add Water appears to always download the newest one. With ESR, TCBL would have to pin the release that matches the ESR version (v153 for ESR 153).

## Yaru Theme

* https://github.com/ubuntu/yaru
* Reference for distinguishing the active window from inactive windows
* The recorded example uses a black headerbar on the active window and white on inactive windows

## Kvantum (Qt)

### kvantum-auto (November 5, 2026)

- Kvantum reads its theme once, when a Qt application starts; it does not watch `kvantum.kvconfig` or the system's color scheme.
- TCBL's patch (`kvantum-auto-color-scheme.patch`, in benchtop-themes `kvantum/`, on openSUSE Factory's package) adds the style key `kvantum-auto`. With Qt 6.5 or later, it loads the theme's Dark variant when `QStyleHints::colorScheme()` is dark, as `kvantum-dark` does, and when the scheme changes it replaces the application's style with a new one, so running applications switch. It acts only while it is the application's style. With Qt 5 the key behaves as `kvantum`, so that a global `QT_STYLE_OVERRIDE` does not send Qt 5 applications to Fusion. The keys `kvantum` and `kvantum-dark` are unchanged.
- Tested (November 5) against Qt 6.12, Tumbleweed's version, under Xvfb with Qt's GNOME platform theme and a test theme: light to dark to light switched the palette each time and deleted the old style; after the application changed to Fusion, nothing followed. The Qt 5 build loads the light theme. Not tested: the scheme coming from the real desktop portal (the application requested it in the test). Qt 6.12's GNOME theme reads `org.freedesktop.appearance color-scheme` from the portal, asynchronously, so an application may start light and reload dark a moment later; whether that is visible is not known.
- A theme without a Dark variant (for example KvYaru-BlueLight) stays as it is.
- Possible race (not observed): Benchtop Theme Switcher still rewrites `theme=` in `kvantum.kvconfig` for Flatpak applications. On a change from dark to light, a host application that reloads before the file is rewritten loads `KvLibadwaitaDark` by name and stays dark until the next change or restart. A change from light to dark is not affected.
- Upstream: in tsujan/Kvantum issue #1148, tsujan wrote that `kvantum-dark` is at odds with Kvantum's flexibility and that he had wanted to remove it, so a key on the same mechanism may be declined. TCBL maintains the patch either way.

### Work on the Flatpak runtime

I plan to build `org.kde.KStyle.Kvantum` with the patch in the TCBL Flatpak repository (with the Yaru GTK 3 extensions), set the Flatpak override to `kvantum-auto`, and remove the Kvantum part of Benchtop Theme Switcher, which ends the race above.

### Observations on silversurfer

On November 15 I disabled Benchtop Theme Switcher after frequent black flashes while it was enabled. Cause not known: the extension acts only when `color-scheme` changes, so either that key changes often or the flashes have another cause. While it is disabled, GTK 3 and Flatpak Qt applications do not follow dark mode.

On the same machine I still need to check whether a Kvantum theme is applied at all, and whether it looks like Adwaita (KvLibadwaita imitates libadwaita and will not match it exactly); the resize cursor at window corners differs from GNOME's.

### Proposed system-wide theme selection

I want a single control for the themes I support across GTK, GNOME Shell, Qt and Kvantum, icons and cursors, on the host and in Flatpak applications (November 15, 2026). Benchtop Theme Switcher, which switches only between light and dark, is the starting point.

- Flatpak (read in flatpak's `flatpak-run.c`, main, November 15): an application gets the session's environment except a short list that Flatpak resets (`PATH`, the `LD_` variables, `XDG_CONFIG_DIRS`, `XDG_DATA_DIRS`, `SHELL`, the temporary directories, `XDG_RUNTIME_DIR`), so Flatpak Qt applications already receive `QT_STYLE_OVERRIDE=kvantum-auto` from the session. Flathub's Kvantum does not know that key, which is why TCBL's override sets `kvantum`. No Flatpak can change another application's permissions or environment; only override files can.
- With TCBL's own Kvantum extension (the proposal above), the override could go: the patched extension understands `kvantum-auto`, and if it carries the supported Kvantum themes itself, with KvLibadwaita as the default, applications need no access to `~/.config/Kvantum`. Not decided: how a theme chosen in the switcher (such as a Yaru accent) would reach the extension without that access; the desktop portal's `accent-color` is one possibility. This records an idea, not a decision.

## macOS-Inspired

* https://github.com/vinceliuice/MacTahoe-gtk-theme
* https://news.ycombinator.com/item?id=46031208

## Icon Set

* https://github.com/somepaulo/MoreWaita

## Window Decoration Improvements

* Dim parent windows with detached modals
* Tooltips on all apps
* App icon on all window summaries
* Window/tab preview on hover; window preview on window-tab
* App icon on alt-tab
