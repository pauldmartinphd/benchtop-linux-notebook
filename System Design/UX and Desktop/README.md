# Desktop and input

[Notebook](../../README.md) · [System design](../README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I use GNOME on Wayland. A setting that works in my own session may have no effect on GDM, which runs under a different account, or on an application that gets its libraries and themes from a Flatpak runtime. I record where I applied each change and where I checked the result.

I require a password at first login so the keyring can unlock. I allow a fingerprint for subsequent screen unlocks. I would like the login screen to follow the user’s lid settings, and I decided on [December 19](../../Build%20Log/2026-12-19.md) to wait for upstream support. My [keyboard shortcut proposals](Input%20Devices.md#keyboard-shortcuts) are still alternatives.

| Section | Scope |
|---|---|
| [GNOME configuration](GNOME%20Configuration.md) | Login, screen unlock, keyring, the application grid, notifications and proposed Settings controls |
| [Shell extensions](GNOME%20Extensions.md) | Desktop selection, extensions from the Aeon prototype and alternatives |
| [Input devices](Input%20Devices.md) | Touchpad behavior, keyboard shortcuts, controllers and [Razer support in libratbag](Input%20Devices.md#razer-mice) |
| [Tablet mode](GNOME%20Tablet%20Mode.md) | Touch targets, workspaces and extensions to evaluate |
| [Fonts](Fonts.md) | Fontconfig, installed families, proposed substitutions and Flatpak behavior |
| [Theming](Theming.md) | GTK, Qt, Kvantum, dark style and differences between host and sandboxed applications |

## Work to follow up

* [Fingerprint authentication](GNOME%20Configuration.md#session-loss-after-resume) worked in the November 15 test. On November 28 a session ended after three unsuccessful reads. I need to determine whether I can reproduce the failure.
* [Application responsiveness](../Performance/Application%20Responsiveness.md) depends on both the application and the process drawing the desktop. I want to measure the behavior of each when an application stalls.
* I want to support [Razer mice in libratbag](Input%20Devices.md#razer-mice) across Linux systems without an additional kernel module. My [mouse settings](../../Personal/Razer%20mouse.md) are a separate, unfinished task.
