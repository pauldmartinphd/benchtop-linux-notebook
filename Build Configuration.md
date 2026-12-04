# Technicomp Benchtop Linux — Build Configuration

The openSUSE Build Service uses KIWI to build Benchtop’s immutable GNOME workstation image from a tested Tumbleweed snapshot. It retrieves the package sources from GitHub through scmsync and builds the image once it can resolve the full package set. Installed systems receive updates through transactional-update.

## Base distribution

The build uses openSUSE Tumbleweed through the repository `openSUSE:Factory/snapshot`. That repository is the openQA-tested Tumbleweed snapshot, and it provides every package as a real, built binary. A kiwi image build requires real binaries, which is the reason Tumbleweed is used rather than Slowroll.

Slowroll was evaluated first and rejected as a build base. On the Build Service, Slowroll's packages are provided through download-on-demand repositories (`openSUSE:Tumbleweed/slowroll` and `openSUSE:Tumbleweed/slowroll-next`), and image builds cannot install download-on-demand binaries. openSUSE produces its own Slowroll installation image only by first copying the required binaries into a staging project. Building against `openSUSE:Factory/snapshot` avoids that entirely, and it is the same base openSUSE's Aeon image uses, from which this image is derived.

## Source repositories

The build is composed of public repositories under github.com/TechnicompLabs. Most map to a single Build Service package; benchtop-scheduler and benchtop-themes hold one package per subdirectory (scmsync with `?subdir=`).

