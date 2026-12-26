# System design

[Notebook](../README.md) · [Build log](../Build%20Log/README.md) · [Test results](../Test%20Results/README.md) · [Upstream reports](../Reference/Upstream%20Reports.md)

The alpha uses [Tumbleweed’s kernel](Kernel/README.md), GNOME on Wayland and a read-only Btrfs root. I build the packages and the Agama installation medium on OBS. The [workstation design](System%20Core/Distro%20Vision.md) explains my release policy. The [build configuration](Build%20and%20Packaging/README.md) identifies the packages and source repositories.

I keep proposed changes with the components they affect. For example, I have chosen an upstream LTS kernel as a design objective. The kernel in the alpha is still `kernel-default`.

| Section | What I document |
|---|---|
| [Workstation design](System%20Core/Distro%20Vision.md) | Hardware support, release policy and the choice of Tumbleweed |
| [Build and packaging](Build%20and%20Packaging/README.md) | Source repositories, package patterns, openSUSE Build Service (OBS) projects, rebuilds and [openSUSE integration](Build%20and%20Packaging/openSUSE%20Integration.md) |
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

## Configuration and open work

| Component | Current configuration or decision | Work remaining |
|---|---|---|
| [Installer](Installation/README.md) | I retired tik after the two [Agama installations](../Test%20Results/Agama%20VM/README.md). | [Install on wolverine](Installation/README.md#existing-installations) and check the packages I removed after the VM tests. |
| [Power management](System%20Core/Power%20Management.md) | The log directory fix allowed tuned-ppd to start on a fresh installation. | Compare battery life and application latency with the proposed profiles. |
| [Scheduling](Performance/README.md) | I verified that [Benchtop Focus Priority](../Personal/Workstation.md#desktop-settings) changed process priorities when I switched windows. | Measure [frame times and build time](Performance/Benchmarking.md) under load. |
| [Desktop and input](UX%20and%20Desktop/README.md) | I want GDM to follow the user’s lid settings. | Track [GNOME’s work on the login screen](../Build%20Log/2026-12-19.md). |
| [Thunderbolt](System%20Core/Drivers%20and%20Firmware.md#thunderbolt-dock-enumeration) | The package starts a delayed PCI rescan after device authorization. | [Repeat the connection test](../Personal/Thunderbolt%20dock.md#what-i-still-need-to-check) with the local rule removed from both the installed system and the initrd. |

## Checking a change

I wanted to know whether a new installation would pass discard requests through an encrypted disk. On [Build15.8](../Test%20Results/Agama%20VM/Build15.8.md#discard-through-luks) I changed the configuration by hand. On [Build16.1](../Test%20Results/Agama%20VM/Build16.1.md#discard-power-profiles-and-time-zone) I verified that the installer applied the change. I kept the resulting setting in [Storage and updates](Storage/README.md#discard-on-encrypted-storage) and the sequence of changes in the [December 4 log](../Build%20Log/2026-12-04.md).

I keep the [commands and settings for my own computers](../Personal/README.md) with my Linux notes. When a problem also affects the distribution, I link the troubleshooting record to the relevant subsystem.
