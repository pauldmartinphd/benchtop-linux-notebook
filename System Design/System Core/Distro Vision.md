# Workstation design and release policy

[Notebook](../../README.md) · [System services](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I need a workstation on which I can build software, examine firmware, run virtual machines and test machine learning applications. I also use it as my desktop. Replacing the desktop or a driver in the middle of an investigation can change the behavior I am trying to measure.

I chose openSUSE Tumbleweed for the development tools and the tested package snapshot. I derived the initial package set from Aeon. The [current build](../Build%20and%20Packaging/README.md) follows Tumbleweed for the kernel and GNOME as well. My plan is to follow an upstream long-term support kernel and the previous GNOME release while upstream still supports it. Pinning the entire distribution to an older snapshot would also hold back the tools I want to update.

I want the base installation to include the drivers, firmware, function keys, printers and scanners I need to use a machine. I would remove older dependencies such as GTK 2 and Python 2 where the applications allow it, and prefer userspace implementations of legacy filesystems and file sharing protocols.

## Why NixOS was rejected

I initially considered [building the distribution with NixOS](../../Reference/NixOS-Based%20Distro%20Build%20Plan.md). I could already specify the package set and disk layout in the KIWI image description. Today I do that with RPM patterns and the Agama product definition.

NixOS would give me more control over dependencies, but I would have to adapt tools that assume conventional filesystem paths, package management or locally editable configuration files. I decided that the additional control did not justify the maintenance work or the change in how I administer the system. I recorded the decision on [October 21](../../Build%20Log/2026-10-21.md).

## Supported hardware baseline

* CPU: x86-64-v3, 4 cores minimum; 8 cores recommended
* Memory: 16 GB minimum; 32 GB or more recommended
* Storage: 256 GB SSD minimum; 1 TB recommended
* Display: 1920 × 1080 minimum
* Graphics: hardware acceleration suitable for the supported GNOME/Wayland stack

Older or smaller systems may run Benchtop outside this test baseline.

## Applications and settings

The current direction is GNOME Software for application management, Flatpak and AppImage for GUI applications, and Homebrew for additional CLI tools. Bazaar is not part of the plan. GNOME Software needs an AppImage backend with AppImageHub integration; AppImages should install in `~/Applications/` with generated desktop launchers. The [packaged-environment note](Pre-Packaged%20Environment.md#appimage-backend-and-appimagehub) records the intended behavior. Nix and Home Manager are no longer part of the direction; the [rejected NixOS proposal](../../Reference/NixOS-Based%20Distro%20Build%20Plan.md) is retained for reference. Chezmoi remains a candidate for dotfile synchronization. GNOME state and extension synchronization need their own design, including the earlier idea of a fork of Extension Sync.

I want users to be able to respond to low memory, configure the firewall and share files from the desktop. The terminal should have Starship configured by default. Include Solaar, libratbag support, and the udev rules needed for supported mice, game controllers, and other peripherals.

## Intended work

The system should support machine learning with CUDA and ROCm, data science, software development, virtualization, system administration, gaming, and audio and multimedia work. The notes identify Git, Podman, Kubernetes, Podman Desktop, KVM/libvirt, virt-manager, Boxes, Incus, Cockpit, and Distrobox/Distrosheff as relevant tools. These use cases guide package selection; their presence here does not settle which applications belong in the base image.

Windows compatibility and Android through Waydroid are also intended capabilities. The [application list](../Applications/Application%20List.md) and [packaged environment](Pre-Packaged%20Environment.md) keep the candidate tools separate from the build description.

## Filesystem ideas

Several earlier ideas go beyond the active image: searchable text formats for personal data; tags represented through hard links and virtual folders; a separate `/home` subvolume or array; and a clearer filesystem hierarchy. The notes also consider two modes for home storage: cross-platform compatibility with restricted names and case-insensitive behavior, or a single-platform mode with tags, case-sensitive names, and fewer portability constraints. Whether all file metadata is needed, rather than creation and modification times alone, remains a question.

These are design explorations. The original list also proposed ZFS root with a low-latency kernel, keeping the kernel in the ESP, and no distributed root filesystem. The active image instead has a Btrfs read-only-snapshot layout. The [filesystem note](Filesystems.md) retains the alternatives without treating them as implemented decisions.

## References and research questions

Bluefin is a reference for providing upstream tools and keeping application workflows portable across distributions. Benchtop uses GNOME Software rather than adopting Bluefin’s Bazaar choice. See its [introduction](https://docs.projectbluefin.io/introduction), [developer environment](https://docs.projectbluefin.io/bluefin-dx), and [command-line tools](https://docs.projectbluefin.io/command-line). What Benchtop could take from it is in the [Bluefin review](../../Reference/Bluefin%20Review.md) of December 2026.

I am studying the time between an upstream security fix and its availability in rolling distributions and in distributions that backport fixes. For libraries I am also interested in comparing that delay with the time it takes the update to reach users through pip or npm.
