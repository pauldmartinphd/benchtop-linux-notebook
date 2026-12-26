# Input devices

[Notebook](../../README.md) · [Desktop and input](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I want pointer motion and scrolling to be consistent when I switch applications. For a touchpad I need to distinguish the acceleration curve from the momentum applied after a gesture.

## Touchpad / Kinetic Scrolling

Kinetic scrolling should feel consistent across applications and stop when focus moves to another window. Users need a speed setting for their touchpad or touchscreen.

Trace scroll events from libinput through the compositor to the application toolkit to determine where momentum and speed should be controlled.

### Momentum algorithm references

The collected PastryKit/iOS discussions describe decay factors of 0.9 and 0.95 per frame. One reconstruction uses 1:1 movement during touch, estimates momentum from pixels divided by swipe time, clamps it to zero below 10 pixels or 0.5 units of time, then multiplies by 0.95 each frame. Those are source descriptions with unspecified timing units, not a verified account of current macOS or iOS behavior. The [imported notes](../../Reference/Imported%20Notes.md) preserve the excerpts.

* https://news.ycombinator.com/item?id=39607747
* https://stackoverflow.com/questions/38619717/need-help-dissecting-and-recreating-the-perfect-scroll-easing-based-on-pastrykit
* https://medium.com/homullus/recreating-native-ios-scroll-and-momentum-2906d0d711ad

### MacBook touchpad acceleration

On [December 8](../../Build%20Log/2026-12-08.md) I reviewed [maccurves](https://github.com/NayamAmarshe/maccurves), a patch of about 950 lines against libinput 1.32.0. I read the patch without installing it. It replaces `libinput.so.10` and applies Apple’s trackpad acceleration table to every touchpad. It adds two-finger scrolling gain based on finger speed, momentum after lift-off and palm detection rules for Apple touchpads. Environment variables disable the changes and one global file scales scrolling.

I decided against carrying the patch. I would have to rebuild libinput under openSUSE’s package name and change the default for every touchpad. Its momentum calculation would run below the toolkits’ own handling of momentum. The project recommended different values of the same global setting for Chromium and Firefox.

I found three commits and no release. The repository specified AGPL-3.0. The patch lacked its own license header and identified Apple’s IOHIDFamily code and acceleration table as sources. I had not established which parts I could redistribute.

### Proposed GNOME acceleration curve

GNOME 51 added a custom acceleration profile in Mutter and gsettings-desktop-schemas in September 2026. I found no corresponding page in Settings. My December 4 Tumbleweed VM ran GNOME 51. If I switch Benchtop to the preceding GNOME release, I will need to wait until that release includes this feature.

A third-party example set `org.gnome.desktop.peripherals.touchpad accel-profile custom` and used `pointer-step` and `pointer-speeds` in `custom-accel-config`. I have yet to test it. The profile gives output speeds at evenly spaced input speeds in device units per millisecond, without normalization for resolution. I would have to calibrate it for each touchpad.

The example reported unscaled scrolling and loaded a Lua plugin from `/etc/libinput/plugins` when the GNOME session started. I need to check that claim. The libinput documentation describes plugins as device-specific corrections to kernel events before libinput processes them. It lists limits on API stability and on changing acceleration or scroll distances. The toolkits still handle momentum.

On silversurfer I can inspect the available settings without changing them.

```sh
gsettings range org.gnome.desktop.peripherals.touchpad accel-profile
gsettings describe org.gnome.desktop.peripherals.touchpad custom-accel-config
```

## Keyboard Shortcuts

### Idea: Modal Keys

* Window key for Window Management
    * Window key: launch overview
    * Window-tab: switch between windows
    * Window-left/right: tiling
    * Window-up/down: minimize/maximize
* Alt key for Environment management (all apps)
    * Alt key: open app view
    * Alt-tab: switch between applications
* Ctrl key for Running Application (control focused app)
    * Ctrl-tab: switch between application tabs
* Caps key for controlling terminal

### Idea: Emacs text keys, as on macOS

This records an idea, not a decision.

macOS gives Cocoa text fields a subset of Emacs's editing keys on Control: Control-A and Control-E go to the start and end of the line, Control-B, F, P and N move the cursor, Control-D and Control-H delete forward and back, Control-K cuts to the end of the line into a kill buffer that is separate from the clipboard, Control-Y puts it back, Control-T swaps the characters around the cursor, and Control-O opens a new line after the cursor. AppKit reads them from its `StandardKeyBinding.dict`, and a user can add more in `~/Library/KeyBindings/DefaultKeyBinding.dict`. They work because Command, not Control, carries application commands. Apps that do not use AppKit's text views only have them if they implement them.

On GNOME, Control is the application command key (select all, find, new, print, new tab, open, and so on), the same role it has in Modal Keys above, so the Emacs keys collide with it. What TCBL has now:

* Terminal: bash's readline uses Emacs keys by default, with a kill ring (Control-K, Control-Y, and Alt-Y for earlier kills). Control-P and Control-N step through history, and Control-O runs the line and fetches the next one from history, not open-line.
* GTK 3 apps: `gsettings set org.gnome.desktop.interface gtk-key-theme 'Emacs'` loads GTK's Emacs key theme (`gtk/gtk-keys.css.emacs`). It covers text entries and text views only: Control-A, E, B and F, Alt-B and Alt-F, Control-P and N in multi-line text, Control-D, Control-H, Control-K and Control-U. Control-K deletes without keeping the text, Control-Y pastes the clipboard, there is no Control-T or Control-O, and in those widgets Control-A no longer selects all.
* GTK 4 and libadwaita apps, which are most of GNOME's own: no key themes. GTK 4 removed binding sets and the CSS key bindings they used, and its settings have no key theme.
* Firefox, Electron and Qt apps: their own bindings; not checked.

The macOS arrangement in every app would need a remapper below the toolkits (keyd or xremap, for example) that moves application commands to Super and turns Control-letter into navigation keys (Home, End, the arrows, Delete, BackSpace, and Shift-End then Delete for Control-K), except in terminals and Emacs. Toshy and Kinto.sh do this to give Linux a macOS layout. The costs: Super is GNOME Shell's key, and the Window key in Modal Keys above; skipping terminals needs the remapper to know the focused app, which on GNOME under Wayland probably means a Shell extension (not verified); and there is still no kill buffer, so Control-K would overwrite the clipboard.

I still need to decide whether to use Control for application commands, as in GNOME and the modal scheme above, or reserve it for text editing and move application commands to Super, as on macOS. Both schemes assign functions to the same keys.

* GTK 3 Emacs key theme: https://gitlab.gnome.org/GNOME/gtk/-/blob/gtk-3-24/gtk/gtk-keys.css.emacs
* GTK 4 migration, key bindings: https://docs.gtk.org/gtk4/migrating-3to4.html

### Mouse Actions

* Middle Click → Minimize
* Double Click → Maximize

### CLI Interface UI Paradigms

* Space shows Command Palette (on desktop for GUI or in modal-CLI apps)
* Mode displayed on screen

## Mouse configuration

I use the following service for supported devices. The [November 15 log](../../Build%20Log/2026-11-15.md) identifies `libratbag-tools` as the package providing `ratbagctl list`.

    sudo systemctl enable --now ratbagd

I also included Solaar for managing Logitech mice.

### Razer mice

**TODO** — Support Razer mice through libratbag on any Linux system without requiring an additional kernel module.

I want to be able to set the DPI steps and other mouse settings with ratbagctl or Piper. On [December 21](../../Build%20Log/2026-12-21.md) I found no Razer driver in the version of libratbag I checked. I keep [my own mouse settings](../../Personal/Razer%20mouse.md) in my Linux notes.

I looked at `razer_send_control_msg` in `driver/razercommon.c` in OpenRazer (commit `d2ef627`, December 6, 2026). OpenRazer uses the out-of-tree modules `razermouse`, `razerkbd`, `razerkraken` and `razeraccessory`. It sends each setting as a HID SET_REPORT feature report over a USB control transfer. Userspace can send feature reports through hidraw. I would like to implement that interface in a libratbag driver and submit it upstream.

OpenRazer uses GPL-2.0-or-later and libratbag uses MIT. I would work from the protocol and implement the driver independently. I have yet to implement or test a driver.

## Game controllers

I saved the [announcement of 8BitDo Ultimate Software Online](https://www.reddit.com/r/linux/comments/1w0lxdh/8bitdo_announce_ultimate_software_online_to/) from the title. I could not read the discussion. The earlier configuration tool supported Windows and Android for button and stick mapping, profiles and firmware updates.

I want to check whether the browser version works on Linux, whether it requires Chromium with WebHID or WebUSB, and whether it can update firmware. I will need to compare its device access requirements with the controller rules in [Gaming Mode](../Performance/Gaming%20Mode.md).
