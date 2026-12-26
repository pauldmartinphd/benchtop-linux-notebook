# Technicomp Benchtop Linux

I develop [Technicomp Benchtop Linux](https://technicomplabs.io/benchtop/) (TCBL) at [Technicomp Labs](https://technicomplabs.io/). I started the project while studying how long it takes a security fix to reach the users of a Linux distribution. I wanted to keep my development tools current without having to change the kernel and desktop at the same rate.

I use the [x86-64 alpha](https://download.opensuse.org/repositories/home:/technicomp:/benchtop:/installer/images/iso/) on my own computers. It is an immutable GNOME workstation derived from openSUSE Aeon. I build the packages and installation medium against a tested openSUSE Tumbleweed snapshot. The installed system uses Tumbleweed’s kernel and GNOME packages. I plan to maintain an upstream LTS kernel and the preceding supported GNOME release separately.

| Notebook section | Contents |
|---|---|
| [System Design](System%20Design/README.md) | Distribution architecture, build configuration and technical notes by subsystem |
| [Build Log](Build%20Log/README.md) | Dated record of design decisions, builds, installations, debugging and changes I later reversed |
| [Test Results](Test%20Results/README.md) | Installation tests, workstation observations, diagnostic scripts and [raw data](Test%20Results/Raw%20Data/README.md) |
| [Personal](Personal/README.md) | My Linux settings, hardware troubleshooting, applications to try and ideas |
| [Reference](Reference/README.md) | [Upstream reports](Reference/Upstream%20Reports.md), research links, earlier designs and source material |

## System design

* [Workstation design](System%20Design/System%20Core/Distro%20Vision.md) · [Build and packaging](System%20Design/Build%20and%20Packaging/README.md) · [Installation](System%20Design/Installation/README.md)
* [Bootloader](System%20Design/Bootloader/README.md) · [Kernel](System%20Design/Kernel/README.md) · [Storage](System%20Design/Storage/README.md) · [Security](System%20Design/Security/README.md) · [Performance](System%20Design/Performance/README.md)
* [Hardware and services](System%20Design/System%20Core/README.md) · [Networking](System%20Design/Networking/README.md) · [Desktop and input](System%20Design/UX%20and%20Desktop/README.md) · [Applications](System%20Design/Applications/README.md)

## My Linux notes

I keep [my troubleshooting notes and settings](Personal/README.md) alongside [applications I want to try](Personal/Applications%20to%20try.md) and [ideas for later](Personal/Ideas.md). When a problem on my workstation leads to a change in Benchtop, I link the two records. For example, my [dock notes](Personal/Thunderbolt%20dock.md) describe what I observed on silversurfer. The [driver notes](System%20Design/System%20Core/Drivers%20and%20Firmware.md#thunderbolt-dock-enumeration) describe the rule I packaged for Thunderbolt and USB4 devices.

## Installation and updates

I use Agama to install Benchtop from the Tumbleweed and Benchtop repositories over the network. The ISO contains the installer. Two installations from the same ISO can therefore contain different versions of a package. I record the installer build and, where pertinent, the versions I found on the installed system.

I completed [two installations in a virtual machine](Test%20Results/Agama%20VM/README.md) on December 4, 2026. I retired the self-installing image and its tik installer [the following day](Build%20Log/2026-12-05.md). Existing installations still receive package updates. On my laptop, for example, I can test a new settings package without reinstalling the system. Testing what Agama writes to a new disk requires a fresh installation.

I update the base system with `transactional-update`. The changes take effect when I boot the new snapshot. I use GNOME Software for Flatpaks and provide a `brew` command that sets up Homebrew in each user’s account on first use. The [AppImage backend](System%20Design/System%20Core/Pre-Packaged%20Environment.md#appimage-backend-and-appimagehub) is still a proposal.

## Supported hardware baseline

| Component | Minimum | Recommended |
|---|---|---|
| Processor | x86-64-v3, 4 cores | 8 cores |
| Memory | 16 GB | 32 GB or more |
| Storage | 256 GB SSD | 1 TB |

I also require a display resolution of at least 1920 × 1080 and hardware acceleration for GNOME on Wayland.

Older or smaller systems may run Benchtop outside this test baseline.

## Development record

I keep the configuration and the changes I am considering together under [System Design](System%20Design/README.md). For example, my [power management notes](System%20Design/System%20Core/Power%20Management.md) describe the correction that allowed tuned-ppd to start and the measurements I still need to make on battery power.

The [build log](Build%20Log/README.md) records what I did in order. In the [test results](Test%20Results/README.md) I identify the build and any local changes I made before measuring it. I use those records and the [package sources](System%20Design/Build%20and%20Packaging/README.md#source-repositories) to check which settings actually reached an installed system.

## Status and license

These are pre-release working notes. I keep my unpublished research plan separate from this notebook.

Copyright © 2026 Paul D. Martin, Ph.D. The notes are licensed under the [Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/) (CC BY-SA 4.0); the full text is in `LICENSE`. You may quote, share and adapt them, in whole or in part, provided you credit them, link to the license, say what you changed, and release adaptations under the same license. Credit them as:

> Paul D. Martin, Ph.D., *Technicomp Benchtop Linux lab notebook*, https://github.com/pauldmartinphd/benchtop-linux-notebook, licensed under CC BY-SA 4.0

The license covers the notes' own text. Material quoted from other sources, such as excerpts of documentation and the passages in the imported-notes archive whose authorship the history does not establish, remains under its owners' terms. Technicomp, Technicomp Labs, the Technicomp Labs logo and its brain-and-globe mark are trademarks of Technicomp Labs; the license grants no rights in them.
