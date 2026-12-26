# What I learned from Bluefin

[Notebook](../README.md) · [References](README.md) · [Build configuration](../System%20Design/Build%20and%20Packaging/README.md) · [Build log](../Build%20Log/README.md)

I reviewed Bluefin’s December 8 announcement, “Welcome to the all new Bluefin”, and the project documentation on December 9, 2026. I was particularly interested in how a project tests an update before delivering it to an installed machine. My [Benchtop design](../System%20Design/System%20Core/Distro%20Vision.md) uses a different build and delivery mechanism, but I can still evaluate the test procedure.

## Sources and limits

- Read: the announcement; the documentation's pages on administration, the Control Center, applications and the command line, developer mode, AI, installation, troubleshooting, the sync folder, driver versions, Dakota and Classic; seven blog posts (kernel, LTS and GNOME, Classic and LTS, Homebrew, Flatpak in Brewfiles, reports and changelogs, Dakota Alpha 6); the front pages and READMEs of four repositories (dakota, common, ublue-os/bluefin, chairlift).
I could not retrieve the directory listings for the `system_files` trees and Dakota’s build elements on GitHub. I based this comparison on the documented behavior. I have yet to inspect the individual sysctl, udev, dconf and kernel settings.

## Bluefin as of December 9

- The new Bluefin ("Dakota", in beta, release expected in spring 2027) is built from source on GNOME OS with BuildStream and the Freedesktop SDK, and delivered as an image with bootc. Bluefin Classic stays on Fedora Silverblue; an LTS line and a line on Fedora Hummingbird ("Utah") exist beside them.
- This is a different construction from Benchtop's: one image that is replaced as a whole, where Benchtop installs openSUSE's packages and updates them with transactional-update. What carries over is practice and choice of tools, not code or configuration.

## Changes I am considering

I ordered these proposals by how much they could reduce the work required to get a new installation running reliably. I have yet to select or design them.

1. Updates that are tested before they reach machines.
   - Bluefin: a testing stream built daily and a stable stream promoted from it weekly; promotion waits for a boot check, and a test suite runs over SSH in a QEMU machine against each image (defaults, locked settings, setup scripts, desktop entries, shell configuration).
   - Benchtop now: a package is in repo-tcbl as soon as OBS has built it, and every installed machine takes it at its next update. health-checker rolls back only when a boot fails. The installation is tested by hand ([Test Results](../Test%20Results/Agama%20VM/README.md)).
   - What it would mean: an unattended Agama installation in a virtual machine with a TPM, followed by the check scripts, run automatically; and possibly a testing project on OBS from which packages are released to the one machines use. Whether Agama's profile and OBS's release mechanism carry this is to find out.
2. A problem report the user can send.
   - Bluefin: `ujust report` collects diagnostics, shows them to the user for review and files an issue; `confirm` and `verify` let others add their hardware to a report or confirm a fix. No background telemetry. Its Control Center also copies a short description of the system (image, kernel, desktop, GPU) to the clipboard.
   - Benchtop now: nothing; the diagnostics of December were scripts written for the occasion.
   - What it would mean: first look at openSUSE's own `supportconfig` (package supportutils; to confirm that Tumbleweed has it and what it collects), which would avoid a tool of Benchtop's own. This also serves part 3 of [Application Responsiveness](../System%20Design/Performance/Application%20Responsiveness.md).
3. Curated sets of command-line tools as Brewfiles.
   - Bluefin: Brewfiles shipped in the image (command-line tools, fonts, Kubernetes tools, AI tools, IDEs), applied by the user with `brew bundle`. Since December 2025 Homebrew's own Brewfile format can name Flatpaks as well, a change Bluefin's maintainers made upstream in Homebrew.
   - Benchtop now: Homebrew per user in the home directory; optional sets only as RPM patterns chosen at installation.
   - What it would mean: the [Terminal and CLI](../System%20Design/Applications/Terminal%20and%20CLI.md) research could end in a Brewfile that Benchtop ships as a data file and the user applies, with no system packages and no administrator. To check: whether Flatpaks named in a Brewfile are installed per user.
