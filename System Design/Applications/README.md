# Applications and development tools

[Notebook](../../README.md) · [System design](../README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I distinguish packages that form part of the operating system from software I install in a user’s account. I can change my own selection of Flatpaks without changing the package pattern that Agama installs.

## How I distribute applications

| Method | Use in Benchtop |
|---|---|
| [RPM patterns](../Build%20and%20Packaging/README.md#patterns) | Base system, optional administration tools and programming languages |
| [Flathub](../System%20Core/Pre-Packaged%20Environment.md#flathub-per-user) | Desktop applications installed per user through GNOME Software |
| [Homebrew](../System%20Core/Pre-Packaged%20Environment.md#homebrew-per-user) | Additional command-line tools. The packaged `brew` command starts the user’s installation on first use. |
| [AppImageHub](../System%20Core/Pre-Packaged%20Environment.md#appimage-backend-and-appimagehub) | Proposed GNOME Software backend for discovery, installation and desktop launchers |

## Selection and evaluation

I chose [Firefox](Browser%20Configuration.md) for the default browser. The [November 7 decision](../../Build%20Log/2026-11-07.md) to build an ESR Flatpak and select Collabora Office records the intended direction. I keep the shipped browser and proposed packaging changes separate.

The [application candidates](Application%20List.md), [terminal tools](Terminal%20and%20CLI.md) and [analysis tools](../Security/Security%20Tools.md) describe work I want the workstation to support. I recorded the [Flatpaks on the Aeon prototype](Personal%20Flatpak%20Set.md) separately. I keep the [application IDs](../../Personal/Flatpaks.md#applications) with my workstation settings.

I keep a separate list of [applications to try on my own systems](../../Personal/Applications%20to%20try.md).
