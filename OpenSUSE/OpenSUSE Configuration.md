# openSUSE integration notes

[Notebook](../README.md) · [Build](../Build%20Configuration.md) · [Kernel](../Kernel/README.md) · [Installation](../Installation/README.md)

I keep the [OBS build and package sources](../Build%20Configuration.md) separate from the integration work below. For example, I can package a desktop front end for Waydroid without having the kernel interface it needs to run.

## Areas needing integration work

* [Disk partitioning, RAID and ZFS](../Storage/README.md#arrays-at-installation)
* [Cryptographic policy](../Security/Security%20Architecture.md#cryptography-and-encryption) and [automatic disk unlock](../Security/Disk%20unlock.md)
* [Remote administration](../Networking/Network%20Services.md#firewall-configuration)

## Kernel support to verify in the image

* NVIDIA Module
* Binder and ASHMEM Modules (for Waydroid): checked November 13, 2026, openSUSE's kernel 7.3.3 has no binder (`CONFIG_ANDROID_BINDER_IPC` is not set), so Waydroid needs the TCBL kernel
* ZFS Module
* 1000 Hz tick rate (a kernel build setting, not a module)

## OBS packages

I packaged the first two components in November. I retained the other two for evaluation.

* system76-scheduler (packaged November 5, benchtop-scheduler)
* adw-gtk3 (packaged November 5, benchtop-themes)
* pipewire-nonfree-codecs
* dislocker

## Application and integration candidates

The original list grouped these under Flatpak, but their delivery method is not established. Waydroid and desktop integration components in particular need checking against the image design.

* Waydroid:
    * Status, November 13, 2026: Tumbleweed has no Waydroid package (only Plasma Mobile's integration with it) and its kernel no binder; LXC 7.0 is packaged. Waydroid in TCBL therefore needs binder in the TCBL kernel and a Waydroid package in the TCBL repository.
    * Debian now packages Waydroid, and Ubuntu 26.04 and later install it from their archive ([OMG! Ubuntu, November 12, 2026](https://www.omgubuntu.co.uk/2026/11/android-apps-on-ubuntu-waydroid)): LineageOS in a container, GPU acceleration on Intel and AMD, a shared clipboard and Android notifications in GNOME. The article reports the Android container keeps running, and using power, until its service is stopped, and that about 4 GB of disk went to the image and a few games.
    * Google apps: TCBL can only ship the plain LineageOS image; the "with Google apps" image is what Waydroid downloads at its own setup when the user chooses it.
    * Idea, not a decision: stop the Android container when its last app closes, for battery life.
    * https://gist.github.com/Saren-Arterius/c5bc39199552a5c244449b0ce467d6b6
    * https://bugzilla.opensuse.org/show_bug.cgi?id=1189456
    * https://linux32bituefi.blogspot.com/2021/12/install-waydroid-in-opensuse-tumbleweed.html
    * https://github.com/SGNight/Arm-NativeBridge
* Ventoy
* Cyberchef
* SD Memory Card Formatter for Linux
* RStudio
* Nautilus w/ Sushi
* GNOME Software — selected application manager; an AppImage backend and AppImageHub integration are planned (see [Application management](../System%20Core/Pre-Packaged%20Environment.md#application-management))

## Zypper and unused dependencies

I recorded the following zypper setting for testing automatic cleanup of dependencies during package removal.

### /etc/zypp/zypp.conf

    solver.cleandepsOnRemove = true

The first command below lists orphaned packages. The second requests dependency cleanup when I remove a particular package.

    sudo zypper packages --orphaned
    sudo zypper remove --clean-deps <package>