4. No automatic updates over a metered connection.
   - Bluefin: marking a connection as metered in GNOME Settings pauses its updates.
   - Benchtop now: not known whether transactional-update's timer looks at this; to check.
5. Telling the user what an update changed.
   - Bluefin: `ujust changelogs` lists package changes since the last update, and release pages list the kernel, Mesa, NVIDIA, GNOME and systemd versions of each build.
   - Benchtop now: the notifier asks for a restart and says nothing about the content.
6. Serial devices for administrators.
   - Bluefin: its developer mode adds the user to `dialout` (and to `docker`, `incus-admin`, `libvirt`).
   - Benchtop now: administrators are the members of wheel, and access is given to wheel by rule (I2C). Serial ports (`/dev/ttyUSB*`, `/dev/ttyACM*`) still belong to dialout ([Drivers and Firmware](../System%20Design/System%20Core/Drivers%20and%20Firmware.md)). A rule for wheel would be the same pattern.
7. Small additions to the package set, all command-line.
   - Bluefin has and Benchtop lacks: `trace-cmd`, `wl-clipboard`, `fastfetch`, `virtiofsd`, the guest agents for VMware and Hyper-V (Benchtop has QEMU's and SPICE's).
   - For the evaluation of the patterns ([Build Configuration](../System%20Design/Build%20and%20Packaging/README.md)).
8. Vendor tools for laptops: `asusctl` (ASUS) and `framework_tool` (Framework), which Bluefin shows only on those machines; OpenTabletDriver on request. Benchtop has none of them; whether openSUSE packages them is not checked. Belongs with the hardware work of the custom kernel.
9. A read-only diagnostics server for a local AI agent: `linux-mcp-server` (from RHEL Lightspeed, as Bluefin describes it) gives an agent the logs, services, processes and network state without the right to change anything. Benchtop has llama.cpp with the Vulkan backend. Its license and packaging are not checked; an idea only.

## Leads for the three main goals

- Custom kernel:
  - Bluefin, which builds its own kernel configuration, audited it against Fedora's and Ubuntu's and added more than 1,800 module selections (laptop audio, Wi-Fi, cameras, touchscreens, storage controllers, platform drivers). Benchtop starts from openSUSE's configuration, which avoids that, and should keep to it.
  - Its gaming kernel (Open Gaming Collective) takes only patches that have a path upstream. A rule of that kind is worth having before the linux-surface patches are considered.
  - A kernel signed with the project's own key means each user enrolls that key once, and Epic's anti-cheat does not yet accept Bluefin's key, so those games do not run there. The same would hold for a Benchtop kernel.
  - "Firmware-managed PCI hotplug" was added for laptop suspend and Thunderbolt docks. Benchtop has a workaround for docks (`pci-rescan.service`); which kernel option Bluefin means, and whether openSUSE's kernel has it, is to check.
  - Dakota moved from zram to zswap with a swap file (`/var/swap/swapfile`). Benchtop's hibernation TODO needs a swap file too ([Memory Management](../System%20Design/Performance/Memory%20Management.md)).
  - Smaller: the PC speaker's sound device disabled in WirePlumber after it became the fallback output following a resume.
- GNOME old stable: Bluefin LTS offers GNOME 49 and 50 side by side with testing tags, and discusses landing a release late to get the "one behind" feel. The post does not say how the other GNOME version is built, so there is little to take.
- New packages: items 3 and 7 above.

## Already in Benchtop

