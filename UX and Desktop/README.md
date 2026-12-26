# Desktop and input

[Notebook](../README.md) · [Build configuration](../Build%20Configuration.md) · [Build log](../Build%20Log/README.md)

I use GNOME on Wayland. A setting that works in my own session may have no effect on GDM, which runs under a different account, or on an application that gets its libraries and themes from a Flatpak runtime. I record where I applied each change and where I checked the result.

| Section | Scope |
|---|---|
| [GNOME configuration](GNOME%20Configuration.md) | Login, screen unlock, keyring, the application grid, notifications and proposed Settings controls |
| [Shell extensions](GNOME%20Extensions.md) | Desktop selection, extensions from the Aeon prototype and alternatives |
| [Input devices](Input%20Devices.md) | Touchpad behavior, keyboard shortcuts, controllers and [Razer support in libratbag](Input%20Devices.md#razer-mice) |
| [Tablet mode](GNOME%20Tablet%20Mode.md) | Touch targets, workspaces and extensions to evaluate |
| [Fonts](Fonts.md) | Fontconfig, installed families, proposed substitutions and Flatpak behavior |
| [Theming](Theming.md) | GTK, Qt, Kvantum, dark style and differences between host and sandboxed applications |

I tested [fingerprint authentication](GNOME%20Configuration.md#fingerprint-reader) on silversurfer in November. On [December 19](../Build%20Log/2026-12-19.md) I also considered how much of a user’s power configuration the login screen ought to inherit. My work on [application stalls](../Performance/Application%20Responsiveness.md) concerns a different boundary, between the application and the process that draws the desktop.
