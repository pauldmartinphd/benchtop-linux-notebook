# Build log

I group the build records by the day I did the work. For the current design, see the [subsystem index](../System%20Design/README.md). The entries below follow the work in order, including experiments I later abandoned. Each opens with a summary followed by the record for that day.

[September](#september-2026) · [October](#october-2026) · [November](#november-2026) · [December](#december-2026) · [Agama tests](../Test%20Results/Agama%20VM/README.md)

I reconstructed the entries through October 6 from commit histories, OBS revisions, design notes and the audit in my notes vault. From October 12 onward I also had the working-session record. Times are US Eastern. I give the date of the work where it differs from the commit date.

I use the repository names in the [package source index](../System%20Design/Build%20and%20Packaging/README.md#source-repositories) and [this notebook](https://github.com/pauldmartinphd/benchtop-linux-notebook) to identify commits. For OpenRGB, nmap and health-checker I recorded the OBS revision.

## Before September 3

I have no daily records before the September import. I reconstructed this background from an October 25 export of a design summary last updated September 15 and the [NixOS proposal](../Reference/NixOS-Based%20Distro%20Build%20Plan.md).

I wanted a publicly available workstation distribution with a small immutable base. I compared NixOS Unstable with openSUSE Aeon and MicroOS, particularly the integration testing and risk of a package change breaking the system. An earlier note described a problem with MicroOS snapshots created after a long period of inactivity. The system created the snapshots but did not mark them bootable. I had recorded that problem as resolved.

The August 15 decision was “Aeon now, NixOS later”. My early plan was to adopt a long-term kernel three to six months after its LTS designation, update it about once a year and follow the preceding GNOME release twice a year. I planned to use Btrfs with a separate home subvolume, Flatpak and AppImage for desktop software and Nix for user packages. I later chose Homebrew and rejected the move to NixOS.

## Days

I group the daily entries by month. The section links lead to the design as it evolved.

### September 2026

I tried Slowroll and then Tumbleweed, built the first image and began packaging the settings.

| Date | Work | Section |
|---|---|---|
| [2026-09-03](2026-09-03.md) | Importing the original design | [Design](../System%20Design/System%20Core/Distro%20Vision.md) |
| [2026-09-04](2026-09-04.md) | Settings and build automation | [Build](../System%20Design/Build%20and%20Packaging/README.md) |
| [2026-09-07](2026-09-07.md) | Choosing Tumbleweed | [Build](../System%20Design/Build%20and%20Packaging/README.md) |
| [2026-09-14](2026-09-14.md) | The first image and pattern | [Build](../System%20Design/Build%20and%20Packaging/README.md) |
| [2026-09-16](2026-09-16.md) | Encryption during installation | [Installation](../System%20Design/Installation/README.md) |
| [2026-09-18](2026-09-18.md) | Huge pages, browser policy and tik | [Memory](../System%20Design/Performance/Memory%20Management.md) |
| [2026-09-19](2026-09-19.md) | Starting the installer through GDM | [Boot services](../System%20Design/System%20Core/Boot%20and%20Init.md) |
| [2026-09-21](2026-09-21.md) | Webhooks and the graphical target | [Build](../System%20Design/Build%20and%20Packaging/README.md) |
| [2026-09-22](2026-09-22.md) | Installer modules and branding | [Installation](../System%20Design/Installation/README.md) |
| [2026-09-23](2026-09-23.md) | Live login and name resolution | [Networking](../System%20Design/Networking/README.md) |
| [2026-09-24](2026-09-24.md) | Repository and update policy | [Build](../System%20Design/Build%20and%20Packaging/README.md) |
| [2026-09-25](2026-09-25.md) | Development tools and manuals | [Applications](../System%20Design/Applications/README.md) |
| [2026-09-26](2026-09-26.md) | Organizing the design and language tools | [Design](../System%20Design/System%20Core/Distro%20Vision.md) |
| [2026-09-27](2026-09-27.md) | Package selection and per-user Flathub | [Applications](../System%20Design/Applications/README.md) |
| [2026-09-29](2026-09-29.md) | Settings that need no boot parameter | [Kernel](../System%20Design/Kernel/README.md) |

### October 2026

Testing an installed system exposed differences between the image settings and the files left on disk. I began moving configuration out of the image build.

| Date | Work | Section |
|---|---|---|
| [2026-10-03](2026-10-03.md) | Hibernation under Secure Boot | [Kernel](../System%20Design/Kernel/README.md) |
| [2026-10-06](2026-10-06.md) | Selecting a snapshot after a failed boot | [Storage](../System%20Design/Storage/README.md) |
| [2026-10-12](2026-10-12.md) | Optional patterns and snapshot gating | [Build](../System%20Design/Build%20and%20Packaging/README.md) |
| [2026-10-13](2026-10-13.md) | USB emulation and flash programming | [Hardware](../System%20Design/System%20Core/README.md) |
| [2026-10-19](2026-10-19.md) | Evaluating kmscon | [Boot services](../System%20Design/System%20Core/Boot%20and%20Init.md) |
| [2026-10-21](2026-10-21.md) | Repository selection and the NixOS decision | [Design](../System%20Design/System%20Core/Distro%20Vision.md) |
| [2026-10-22](2026-10-22.md) | JACK clients under PipeWire | [Audio](../System%20Design/System%20Core/Audio.md) |
| [2026-10-25](2026-10-25.md) | Hardware rules and an installation test | [Hardware](../System%20Design/System%20Core/README.md) |
| [2026-10-26](2026-10-26.md) | Discard and SELinux labels | [Storage](../System%20Design/Storage/README.md) |
| [2026-10-27](2026-10-27.md) | Changes to the self-installing image | [Installation](../System%20Design/Installation/README.md) |
| [2026-10-28](2026-10-28.md) | Conditions for moving to Agama | [Installation](../System%20Design/Installation/README.md) |
| [2026-10-29](2026-10-29.md) | First-boot checks and gaming settings | [Hardware](../System%20Design/System%20Core/README.md) |
| [2026-10-30](2026-10-30.md) | Moving configuration into RPMs | [Build](../System%20Design/Build%20and%20Packaging/README.md) |

### November 2026

I compared the installed workstation with new builds, investigated startup and desktop behavior, and built the first Agama medium.

| Date | Work | Section |
|---|---|---|
| [2026-11-01](2026-11-01.md) | Container runtimes | [Applications](../System%20Design/Applications/README.md) |
| [2026-11-02](2026-11-02.md) | Installer maintenance and upstream reports | [Upstream reports](../Reference/Upstream%20Reports.md) |
| [2026-11-03](2026-11-03.md) | A restart during suspend | [Boot services](../System%20Design/System%20Core/Boot%20and%20Init.md) |
| [2026-11-04](2026-11-04.md) | Battery use at the disk prompt | [Boot services](../System%20Design/System%20Core/Boot%20and%20Init.md) |
| [2026-11-05](2026-11-05.md) | Focus priority and desktop integration | [Performance](../System%20Design/Performance/README.md) |
| [2026-11-06](2026-11-06.md) | Restoring the build and detecting docks | [Hardware](../System%20Design/System%20Core/README.md) |
| [2026-11-07](2026-11-07.md) | Browser and office suite | [Applications](../System%20Design/Applications/README.md) |
| [2026-11-08](2026-11-08.md) | Hibernation and fingerprint authentication | [Security](../System%20Design/Security/README.md) |
| [2026-11-13](2026-11-13.md) | Panic display and Waydroid | [Kernel](../System%20Design/Kernel/README.md) |
| [2026-11-14](2026-11-14.md) | Shell extensions | [Desktop](../System%20Design/UX%20and%20Desktop/README.md) |
| [2026-11-15](2026-11-15.md) | PackageKit after an update | [Storage](../System%20Design/Storage/README.md) |
| [2026-11-17](2026-11-17.md) | Fonts and a freeze at logout | [Desktop](../System%20Design/UX%20and%20Desktop/README.md) |
| [2026-11-19](2026-11-19.md) | Dock behavior after resume | [Hardware](../System%20Design/System%20Core/README.md) |
| [2026-11-20](2026-11-20.md) | Tumbleweed’s installer plans | [Installation](../System%20Design/Installation/README.md) |
| [2026-11-21](2026-11-21.md) | Filing the clock and boot entry reports | [Upstream reports](../Reference/Upstream%20Reports.md) |
| [2026-11-28](2026-11-28.md) | Building the network installer | [Installation](../System%20Design/Installation/README.md) |

### December 2026

I installed the system twice under emulation, checked the changes on the second installation and retired the earlier image. On December 21 I checked the available drivers while [configuring my mouse](../Personal/Razer%20mouse.md).

| Date | Work | Section |
|---|---|---|
| [2026-12-03](2026-12-03.md) | Recovering the graphical login | [Boot services](../System%20Design/System%20Core/Boot%20and%20Init.md) |
| [2026-12-04](2026-12-04.md) | Two successful Agama installations | [Installation tests](../Test%20Results/Agama%20VM/README.md) |
| [2026-12-05](2026-12-05.md) | Verification and retirement of tik | [Installation tests](../Test%20Results/Agama%20VM/README.md) |
| [2026-12-08](2026-12-08.md) | Touchpad acceleration | [Input devices](../System%20Design/UX%20and%20Desktop/Input%20Devices.md) |
| [2026-12-09](2026-12-09.md) | Application stalls and desktop requirements | [Performance](../System%20Design/Performance/README.md) |
| [2026-12-12](2026-12-12.md) | Reviewing the cryptographic defaults | [Security](../System%20Design/Security/README.md) |
| [2026-12-19](2026-12-19.md) | SSH and the closed lid at login | [Boot services](../System%20Design/System%20Core/Boot%20and%20Init.md) |
| [2026-12-21](2026-12-21.md) | Checking Razer mouse support in libratbag and OpenRazer | [Input devices](../System%20Design/UX%20and%20Desktop/Input%20Devices.md#razer-mice) |