- Homebrew without root, per user; Flatpak apps per user from Flathub; distrobox and Podman.
- Automatic updates with rollback, and a notice in place of a forced restart.
- Tailscale; rclone and restic; fwupd; switcheroo-control for two GPUs; Solaar's rules and libratbag; game-controller udev rules; the uinput rule; powertop, sensors, nethogs, sysstat, numactl, dmidecode, bpftrace, perf, stress-ng; the QEMU and SPICE guest agents; Cockpit in the admin set.
- Driverless printing and scanning (ipp-usb, sane-airscan), which Bluefin recommends as well.
- Disk unlocking by TPM, which Bluefin offers as a switch after installation and Benchtop's installer offers at installation.

## Alternatives I decided against

- The image model itself (bootc, BuildStream, GNOME OS): a different distribution.
- Bazaar and the Flatpark remote: decided earlier; Benchtop uses GNOME Software.
- The Control Center (a fork of ChairLift, GPL-3.0-or-later): a graphical tool of Bluefin's own for updates, features, hardware and agents. Several entries above are things it does; the program itself would be custom code to carry.
- `ujust` recipes: Bluefin itself removed most of them in favor of graphical settings. Benchtop documents upstream commands.
- A Secure Boot key of the project's own: Benchtop boots with openSUSE's signed shim and kernel, and needs no enrollment.
- uutils as coreutils; Ghostty or Ptyxis as terminal; IDEs from Homebrew; Docker Engine beside Podman; the cloud-connected help agent and Bluefin's knowledge server.
- Shell integration switched on by a toggle (Starship, zoxide, direnv, mise, aliases for eza, bat and ugrep; bash only). Benchtop's vision has Starship by default, which is still open; Bluefin's experience is that it made this optional and switched Atuin off by default because it caused problems.
- Homebrew behind the system's programs on the PATH (Bluefin, December 2025). Benchtop puts Homebrew first, which is what lets a user choose a newer or pinned tool; noted as a difference, not a recommendation.
- The sync folder (Syncthing behind a switch in the system menu): already an idea in [GNOME Configuration](../System%20Design/UX%20and%20Desktop/GNOME%20Configuration.md); how Bluefin delivers it is not stated.

## Sources

- [Welcome to the all new Bluefin](https://docs.projectbluefin.io/blog/welcome-to-the-all-new-bluefin/) (December 8, 2026)
- Documentation: [administration](https://docs.projectbluefin.io/administration/), [Control Center](https://docs.projectbluefin.io/control-center/), [applications and command line](https://docs.projectbluefin.io/command-line), [developer mode](https://docs.projectbluefin.io/bluefin-dx), [AI](https://docs.projectbluefin.io/ai/), [installation](https://docs.projectbluefin.io/installation/), [troubleshooting](https://docs.projectbluefin.io/troubleshooting/), [sync folder](https://docs.projectbluefin.io/sync-folder/), [driver versions](https://docs.projectbluefin.io/driver-versions/), [Dakota](https://docs.projectbluefin.io/dakota/), [Classic](https://docs.projectbluefin.io/classic/)
- Blog: [kernel](https://docs.projectbluefin.io/blog/killing-the-gamer-kernel/), [LTS with GNOME 49 and 50](https://docs.projectbluefin.io/blog/2026/03/27/bluefin-lts-gnome-49-50/), [Classic and LTS](https://docs.projectbluefin.io/blog/still-roaring-bluefin-classic-and-lts/), [Homebrew and CLI changes](https://docs.projectbluefin.io/blog/upcoming-homebrew-cli-changes/), [Flatpak in Brewfiles](https://docs.projectbluefin.io/blog/flatpak-support-in-brewfiles/), [reports and changelogs](https://docs.projectbluefin.io/blog/automated-reports-changelogs/), [Dakota Alpha 6](https://docs.projectbluefin.io/blog/dakota-alpha-6/)
- Repositories: [projectbluefin/dakota](https://github.com/projectbluefin/dakota), [projectbluefin/common](https://github.com/projectbluefin/common), [ublue-os/bluefin](https://github.com/ublue-os/bluefin), [projectbluefin/chairlift](https://github.com/projectbluefin/chairlift)
