# Browser configuration

[Notebook](../../README.md) · [Applications](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

On [November 6](../../Build%20Log/2026-11-06.md) I selected Firefox as the browser I would provide to each user. The package I install and the extended support release I plan to distribute differ in several respects.

## Firefox (Default Browser)

The `tcbl-default-applications.service` user service installs the rapid release of Firefox from Flathub. With no other browser installed, GNOME selects it by default. This gives users the browser I expect most of them to look for. I have yet to add the GNOME theme. I had already selected [Brave on my laptop](../../Personal/Workstation.md#desktop-settings), and installing Firefox left that choice in place.

### Proposed ESR Flatpak

On [November 7](../../Build%20Log/2026-11-07.md) I chose Firefox ESR as the target for a Benchtop Flatpak. I recorded the following packaging requirements at the time.

- Firefox ESR, as a Flatpak, for every user (`tcbl-default-applications.service`, once). Mozilla publishes no ESR Flatpak and Flathub has none (Mozilla bug 1779150, unconfirmed), so it has to come from the TCBL Flatpak repository, built from Mozilla's ESR binaries. Firefox ESR stays free; the paid Firefox Enterprise (October 13, 2026) is a management console and support around it.
- The Firefox GNOME theme (rafaelmardojai/firefox-gnome-theme), installed into each user's profile the way Add Water does it, and kept up to date, without Add Water's application. The theme's release has to match the ESR version (tag v153 for ESR 153), not the newest release that Add Water installs.
- Yaru: the theme follows Adwaita only, but takes its accent from Firefox's `AccentColor`, which follows the GTK theme, so under Yaru it should get Yaru's accent by itself (the removed Yaru variant changed only the accent). This needs the Yaru GTK 3 Flatpak extensions from the TCBL Flatpak repository; without them the Flatpak falls back to Adwaita's blue. If `AccentColor` does not follow, override the theme's `--gnome-accent-bg` and `--gnome-accent`. To check on the laptop.

I keep the [GTK and Flatpak theme work](../UX%20and%20Desktop/Theming.md) with the desktop settings.

### Extensions for the ESR package

I plan to supply the extensions in the ESR Flatpak so that each new profile starts with the same set.

- uBlock Origin: `uBlock0@raymondhill.net`, GPL-3.0-only, <https://github.com/gorhill/uBlock>
- Shut Up (comment blocker): `{b6840179-45a1-4a2d-a4ef-e2815c1faa28}`, MIT, <https://github.com/RickyRomero/shut-up-webextension>
- Others: to be listed. Each needs a license that allows redistribution, and Mozilla's signed build from addons.mozilla.org (Firefox loads only signed extensions).
- How, to decide: the signed `.xpi` files in the Flatpak's `distribution/extensions` folder, which Firefox installs into new profiles, or `ExtensionSettings` in a `policies.json` inside the Flatpak (installation mode and install URL per extension); the same `policies.json` can carry the preferences below. Not decided: whether users may remove them, and whether they then update from addons.mozilla.org or only with the Flatpak.

### Fix Scrolling

    apz.gtk.pangesture.delta_mode=2
    apz.gtk.pangesture.pixel_delta_mode_multiplier=25
[Bug](https://bugzilla.mozilla.org/show_bug.cgi?id=1752862)

### Switch Browser Cache from Disk (SSD) to RAM

    browser.cache.disk.enable=false
    browser.cache.disk_cache_ssl=false

### Font selection and browser cache

I have yet to choose the fonts and compare the cache settings above.

## Brave

I removed the Brave policy from tc-benchtop-settings on November 6. Flathub’s `com.brave.Browser` could read `/etc/brave/policies` through `--filesystem=host-etc` and its launcher. I retained the earlier policy for reference. The value of `BraveVPNDisabled` is a Boolean.

```json
{
    "BraveRewardsDisabled": true,
    "BraveWalletDisabled": true,
    "BraveVPNDisabled": true,
    "BraveAIChatEnabled": false,
    "TorDisabled": true,
    "DnsOverHttpsMode": "automatic"
}
```
