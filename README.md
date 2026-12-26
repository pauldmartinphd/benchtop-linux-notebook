# Technicomp Benchtop Linux

I develop [Technicomp Benchtop Linux](https://technicomplabs.io/benchtop/) (TCBL) at [Technicomp Labs](https://technicomplabs.io/). I started the project while studying how long it takes a security fix to reach the users of a Linux distribution. I wanted to keep my development tools current without having to change the kernel and desktop at the same rate.

I use the x86-64 alpha on my own computers. It is an immutable GNOME workstation derived from openSUSE Aeon. I build the packages and installation medium against a tested openSUSE Tumbleweed snapshot. The installed system uses Tumbleweed’s kernel and GNOME packages. I plan to maintain an upstream LTS kernel and the preceding supported GNOME release separately.

[Installer images](https://download.opensuse.org/repositories/home:/technicomp:/benchtop:/installer/images/iso/) · [Build configuration](Build%20Configuration.md) · [Build log](Build%20Log/README.md) · [Installation tests](Test%20Results/README.md) · [Upstream reports](Upstream%20Reports.md) · [My Linux notes](Personal/README.md)

## System design

| Section | What I document |
|---|---|
| [Workstation design](System%20Core/Distro%20Vision.md) | Hardware support, release policy and the choice of Tumbleweed |
| [Build and packaging](Build%20Configuration.md) | Source repositories, package patterns, Open Build Service (OBS) projects and rebuilds |
| [Installation](Installation/README.md) | The Agama product and profile, package selection and the transition from tik |
| [Bootloader and startup](Bootloader/README.md) | GRUB on the installer, systemd-boot on the installed system, the initrd, Plymouth and recovery |
| [Kernel](Kernel/README.md) | Hardware requirements, runtime settings, proposed kernel changes and hibernation |
| [Storage and updates](Storage/README.md) | Btrfs snapshots, transactional updates, disk encryption, discard and proposed arrays |
| [Security](Security/README.md) | Local access, disk unlock, network exposure, cryptographic policy and analysis tools |
| [Performance](Performance/README.md) | Desktop responsiveness, scheduling, memory pressure, storage, networking and benchmarks |
| [Hardware and system services](System%20Core/README.md) | Drivers, firmware, docks, power management, audio and the user environment |
| [Networking](Networking/README.md) | Firewall zones, service discovery, file sharing, printing and scanning |
| [Desktop and input](UX%20and%20Desktop/README.md) | GNOME, extensions, input devices, tablet mode, fonts and themes |
| [Applications](Applications/README.md) | What I install for each user, how I distribute it and the programs I am evaluating |

## My Linux notes

I also use this notebook to keep track of how I configured my own machines. I keep [hardware troubleshooting and settings](Personal/README.md), [applications I want to try](Personal/Applications%20to%20try.md) and [ideas for later](Personal/Ideas.md) together. When a problem on my workstation leads to a change in Benchtop, I link the two records. For example, my [dock notes](Personal/Thunderbolt%20dock.md) describe what I observed on silversurfer. The [driver notes](System%20Core/Drivers%20and%20Firmware.md#thunderbolt-dock-enumeration) describe the rule I packaged for Thunderbolt and USB4 devices.

## Installation and updates

I use Agama to install Benchtop from the Tumbleweed and Benchtop repositories over the network. The ISO contains the installer. Two installations from the same ISO can therefore contain different versions of a package. I record the installer build and, where pertinent, the versions I found on the installed system.

I completed [two installations in a virtual machine](Test%20Results/Agama%20VM/README.md) on December 4, 2026. I retired the self-installing image and its tik installer [the following day](Build%20Log/2026-12-05.md). Existing installations still receive package updates. On my laptop, for example, I can test a new settings package without reinstalling the system. Testing what Agama writes to a new disk requires a fresh installation.

I update the base system with `transactional-update`. The changes take effect when I boot the new snapshot. I use GNOME Software for Flatpaks and provide a `brew` command that sets up Homebrew in each user’s account on first use. The [AppImage backend](System%20Core/Pre-Packaged%20Environment.md#appimage-backend-and-appimagehub) is still a proposal.

## Supported hardware baseline

| Component | Minimum | Recommended |
|---|---|---|
| Processor | x86-64-v3, 4 cores | 8 cores |
| Memory | 16 GB | 32 GB or more |
| Storage | 256 GB SSD | 1 TB |

I also require a display resolution of at least 1920 × 1080 and hardware acceleration for GNOME on Wayland.

Older or smaller systems may run Benchtop outside this test baseline.

## Development record

I keep the design and the results together by subsystem. The [build log](Build%20Log/README.md) records what I changed on a particular day, including changes I subsequently reversed. The [reference notes](Reference/README.md) include the earlier design alternatives and the original material I used to prepare these notes.

A configuration example records an implementation or an experiment under consideration. The [package sources](Build%20Configuration.md#source-repositories) and [checks on an installed system](Test%20Results/Agama%20VM/README.md) establish what a particular build actually did.

## Status and license

These are pre-release working notes. I keep my unpublished research plan separate from this notebook.

Copyright © 2026 Paul D. Martin, Ph.D. The notes are licensed under the [Creative Commons Attribution-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/) (CC BY-SA 4.0); the full text is in `LICENSE`. You may quote, share and adapt them, in whole or in part, provided you credit them, link to the license, say what you changed, and release adaptations under the same license. Credit them as:

> Paul D. Martin, Ph.D., *Technicomp Benchtop Linux lab notebook*, https://github.com/pauldmartinphd/benchtop-linux-notebook, licensed under CC BY-SA 4.0

The license covers the notes' own text. Material quoted from other sources, such as excerpts of documentation and the passages in the imported-notes archive whose authorship the history does not establish, remains under its owners' terms. Technicomp, Technicomp Labs, the Technicomp Labs logo and its brain-and-globe mark are trademarks of Technicomp Labs; the license grants no rights in them.