- `benchtop-settings` builds `tc-benchtop-settings`, a configuration package whose files are installed directly from `Source0` onward, without a tarball. It also adds the TCBL package repository (`repo-tcbl`, at priority 90, above the openSUSE repositories) and ships the repository's signing key, which the image build imports. It also carries udev rules and programs copied unchanged from other projects for hardware support, which `upstream.list` records and `scripts/check-upstream` compares with upstream before every push, from a pre-push hook (see the repository's `UPSTREAM.md`), and the `brew` command that installs Homebrew for each user on first use.
- `benchtop-patterns` builds `patterns-tc-benchtop`, which produces the metapackages `patterns-tc-benchtop-base`, `patterns-tc-benchtop-admin` and `patterns-tc-benchtop-languages`. The image depends on the base metapackage. The other two are optional sets, which the installer offers and installs during the installation, or which can be installed later: remote administration and servers (Cockpit, the Samba and NFS servers, container image and infrastructure tools, database clients), and programming languages.
- `benchtop-branding` builds `tc-benchtop-branding`, the wallpaper, and `distribution-logos-tc-benchtop`, the Technicomp logos, which take the place of openSUSE's `distribution-logos-openSUSE-Tumbleweed` so that openSUSE's boot splash, login screen and icons show them. Since December 4 also `grub2-branding-tc-benchtop`, the boot menu theme of the installer medium (below, "Move to Agama").
- `benchtop-installer` builds `tik-config-benchtop`, the configuration and modules of tik, the image's installer, as `tik-config-Aeon` is Aeon's. It requires tik's own modules where TCBL uses them unchanged, since November 2 including both encryption modules. Moved October 30 from the image's `config.sh` and `root/`, files unchanged, since tik remains the installer alongside Agama for a long time.
- `benchtop-scheduler` builds `system76-scheduler`, from a pinned upstream commit (2.0.2 and later fixes; sources and vendored crates made by `update-sources.sh`), and `gnome-shell-extension-benchtop-focus-priority`, Benchtop Focus Priority, TCBL's fork of Ossian Winter's s76-scheduler extension, which reports the focused window to the scheduler. Added November 5; tc-benchtop-settings enables both, and the base pattern requires them.
- `benchtop-themes` builds third-party themes and fonts from their GitHub upstreams: `adw-gtk3-theme`, `yaru-theme` (in place of openSUSE's 24.04.0), `kvantum-theme-libadwaita`, `kvantum-theme-yaru-colors`, `ubuntu-sans-fonts`, `ubuntu-sans-mono-fonts`, `sarasa-gothic-fonts` (November 17), and `gnome-shell-extension-benchtop-theme-switcher`, TCBL's fork of Mukul Joshi's light/dark switcher. The sources are remote assets (`#!RemoteAsset` before a `Source:` URL) that OBS downloads and checks; a daily GitHub Actions job moves each package to its upstream's newest release or commit. Added November 5. See [Theming](UX%20and%20Desktop/Theming.md).
- `benchtop-image` builds `tc-benchtop-image`, the kiwi image description. It is an oem, btrfs read-only-snapshot layout derived from Aeon.

Each package is connected to its repository by an scmsync entry in its `_meta`:

```
<scmsync>https://github.com/TechnicompLabs/<repo>#main</scmsync>
```

The image description uses `<source path="obsrepositories:/">` for its repository, so the packages come entirely from the repository paths configured in the project metadata. The base is therefore controlled by the project metadata, and `config.kiwi` contains no repository URLs.

## Build Service project structure

```
home:technicomp:benchtop            # repository openSUSE_Tumbleweed -> path openSUSE:Factory/snapshot
  tc-benchtop-settings
  patterns-tc-benchtop
  tc-benchtop-branding
home:technicomp:benchtop:images     # Type: kiwi; repository openSUSE_Tumbleweed
  tc-benchtop-image                 #   paths: home:technicomp:benchtop/openSUSE_Tumbleweed, openSUSE:Factory/snapshot
```

The image resides in its own subproject because a kiwi build requires `Type: kiwi` in the project configuration, and applying that setting to the base project would interfere with the ordinary RPM builds there.

## Provider preferences

Several capabilities that the package set requires can be satisfied by more than one package. The Build Service reports these as "have choice" and does not choose on its own. They are resolved in the project configuration of `home:technicomp:benchtop:images`:

```
Prefer: helm
Prefer: plymouth-branding-openSUSE
Prefer: openSUSE-release-appliance
Prefer: tik-config-benchtop
```

`helm` (Helm 4) is preferred over `helm3`, the Helm 3 series, which also provides `helm`. `plymouth-branding-openSUSE` selects the openSUSE boot-splash branding. `openSUSE-release-appliance` selects the appliance release flavor; it is an interim choice, and the system's name comes from repo-tcbl's `openSUSE-release` (a link to openSUSE's with NAME and PRETTY_NAME changed). `tik-config-benchtop` selects TCBL's installer configuration (repository benchtop-installer) among the packages that provide `tik-config`.

The logos need no preference line, although openSUSE:Factory's own configuration prefers `distribution-logos-openSUSE-Tumbleweed`: the pattern requires `tc-benchtop-branding`, which requires `distribution-logos-tc-benchtop` by name, and the Build Service resolves such single-provider requirements before it makes any choice, so the `distribution-logos` capability is already provided when a choice would arise.

## Automatic rebuilds

A push to any repository rebuilds its package immediately rather than waiting for the scmsync poll. This is configured with one Build Service workflow token and one organization-level GitHub webhook. The GitHub token requires only the `repo:status` scope, so that the Build Service can report build results back onto the commits.

```
osc token --create --operation workflow --scm-token <GITHUB_PAT>   # prints an id and a secret
```

A single webhook is added under TechnicompLabs -> Settings -> Webhooks, using that id and secret:

- Payload URL: `https://build.opensuse.org/trigger/workflow?id=<id>`
- Content type: `application/json`
- Secret: `<secret>`
- Event: push

If the GitHub token expires, pushes stop reaching the Build Service with no error shown on GitHub. The first one, a classic token named "OBS Workflow", expired on October 24, 2026, and none of the pushes from October 25 to 27 synced. Its replacement (October 27) has no expiration date and, like the first, only the `repo:status` scope. To replace a token: create a new classic token with only `repo:status`, create a new workflow token with it (above), put the new id and secret into the webhook, then delete the old workflow token (`osc token --delete <id>`) and the old GitHub token. Neither token is stored in any repository. When the webhook is not working, `osc service remoterun` (below) syncs a package by hand.

Each repository contains a `.obs/workflows.yml` naming its own project and package. The `trigger_services` step makes the Build Service retrieve the pushed commit before it builds; `rebuild_package` would only rebuild the source it already holds:

```yaml
rebuild_on_push:
  steps:
    - trigger_services:
        project: <project>
        package: <package>
  filters:
    event: push
    branches:
      only:
        - main
```

## Common commands

```
osc results home:technicomp:benchtop:images                                    # image status
osc buildinfo home:technicomp:benchtop:images tc-benchtop-image openSUSE_Tumbleweed x86_64 \
  2>&1 | grep -iE "nothing provides|unresolvable|have choice"                   # unmet dependencies or provider choices
osc getbinaries home:technicomp:benchtop:images tc-benchtop-image openSUSE_Tumbleweed x86_64   # download the built image
osc service remoterun home:technicomp:benchtop <package>                        # force scmsync to retrieve source again
osc rebuild <project> <package>                                                 # force a rebuild
osc cat <project> <package> <file>                                             # display the source the Build Service holds
```

## Notes on build behaviour

The image resolves against a single tested Tumbleweed snapshot, so the whole package set is internally consistent at build time. The update cadence is determined by which snapshot the build targets; it currently follows the latest tested Tumbleweed snapshot and can be slowed by pinning to a fixed snapshot.

When a package requires a capability that several packages provide, the build fails with "have choice" until a `Prefer` line selects one. This is expected, and is not a missing-package error.

## Current state

The image resolves cleanly against `openSUSE:Factory/snapshot` and builds. Remaining work, in rough order: a `tc-benchtop-release` package to give the system its own identity in place of `openSUSE-release-appliance`; a custom kernel; and implementing the GNOME old stable (n−1) policy. Pinning the whole Tumbleweed snapshot was noted as an interim option, but it also holds back the rest of the package set; it does not by itself implement a separately maintained GNOME branch.

### Patterns

#TODO — Evaluate the package groupings in the patterns

- Now: benchtop-patterns builds three metapackages. The base pattern, which the image requires, has 468 `Requires`; admin (remote administration and servers) has 24, and languages 70. Everything added since October went into base, including system76-scheduler and Benchtop Focus Priority, the themes (adw-gtk3, the Yaru set, Kvantum for Qt 6 and Qt 5, KvLibadwaita, KvYaru-Colors) and the Ubuntu Sans fonts.
- To decide: what stays in base, what becomes an optional pattern, and which optional patterns the installer offers (tik's package-set modules now, Agama's `user_patterns` after the move).

### Build monitoring

#TODO — A daily check of the OBS build results

- The image was unresolvable from October 31 to November 5 (malcontent deleted from Factory) and nobody was told: OBS sends no notice when a package or image becomes unresolvable or fails.
- Possible form: a scheduled GitHub Actions job that reads the public build results of home:technicomp:benchtop and home:technicomp:benchtop:images (`https://build.opensuse.org/public/build/<project>/_result`, which needs no credentials) and fails, so that GitHub notifies, when anything is `unresolvable`, `failed` or `broken`. Where it lives and how it notifies are not decided.

### Custom kernel

The main reason for a TCBL kernel is hardware: driver support, and the [linux-surface](https://github.com/linux-surface) patches for Microsoft Surface devices. Hibernation and the items below would ride on it, but do not on their own decide it.

#TODO — Driver support and the linux-surface patches

- Which drivers and patches, and how the kernel follows Tumbleweed's: not yet worked out.

#TODO — Maybe: a QR code on the kernel's panic screen

- This records an idea, not a decision.  Fedora 42 shows a QR code with the kernel's error trace when the kernel panics (drm_panic), and Fedora 45 adds a web page that decodes it on the phone that scans it, explains it, and opens a pre-filled bug report ([Fedora change DrmPanicFrontend](https://fedoraproject.org/wiki/Changes/DrmPanicFrontend); the decoding happens in the browser, and the trace is not sent to the server).
- openSUSE's kernel (7.3.3, November 13, 2026) has the panic screen (`CONFIG_DRM_PANIC=y`) showing the last kernel messages (`CONFIG_DRM_PANIC_SCREEN="kmsg"`), but no QR code, which needs Rust in the kernel (`CONFIG_DRM_PANIC_SCREEN_QR_CODE`, with the decoding page's address in `CONFIG_DRM_PANIC_SCREEN_QR_CODE_URL`).  So it would come with the TCBL kernel.
- The page is AGPL-3.0 (<https://github.com/JoseExposito/drm-panic-frontend>), a static site whose bug-tracker link is set when it is built, so TCBL could host its own copy pointing at TCBL's issue tracker.
- Whether amdgpu draws the panic screen on silversurfer is not checked.  With `kernel.panic=5`, the screen stays for 5 seconds before the restart.

#TODO — Hibernation with Secure Boot

- Upstream route, preferred if it lands (November 8, 2026): Matthew Garrett's patch set lets a locked-down kernel hibernate, so openSUSE's own kernel, lockdown included, could hibernate and the custom-kernel route below would not be needed for this. The kernel signs the hibernation image with a key it creates in the TPM and keeps from user space. To stop an older kernel from reaching that key, the boot stub extends PCR 5 with a marker before the firmware caps PCR 5 at ExitBootServices, and the key's creation is proved by a TPM-signed audit of the session. Reported in LWN, "Locking down hibernation for the winter" (Daroc Alden, November 6, 2026). Status: first version, reviewed; a second version is needed. Track it into mainline and then into Tumbleweed's kernel.
- It needs firmware that caps PCR 5; James Bottomley noted that his 2019 Dell XPS 13 does not. To check on silversurfer: whether the firmware's event log has the ExitBootServices events in PCR 5 (`sudo tpm2_eventlog /sys/kernel/security/tpm0/binary_bios_measurements`).
- Consequence for TCBL, inferred and not tested: tik seals to PCR 5 (below), but sdbootutil's pcrlock policy drops PCR 5 ("PCRs 5 dropped from the policy (component mapping)", seen on silversurfer on November 15, 2026), so the marker may not matter for disks enrolled by sdbootutil. Check which PCRs the policy covers when the patch reaches Tumbleweed.
- The swap file and resume items below apply either way.
- openSUSE's kernels lock themselves down whenever they boot with Secure Boot (a SUSE patch, `CONFIG_LOCK_DOWN_IN_EFI_SECURE_BOOT`), and a locked-down kernel refuses to hibernate. Upstream has no such trigger. Build the TCBL kernel without it, and sign it with TCBL's own key, enrolled once per machine through MOK.
- Module and kexec signatures stay enforced without lockdown. With Secure Boot on, the upstream IMA architecture policy (`CONFIG_IMA_ARCH_POLICY`, already on in openSUSE's config) requires signed modules and kexec images and refuses the older `kexec_load` call, which cannot be signature-checked. `CONFIG_STRICT_DEVMEM` and `CONFIG_IO_STRICT_DEVMEM` are on as well. The rest of what lockdown blocks, such as MSR writes, direct I/O port and PCI access, ACPI table overrides and full debugfs access, is allowed unless the setting below turns lockdown on.
- Setting toggle: hibernation (no lockdown, the default) or lockdown. The setting raises lockdown early in the initrd by writing `integrity` to `/sys/kernel/security/lockdown`, with no kernel command line flag. It has to run before systemd looks for a hibernation image, so that a locked-down boot never resumes one. Root can turn the setting off for the next boot, so unlike openSUSE's automatic lockdown it protects only the running kernel.
- Hibernation swap: a swap file sized to RAM, in its own Btrfs subvolume on the encrypted root (`btrfs filesystem mkswapfile`; a subvolume that holds a swap file cannot be snapshotted). zram stays the everyday swap at the higher priority; systemd ignores zram when it picks the swap to hibernate to.
- Resume: systemd stores the swap file's location in the `HibernateLocation` EFI variable and resumes from it in the initrd once the TPM has unlocked the disk, so no `resume=` flag is needed.
- TPM: tik's `post/15-encrypt` seals the disk key to PCRs 4, 5, 7 and 9; sdbootutil's own pcrlock policy, which re-enrollment and `update-predictions` write, drops PCR 5, and PCR 9 when it cannot predict it (silversurfer, November 15, 2026); and shim records in PCR 7 the certificate that verified each image it checks. A kernel signed with TCBL's key instead of openSUSE's changes PCR 7, so the seal has to be updated when a system switches kernels. Check whether sdbootutil's prediction handles that; if not, that boot asks for the recovery key.
- Test on hardware that hibernation still succeeds when zram is well filled. See ZRAM Hibernate in [Memory Management](Performance/Memory%20Management.md#zram-hibernate).

#TODO — IOMMU defaults

- Keep upstream's `CONFIG_INTEL_IOMMU_DEFAULT_ON=y`, which openSUSE's config turns off, and then drop `intel_iommu=on` from the kernel command line in `config.sh`.
- Keep openSUSE's `CONFIG_IOMMU_DEFAULT_PASSTHROUGH=y` (upstream's x86 default is `CONFIG_IOMMU_DEFAULT_DMA_LAZY`). This is what `iommu=pt` sets: devices inside the machine get unrestricted DMA, and devices behind ports the firmware marks as external (Thunderbolt, USB4) are always translated.

#TODO — USB device emulation (dummy_hcd)

- `raw-gadget` (`CONFIG_USB_RAW_GADGET`) lets userspace emulate arbitrary USB devices. openSUSE builds it as a module, and it is already in the image (kernel-default), along with the configfs and legacy gadget modules (`g_hid`, `g_ether`, `g_mass_storage`, the `usb_f_*` functions, `gadgetfs`, `libcomposite`). There is no separate kernel-default-extra in Tumbleweed; kernel-default carries them.
- What is missing is a controller to bind to. A desktop or laptop has host ports, not a USB Device Controller, so raw-gadget and the configfs gadgets have nothing to attach to. The physical UDCs in the image (`dwc3`, `musb_hdrc`, `pch_udc`) only matter where the board firmware exposes a peripheral or OTG controller, which is uncommon on x86.
- `dummy_hcd` (`CONFIG_USB_DUMMY_HCD`) is the virtual controller that removes the hardware requirement: it emulates a host and a device controller in software on the same machine, so a gadget can be emulated and used locally. openSUSE does not build it at any level, so the custom kernel adds it as `CONFIG_USB_DUMMY_HCD=m`.
- Permissions and on-demand loading of `/dev/raw-gadget` are in [Drivers and Firmware](System%20Core/Drivers%20and%20Firmware.md#usb-device-emulation-raw-gadget).

#TODO — Firmware flashing (flashrom)

- `flashrom` is in the base set. It works now with external USB programmers; the internal programmer, the board's own SPI flash, is blocked by two kernel defaults.
- Kernel lockdown: openSUSE raises integrity lockdown under Secure Boot (`CONFIG_LOCK_DOWN_IN_EFI_SECURE_BOOT`, see Hibernation above), which blocks `/dev/mem`, `/dev/port` and `ioperm`/`iopl`. The internal programmer needs those, so on the current image flashrom cannot reach the onboard flash. Building the kernel without that trigger, which hibernation needs anyway, restores the access; `CONFIG_DEVMEM` and `CONFIG_DEVPORT` are already on.
- The spi-intel driver: `CONFIG_SPI_INTEL_PCI=m` binds the PCH flash controller at `00:1f.5` and routes flashrom through the kernel MTD device, which drops flash-descriptor regions, protected-range handling and write-protection control; with `CONFIG_IO_STRICT_DEVMEM=y` its MMIO is also closed to `/dev/mem`. Keep the module from auto-binding (a modprobe blacklist, in [Drivers and Firmware](System%20Core/Drivers%20and%20Firmware.md#firmware-flashing-flashrom)), or unbind it before flashing.
- `CONFIG_STRICT_DEVMEM=y` is on, but it still allows device (non-RAM) memory through `/dev/mem`, so it is not itself the blocker and the old `iomem=relaxed` workaround is not needed.

### Installer

The image is its own installer. tik, Aeon's installer, copies the built image to the target disk with systemd-repart, encrypts the root as it writes it, and enrolls the TPM and a recovery key. TCBL tik modules offer the optional package sets (admin, languages) during the installation and ask for the host name. Storage is limited to one whole disk.

TCBL changes to the installation, in `tik-config-benchtop` (until October 30 in `config.sh`):

- Discard. systemd-repart's generated fstab puts a plain `discard` on every Btrfs entry, which is synchronous discard ([systemd issue 38829](https://github.com/systemd/systemd/issues/38829)); on the first installed test system it made the desktop stall, with services timing out and crashing. Each `MountPoint=` in `repart.d/50-root.conf` ends in `discard=async`, which Btrfs applies after repart's `discard`, as the issue suggests. With `--empty=force`, repart discards the whole disk and still has mkfs.btrfs discard the new root again (its discard-only-once check, systemd 260, counts only per-partition discards); the copy step sets `SYSTEMD_REPART_MKFS_OPTIONS_BTRFS=--nodiscard`, which is systemd-repart's documented way to pass options to mkfs.btrfs. Aeon uses the same tik, the same `50-root.conf` and the same systemd, so its installs probably get the same fstab; not confirmed on an Aeon system.
- Progress. A window follows tik's log for the whole installation, and the copy shows a percentage, the amount copied and the time taken, from the bytes mkfs.btrfs has read against the copy's size, which `config.sh` measures when the image is built. Upstream showed only "Deploying OS Image" for the whole copy.
- The live session. Its zypper and man caches and its journal are not copied (`ExcludeFiles=`), and its log files are removed from the installed system; accounts made with "Create User" and their homes are kept.
- SELinux. The copy carries the USB's labels, including what the live session created, and the optional sets are installed with the USB's policy loaded. The installer creates `/etc/selinux/.autorelabel`, so openSUSE's selinux-autorelabel (required by microos-tools) relabels the root snapshot, `/etc` and `/var` in the initrd at the first boot and the other file systems before `local-fs.target`. On the first installed test system, `/var/log/tuned` had the wrong type and tuned-ppd could not start.
- Copies of upstream code. TCBL replaces two tik functions with changed copies (`dump_image_repart_self`, for discard and progress, and `cleanup`, so that a failed or cancelled installation returns to the login screen instead of powering off) and ships a changed copy of Aeon's `repart.d` layout. The package's `%check` compares the upstream originals with checksums of the versions the copies are based on and stops the build when one changes; OBS rebuilds the package when tik or `systemd-repart-branding-Aeon` changes. Since November 2 the encryption modules are tik's own; TCBL's one change to them, `reboot-on-error no`, was dropped.
- Disk password. With the TPM in use, `post/16-tcbl-passphrase` asks after tik's encryption step whether the user wants a disk password of their own as well, which opens the disk at the same prompt as the recovery key (for example when the TPM refuses after a firmware or Secure Boot change). It is added with `cryptsetup luksAddKey` and tik's temporary key, as tik adds its own passphrase when there is no TPM. Added November 5; tested with stand-ins for tik's dialogs, not yet in an installation.
- Dropped November 2: the `wipefs` and `udevadm settle` that ran before the copy (added September 22, when the copy failed on a disk that already had partitions). systemd-repart in `main` now rereads the partition table after wiping the disk, to avoid `EBUSY` later; that change is after v262, and Tumbleweed has 261.4. Until it reaches Tumbleweed, an installation onto a disk that already has partitions may fail with "Device or resource busy"; if it does, restore the two lines.

#TODO — Move to Agama

- Decided November 28, 2026 (Paul): move now, ahead of the two conditions of October 28 (Agama is Tumbleweed's default: announced for the end of 2026, not yet; multi-device Btrfs: still not in Agama). TCBL builds its own Agama medium with a TCBL product; the medium only installs (no live session); offline from the start; an online-only installer was considered the same day and dropped (Wi-Fi firmware, and Agama's product repositories have no priorities); tik and the oem image stay until an Agama installation passes in a VM and on silversurfer.
- What Agama offers (its source, November 27): a product file in `/usr/share/agama/products.d/` sets the installation repositories, mandatory patterns, the patterns offered to the user (`user_patterns`), the disk layout and the EFI boot loader (`boot: default_efi_bootloader`, systemd-boot since Agama 21). Kalpa and MicroOS are read-only Btrfs products of this kind. A product's logo and stylesheet go in `/usr/share/agama/web_ui/assets/`. Product repositories have no priority setting. Corrected the same day, from Agama's code (November 27): Agama uses the medium it booted from as the offline repository when that medium has an `/install` directory (`/run/initramfs/live/install`); `installation_labels` is read but no longer used. With that medium present, Agama still adds every product repository that it can reach over the network. Agama installs recommended packages unless the installation's settings say `onlyRequired`; the product file has no such setting, and TCBL is built without recommended packages.
- Offline medium, as openSUSE builds `TW-offline-installer`: a KIWI live image whose name starts with `agama-installer`, which baseiso-containment's post-build hook wraps into an rpm `baseiso-<name>` (`/usr/libexec/base-isos/`); then product-composer (a `.productcompose` build with `iso: base:`) copies the package tree into the image's `/install` with `mksusecd`. The volume label must be `Install-<profile>-<arch>`, because the live image boots from that label (Agama's `config.sh` and `fix_bootconfig`); for TCBL, `Install-TCBL-x86_64`. The hook works only for images with a flavor: the image is Agama's `agama-installer` with a `TCBL` profile, wrapped as `baseiso-agama-installer-TCBL`. product-composer does not resolve dependencies.
- Steps:
  1. Product: `agama-products-tcbl` in benchtop-installer (`agama-products-tcbl/`), done November 28 and built on OBS: `tcbl.yaml` (id TCBL, `tc-benchtop_base` mandatory, admin and languages offered, MicroOS's and Kalpa's disk layout, systemd-boot) and the logo. It names no online repositories (decided November 28, as SLES's product file): Agama then installs only what the medium has, so TCBL's builds of openSUSE packages have no competitor and recommended packages, which are not on the medium, are not installed.
  2. Installer image, written November 28, not built: `agama-installer` in the new project home:technicomp:benchtop:installer (decided November 28), a link to openSUSE:Factory's package with one patch that adds a `TCBL` profile (flavor): openSUSE's, with `agama-products-tcbl` in place of `agama-products-opensuse`. Source in benchtop-installer `agama-installer/`; the package lives on OBS. The project's configuration (`_obs-meta/benchtop-installer.meta.xml` and `.prjconf`) sets its `images` repository up for kiwi with baseiso-containment and its `product` repository for product-composer, and removes `productcompose-onlydirectrepos`, which openSUSE:Factory's configuration sets for every project built against it and which would hide Tumbleweed's packages behind openSUSE:Factory/snapshot. openSUSE:Factory's own `images` and `product` blocks do not apply to other projects: OBS evaluates each configuration in a repository path with that project's own repository name (seen in the project's `_buildconfig`). OBS applies a link's patch with `patch` without `-p`, so file names are taken without directories, and files in the link package replace the target's (`BSSrcServer/Link.pm`). Not verified by a build.
  3. Offline medium, written November 28, not built: `tc-benchtop-installer` (benchtop-installer `tc-benchtop-installer/`), a `.productcompose` with `iso: base: agama-installer-TCBL` and `volume_id: Install-TCBL-x86_64`. Its package list is written by `update.sh` with zypper (the three patterns' packages, without recommended ones, from the TCBL and Tumbleweed repositories) and regenerated once a day by a GitHub workflow, as OBS builds have no network. product-composer's `installcheck` only reports (its schema accepts nothing but `ignore_errors`); a package that the list names and the repositories lack fails the build. The script's zypper part has not been run yet.
  4. What `config.sh` does, on an Agama installation (from the code, November 28): Agama sets snapper's limits itself, to the same values (`Yast2::FsSnapshot`: `NUMBER_LIMIT=2-10`, `NUMBER_LIMIT_IMPORTANT=4-10`, `TIMELINE_CREATE=no`), and writes the console font of the chosen language to `/etc/vconsole.conf`. The fstab script (kiwi issue 945), `ro=vfs` and the `/etc` relabel are kiwi workarounds: outside kiwi, read-only-root-fs's own scriptlets create the `/etc` subvolume and `/boot/writable` and change `ro` to `ro=vfs`. Left: the build stamp, which nothing reads. To check on an installation: those points, SELinux labels, discard through LUKS (Agama's fstab and crypttab have no discard options), a single `root=`, and that the medium has every package Agama adds on its own (dracut, sdbootutil, systemd-boot, shim; btrfsprogs, e2fsprogs, dosfstools, snapper, cryptsetup, device-mapper; kernel-default).
  5. `tc-benchtop-settings-rpm`: its `%_netsharedpath` has to be read by the rpm that installs the packages. Agama's libzypp installs into the target with the installer's own rpm configuration, so the package is in the installer image's `TCBL` profile; it stays in the base pattern for later updates. To verify on an installation (no `htop.desktop`).
  6. Further findings from Agama's code (November 28). Decided the same day (Paul), in benchtop-installer `5c25e08`: one Btrfs root for the whole disk with `compress=zstd:1`, as today (its minimum size is 96 GiB, so that a 120 GB disk, 111 GiB, is enough with the EFI partition, whose size Agama chooses); openSUSE's `selinux` pattern mandatory; the home:technicomp public key in `agama-products-tcbl`, refreshed by its `update.sh`; no build stamp. Accepted as Agama's behavior: encryption is the user's choice in Agama, with a password and no recovery key (`systemd-cryptenroll --recovery-key` adds one later), and the medium's repository stays as a disabled entry. The findings:
     - Disk layout: Kalpa's and MicroOS's product files, which `tcbl.yaml` copies, list two default volumes, `/` (at most 25 GiB while `/var` exists) and a separate `/var` partition with the rest; `/home` is a subvolume of the small root. TCBL's layout today is one Btrfs for everything, with `compress=zstd:1`.
     - SELinux: Agama adds `security=selinux` to `/etc/kernel/cmdline` when a pattern named `selinux` is among the product's or the user's patterns, and an empty `security=` otherwise, which switches SELinux and AppArmor off. TCBL's own `security=selinux` in `90-tcbl.conf` comes later on the command line and would win, by order alone. openSUSE's `selinux` pattern also brings selinux-autorelabel, which relabels at the first boot.
     - Encryption: off unless chosen in Agama; a password is required, and "use the TPM" enrolls it with `sdbootutil enroll --method=tpm2` in the installed system (`Y2Storage::EncryptionProcesses::Sdboot`). No recovery key. A product file cannot preset encryption.
     - Users: Agama requires a first user or a root password; the first user is put in wheel. GNOME's initial setup then has no account to create.
     - Signatures: OBS signs the medium's repository with the home:technicomp key (expires December 2, 2028) and puts the public key beside it; Agama imports only the keys in its image's `/usr/lib/rpm/gnupg/keys/`, so it asks once whether to trust the key unless the image has it.
     - The medium's repository stays in the installed system as a disabled repository (Agama removes online installation repositories and disables local ones).
     - ignition-dracut, combustion and `ignition.platform.id=metal` served tik's image; nothing in Agama uses them.
  7. First builds (November 28): the package list generator ran (2,596 packages; `selinux-policy-targeted`; of the packages Agama adds itself only kexec-tools is missing), and the installer image built with the `TCBL` profile and was wrapped as `baseiso-agama-installer-TCBL`. The medium failed: OBS product builds take packages only from repositories with OBS's own builds (`BSSched::BuildJob::ProductCompose` reads each repository's build results), not from download-on-demand repositories, which is what openSUSE:Factory/snapshot is. Tumbleweed's packages exist as OBS builds only in openSUSE:Factory/standard, the unreleased state. Decided (Paul): TCBL stays downstream of the released snapshots, so the offline Agama medium is dropped.
  8. Intended workflows, from Agama's documentation and openSUSE's own images (November 28):
     - Agama is customized with a product file and a settings profile. A profile sets `software.onlyRequired` and `software.extraRepositories` with a `priority`. Agama looks for `autoinst.json` on a file system labeled OEMDRV, at the root of the installation medium and at the root of the installer image, and the documentation shows adding it to an ISO with xorriso. A found profile starts the installation at once unless the boot option `inst.install=0` is given; `agama config load` loads one without starting. Agama's boot menu is written by its own script with a fixed command line, so kiwi's `kernelcmdline` does not reach it; the documentation's tool for boot options is `mkmedia --boot`, after the build.
     - Offline and downstream of the snapshots is image-based in openSUSE: kiwi's self-installing image (`installiso="true"`, MicroOS's SelfInstall flavor), with disk-encryption-tool encrypting at the first boot and sdbootutil's jeos-firstboot module enrolling the TPM; or tik, as Aeon and TCBL do.
  9. Decided November 28 (Paul), after a review of every decision against upstream's own practice: the online Agama installer, configured as Agama's documentation intends (benchtop-installer `57ba66a`).
     - `tcbl.yaml` names Tumbleweed's repositories (oss and update). A settings profile at the image's root (`/autoinst.json`, in `agama-products-tcbl`) adds TCBL's repository with priority 90 and sets `onlyRequired`; the dracut option `kernel_cmdline` puts `inst.install=0` into the initrd, the way Agama's image sets its own default options (dracut reads `/etc/cmdline.d` in the initrd, and Agama's hook copies `inst.` options from there), so that Agama waits for the user. Agama keeps the profile's repository in the installed system; its alias is that of tc-benchtop-settings' `repo-tcbl.repo`, which it replaces there.
     - The offline medium, its package list generator and the `product` repository are removed.
     - The root's minimum in `tcbl.yaml` is what an installation needs (32 GiB, provisional until measured), as upstream's product files use the field; the smallest supported disk is documentation (120 GB at first; 256 GB from November 28, in the README and the Distro Vision).
     - The OBS project's key is in a package of its own, `tc-benchtop-build-key`, as openSUSE-build-key, and in the image's TCBL profile; refreshed once a week.
     - Open: whether the image package can come through scmsync (a link), so that it has one source; a test package is prepared (`_obs-meta/agama-installer-scmsync.meta.xml`).
     - Corrected: tik's modules are tik's intended extension mechanism, as in `tik-config-Aeon`; the deviations in TCBL's tik setup are the two replaced tik functions, the changed copy of Aeon's layout, and kiwi workarounds that Aeon's image has too.
     - Root causes outside the installer, not decided: the repository priority is needed only because TCBL builds five packages under openSUSE's names (kvantum, health-checker, openSUSE-release, OpenRGB-udev-rules, nmap), where Aeon, Kalpa and SLES for NVIDIA have their own release packages and send other changes upstream; and TCBL's links take sources from Factory's current state while binaries come from the snapshot (`openSUSE-release` 20261127 against snapshot 20261126).
  10. First test of the image (Build15.1, November 28), booted in an emulated UEFI machine with a TPM, up to the point of installing (no installation: the emulation is too slow):
      - Works: the initrd has `inst.install=0` and Agama's log says "Not starting the auto-installation on user's request"; the profile is loaded from `/autoinst.json` (TCBL's repository with priority 90, `onlyRequired`, "Install only required packages: true"); TCBL is the only product and is selected; no question about a key ("Key is trusted" for the home:technicomp key); systemd-boot is proposed; admin and languages are offered; the solver has no problems and no package Agama asks for is missing; the only open issue is the user to define.
      - Agama's estimate of the installed size: 10.3 GiB for the base, 16.6 GiB with every pattern.
      - Proposed layout on a 64 GiB disk: a 1 GiB EFI partition mounted at `/boot`, and the Btrfs root with the subvolumes `@`, `var`, `usr/local`, `srv`, `root`, `opt`, `home`; no `boot/writable`, which the EFI partition's mount point covers.
      - Agama 25 drops a product file's `mount_options` (its product parser has no such field; the volume template it reports has none), so `compress=zstd:1` did not arrive and is removed from `tcbl.yaml` (benchtop-installer). The same loss would hit the `/var` options in Kalpa's and MicroOS's files. Decided November 28 (Paul): no compression; it was for the image.
      - Agama 25 as in the snapshot writes the profile's repository with `autorefresh=0`; upstream changed that on November 11 (bsc#1279856). To check on an installed system, since the file replaces `repo-tcbl.repo`.
      - Not tested: the installation itself, encryption with the TPM, the first boot, Wi-Fi. The test used HTTP repository URLs, because the test machine's network intercepts HTTPS.
  11. First installation (Build15.8, December 4), in UTM on an Apple Silicon Mac: an emulated x86_64 machine (QEMU without acceleration, Q35, UEFI with Secure Boot keys preloaded, a TPM 2.0 device, 4 cores, 8 GiB, a 64 GiB disk), driven through the Mac's screen.
      - The installation ran to the end and the installed system starts: the boot splash shows the Technicomp logo, the disk unlocked without a question (encryption with "Use the TPM" chosen in Agama; not yet confirmed from inside the system that the disk is encrypted and which PCRs it is sealed to), the login screen came up and the test user logged in to GNOME with the Technicomp background.
      - Time under emulation: 2,054 packages; about 6 minutes to download them, 45 to 50 minutes to install them, 5 to 14 minutes for Agama's last step (about 65 minutes in all); then at most 4 minutes from the boot loader to the login screen. Not a measure for real hardware.
      - Agama's pages: the product is the only one and is selected; "No desktops available" on the software page, with admin and languages offered; the time zone defaults to Europe/Berlin with a US keyboard and US English; encryption is off until chosen, as known; authentication offers an administrator user (sudo) and leaves root disabled, which is what TCBL wants.
      - After "Reboot" the machine started the installer medium again, which was still attached; with the medium removed it started from the disk. Not determined: whether the installed system's boot entry was first in the firmware's boot order.
      - The medium's boot menu and its boot splash are openSUSE's. Cause: Agama's image scripts write a GRUB menu that uses the theme named `SLE` or the one named `openSUSE` (`fix_bootconfig`), the TCBL profile installed `grub2-branding-openSUSE`, and the image has openSUSE's distribution logos. Decided December 4 (Paul): TCBL gets a theme of its own. Done, not pushed and not built: `grub2-branding-tc-benchtop` in benchtop-branding (`3f6b6d2`), which takes the place of `grub2-branding-openSUSE` at its path and under its theme name, as `distribution-logos-tc-benchtop` does for the logos, so that Agama's scripts need no change: openSUSE's `theme.txt` with the dark style's page color and the Technicomp logo, the bar and scrollbar in the logo's blue, the fonts copied from `grub2-branding-openSUSE` at build time; and the TCBL profile with it and with `distribution-logos-tc-benchtop` (benchtop-installer `41b9d5f`; the patch is to be uploaded to the OBS package). Whether kiwi finds the theme and whether the image resolves with the Technicomp logos will show in the build.
      - Seen during the installation: `rocm-llvm-static` and `cmake-full` are installed with the base pattern; a point for the evaluation of the patterns.
      - Checked on the installed system (`vm-diag.sh` over ssh, output in `_silversurfer/vm-diag.txt`). As intended: one `root=` (`/dev/mapper/root`) and the options of `90-tcbl.conf` once (Agama's own `/etc/kernel/cmdline` repeats `quiet`, `security=selinux` and a splash option, and still says `root=/dev/sda2`, which the boot entry does not use); Secure Boot enabled, started through shim, with the firmware entry "Technicomp Boot Manager (systemd-boot)"; LUKS2 with a password slot and a TPM slot bound to a systemd-pcrlock policy (no fixed PCR list), and the journal's "TPM2 token unlocks volume"; the root read-only (`ro=vfs`), `/etc` a subvolume inside the snapshot, no `/boot/writable` (the EFI partition is `/boot`); snapper's limits `2-10`, `4-10` and no timeline; SELinux enforcing with no denials in the journal and three files without a proper label (`/var/lib/nfs/rpc_pipefs`, `/var/log/plymouth-debug.log`, `/var/tmp/zypp.tmp`); openSUSE's repository service plus `repo-tcbl` with priority 90 and `autorefresh=1`; htop without `htop.desktop`, so `tc-benchtop-settings-rpm` in the installer image works; kexec-tools present; the user in wheel and root locked; the console font written. 2,055 packages; 15.2 GiB used on the disk, against Agama's estimate of 10.3 GiB.
      - Defects and open points from the same output:
        - No discard reaches the disk: Agama's crypttab has no `discard` option, the LUKS device reports no discard support, and Btrfs therefore mounts without `discard=async`. To decide how TCBL sets it (the persistent LUKS2 flag, or the crypttab option, from a script in the Agama profile).
        - No host name: the system is `localhost`, and Avahi announces `linux-3.local` after two conflicts. Agama's System page offers a name and leaves it transient by default.
        - `tuned-ppd.service` fails and is restarted again and again, so the system state is "degraded". Cause not looked at; possibly only in a VM.
        - `90-tcbl-iosched.rules` logs an error at each boot for the LUKS device (`dm-0` has no scheduler; the rule for rotational disks matched it because the emulated disk is rotational). Fixed in benchtop-settings `3d80b94`, not pushed, by limiting that rule to `sd*`, as CachyOS's rule is.
        - Agama's `repo-tcbl.repo` takes the place of the package's file (`%config(noreplace)`): it has no `name`, `gpgcheck` or `gpgkey` line. The key is in the rpm database, so checks work; zypper shows the alias as the name.
        - `bootctl` reports at each boot that `/boot/loader/random-seed` is world accessible: Agama mounts the EFI partition with `dmask=0077` and no `fmask`. Agama's matter.
        - The password slot's key derivation is PBKDF2, not Argon2id. Agama's choice; reason not looked up.
        - The firmware's boot order has the DVD drive before TCBL's entry, which is why the VM started the medium again after the installation. Probably the emulator's ordering; to watch on silversurfer.
        - At the first login polkit tried to authenticate root and failed (`pam_unix(polkit-1:auth): auth could not identify password for [root]`). Probably the same event as on silversurfer, where the login screen's session fails to get `org.debian.pcsc-lite.access_pcsc`; to look at with smart-card login.
        - Not determined: whether sshd is enabled on a fresh installation (it was refused before it was started by hand, and reported enabled afterwards).
        - As expected from the build installed (tc-benchtop-settings 0.1.0-45.1, before the firewall and mDNS changes): public allows ssh and dhcpv6-client, and both Avahi and systemd-resolved answer mDNS. Avahi's client libraries are required by cups, cups-client, libcups2, ipp-usb, sane-backends, sane-airscan, gvfs-backends, pipewire-modules, pipewire-pulseaudio, samba-client-libs, geoclue2, tinysparql and nss-mdns, among others.
        - `cmake-full` is required by the base pattern itself; `rocm-llvm-static` by `rocm-device-libs`.
  12. Then silversurfer; then retire tik-config-benchtop, the oem image and the tik notes.
- Decided October 28: TCBL will eventually move to Agama. tik stays until Agama is Tumbleweed's installer and has multi-device Btrfs (superseded November 28, above); the points below are what the move has to solve.
- Agama, SUSE's installer for SLES 16 and Leap 16, was considered on October 25 and not adopted for now. A TCBL product definition would list the optional patterns as `user_patterns`, which Agama shows as checkboxes on its software page, in place of the TCBL tik modules. It also offers LVM, reuse of existing MD RAID, LUKS2 with TPM unlocking, unattended installation from a JSON profile, and installation from a browser on another machine.
- Against it, for now: Agama installs packages from repositories instead of copying the tested image, so each system is assembled at install time, and an offline install needs a package repository on the media. `config.sh` runs only in the KIWI image build, so its system configuration (os-release branding, snapper, services, keys, kernel command line) would have to move into packages or Agama post-install scripts. TCBL would maintain a branched Agama live image and its own product definition across Agama releases, whose formats have changed. No immutable desktop ships with Agama: Kalpa has a product definition, but its maintainer does not support installing it that way, and Aeon uses tik. Agama is not yet Tumbleweed's installer; Agama 25 (October 2026) gives no date.
- Tumbleweed's switch (LWN, "Bringing the Agama installer to openSUSE Tumbleweed", Joe Brockmeier, November 20, 2026): Dominique Leuenberger announced on November 9 that Tumbleweed moves to Agama by the end of 2026, with openQA coverage being enabled; YaST is no longer developed. Tumbleweed already publishes an Agama network installer and now a second image with curated packages for offline installation. Agama does not select individual packages during installation (patterns only, or a package list in a JSON profile), as TCBL's patterns already assume. According to a reply in the discussion, Agama's May 2026 release added the LVM layout one user needed on RAID; not checked whether that includes creating arrays in the interface, and nothing was said about multi-device Btrfs. Leap 16.0's Agama did not install on a machine with 2 GB of RAM.
- Move when Agama is Tumbleweed's installer and has multi-device Btrfs (`btrfsRaids`, planned and not implemented), ideally with RAID creation in its interface. Check which PCRs Agama seals to on systemd-boot; tik seals to 4, 5, 7 and 9.
- Whatever the installer: move the system configuration from `config.sh` into packages. Changes to `config.sh` never reach installed systems, while package changes do. This is also most of the work a switch to Agama would need.
- Started October 30. In packages now: NetworkManager, systemd-resolved and zram swap enabled by tc-benchtop-settings' presets (its post-transaction script applies them on a new install, and systemd at the first boot); zypper's single rpm transaction; the SELinux booleans `selinuxuser_execmod`, `execheap` and `execstack`, set with selinux-policy's `%selinux_set_booleans`; rtkit in the pattern. Deleted from `config.sh` because they restated upstream: enabling chronyd, irqbalance and fstrim.timer (openSUSE's presets), SELinux enforcing and targeted (what selinux-policy writes), `preempt=full` (the default of openSUSE's kernel) and the extra import of the repo-tcbl key; the wicked DHCP host-name setting did nothing with NetworkManager. chrony stays, as openSUSE's default.
- os-release: a link to openSUSE:Factory/000release-packages in home:technicomp:benchtop, building only openSUSE-release, with a patch that changes NAME and PRETTY_NAME (files in `_obs-meta/000release-packages`). The sed in `config.sh` goes once the link builds.
- Kernel command line: moved October 30 into tc-benchtop-settings as `/usr/kernel/cmdline.d/90-tcbl.conf`, which sdbootutil (since March 2026) adds to every boot entry, so changes reach installed systems. `config.sh` keeps only `ignition.platform.id`; `rcutree.enable_rcu_lazy=1` was dropped (no effect without `CONFIG_RCU_LAZY`). The vendor directory is undocumented, sits oddly beside `/usr/lib/kernel/cmdline`, and may be a mistake: issue 362 asked for `/usr/lib/kernel/cmdline.d`, and its discussion mentioned `/usr/etc/kernel/cmdline.d`. The package therefore also links the file into `/usr/lib/kernel/cmdline.d`, and its `%check` fails the build if sdbootutil reads neither directory; OBS rebuilds the package when sdbootutil changes. Systems installed before this have the options in `/etc/kernel/cmdline` too, so they appear twice until that file is trimmed. The kernel measures its command line into PCR 9, which the TPM seal includes, so keep a recovery key at hand when the command line changes.
- Done November 28: the `/usr/kernel/cmdline.d` link and its `%check` removed from tc-benchtop-settings, once Tumbleweed's sdbootutil (`1+git20261111`) read `/usr/lib/kernel/cmdline.d` only ([issue 467](https://github.com/openSUSE/sdbootutil/issues/467)). Still open upstream: whether a vendor drop-in should count as a configured command line during installation (which matters for Agama).
- chrony, November 5: openSUSE starts chronyd with `-s` (since September 14), which sets the clock from the hardware clock at boot, and chrony reads the hardware clock as local time unless configured otherwise; on the laptop the clock was 5 hours ahead from chronyd's start until its first synchronization, on every boot. tc-benchtop-settings adds `rtconutc` and `hwclockfile /etc/adjtime` (`/usr/etc/chrony.d/90-tcbl-rtc.conf`): UTC, unless `/etc/adjtime` says otherwise, as `timedatectl set-local-rtc 1` writes on computers that also run Windows. chrony behaves as documented; the report to openSUSE is report 5 in Upstream Reports.
- Also moved October 30: the name in os-release (the link builds in repo-tcbl); the image's zypper locks, replaced by the base pattern conflicting with `flatpak-remote-flathub` (it adds Flathub system-wide and supplements flatpak) and nothing for `iwd` (nothing in Tumbleweed recommends or supplements it, and NetworkManager requires wpa_supplicant); `baseSetRunlevel graphical.target` deleted, since systemd's `default.target` already points to `graphical.target`. `config.sh` went from 1,089 lines to 992 that day, and to 325 when the installer moved into tik-config-benchtop. On November 6, dead code, debug output and long comments came out (233 lines; `disk.sh` 24, `config.kiwi` 69), and the image's only overlay file, ratbagd's D-Bus policy, moved to tc-benchtop-settings.
- Not solved for Agama: `tc-benchtop-settings-rpm`, whose `%_netsharedpath` keeps the terminal programs' launchers out, works only when it is installed before the other packages, as KIWI's bootstrap does. An installer that installs everything in one transaction would install the launchers, and rpm never removes them afterwards.
- Tried on silversurfer, November 28: masking a launcher with a `Hidden=true` file in a directory put first in `XDG_DATA_DIRS` through `/etc/environment.d`. The laptop then came up without a login screen (recovery TODO in [Boot and Init](System%20Core/Boot%20and%20Init.md)), and the result of the masking was not read. A setting in environment.d reaches every session manager, the login screen's included, so this route is not usable as tried; further tests go in a VM.
- Stay with the installer: snapper's limits, the console font, the build stamp, the machine-id reset and the ignition settings. Check what Agama writes for snapper and the console font.
- The TCBL tik changes under the move: the package-set modules become `user_patterns`, and the host name question becomes Agama's own setting (to confirm in its interface). The copy progress and the live-session cleanup do not apply, because Agama installs packages instead of copying the live system. Discard and SELinux have to be checked again: what mount options Agama writes to fstab, and whether its installed files get the target's labels.

#TODO — RAID at installation

- Btrfs RAID1 for the root: no openSUSE installer creates multi-device Btrfs. Agama creates MD RAID 0/1/5/6/10 from a profile but not from its interface, which only reuses existing arrays, and the EFI system partition cannot be on the array.
- RAIDZ for /home or data: no openSUSE installer supports ZFS. openSUSE leaves it out of the distribution, but builds and publishes it in the OBS `filesystems` project: `zfs`, `zfs-kmp-default`, `zfs-kmp-longterm`, and `zfs-ueficert`, which enrolls that project's Secure Boot certificate through MOK. ZFS's license (CDDL) permits redistribution. What is disputed is distributing the kernel module built against the GPL kernel: Canonical ships it prebuilt, the Software Freedom Conservancy and the FSF hold that it violates the GPL, and Debian ships only the source, built on the user's machine. Decided October 25: TCBL ships ZFS in repo-tcbl, as Ubuntu has for years. Pools are created after installation; see ZFS in repo-tcbl below.
- Btrfs RAID5/6 is not an alternative for data; the Btrfs documentation says not to use it in production.
- For data arrays now: Cockpit, in the admin pattern, creates MD RAID from its storage page after installation.

#TODO — ZFS in repo-tcbl

- Build `zfs` in home:technicomp:benchtop, linked from the `filesystems` project as nmap is from openSUSE:Factory:NonFree, so that the KMP is built against the kernel the image ships (and kernel-lts once it replaces kernel-default) rather than whatever the `filesystems` repository last built against.
- Secure Boot: OBS signs the module with the home:technicomp key, so each machine enrolls that certificate once through MOK, the TCBL counterpart of `zfs-ueficert`. The custom kernel needs TCBL's key enrolled anyway, so one enrollment can cover both.
- Kernel support: OpenZFS supports a range of kernel versions, and a kernel newer than it supports leaves the KMP unbuildable. Building in the same project shows that before anything is published, and the LTS kernel makes it rare.
- Which pattern carries it: an optional set offered in the installer, so it is installed only where wanted.
- Pools, including a RAIDZ /home, are created after installation with `zpool`; no installer creates them, and Cockpit has no ZFS support of its own.

#TODO — Firmware and dbx updates leave the disk asking for its key

- fwupd's UEFI dbx and system firmware updates change the PCRs that the disk key is sealed to (fwupd marks them "Full disk encryption secrets may be invalidated when updating"); on silversurfer the updates of October 26, 2026 made every later boot ask for the recovery key. GNOME Software offers such updates to users.
- To find out: whether sdbootutil or systemd-pcrlock can predict a dbx or firmware update before the reboot that applies it, and if not, what TCBL should do: re-authorize the policy with the recovery PIN after the update (`sdbootutil update-predictions`), warn the user in GNOME Software before it installs one, or hold such updates until the user chooses. Depends on every system having a recovery PIN that sdbootutil can use (report 6).

#TODO — Maybe: a recovery-key check in the installer

- This records an idea, not a decision. In TPM mode tik generates a recovery key and shows it once. A TCBL post-module could have part of it typed back before continuing, so the dialog cannot be dismissed without recording the key. The passphrase part of this idea was built on November 5 (Disk password, under Installer).
- tik also makes the recovery key the TPM policy's recovery PIN: it puts the key in root's keyring as `sdbootutil`, which sdbootutil, finding no other source, uses as the recovery PIN of the pcrlock NV index ("taken from the recovery key so that there is a single secret to keep"). After a PCR change, `sdbootutil update-predictions --ask-recovery-pin` with the recovery key typed at the PIN prompt re-authorizes the policy. Read in tik 1.5.1 and sdbootutil's source, not yet confirmed on a machine. sdbootutil calls that keyring name deprecated (report 6 in Upstream Reports, not filed).
- On an installed system: `sdbootutil enroll --method=password --ask-pw` adds a passphrase, and `sdbootutil unenroll --method=recovery-key` followed by `sdbootutil enroll --method=recovery-key` replaces the recovery key. sdbootutil unlocks through the TPM to authorize both.

#TODO — File the upstream reports in [Upstream Reports](Upstream%20Reports.md)

- systemd: mkfs.btrfs discarding again after `--empty=force` has discarded the whole disk; only if the install test shows the pause.
- openSUSE chrony: filed as bsc#1291205 (November 21). When fixed in Tumbleweed, reconsider TCBL's `90-tcbl-rtc.conf`.
- sdbootutil: filed as issue 483 with pull request 484 (November 21).
- Possibly: the suspend at logout on the dock (logind or GDM), after the dock suspend test.
- Not filed, with reasons, at the end of Upstream Reports: yast2-samba-server, the three tik reports, Kvantum and patterns-aeon (decided November 20).
- Track, without a TCBL report: [systemd issue 38829](https://github.com/systemd/systemd/issues/38829) (repart's fstab `discard`) and pull request 38192, a work in progress. When it is fixed in Tumbleweed's systemd, reconsider the `discard=async` in `50-root.conf`. Aeon (same `50-root.conf`): left to Aeon; no report.
