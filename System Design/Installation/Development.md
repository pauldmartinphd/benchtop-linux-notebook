# From a self-installing image to Agama

[Notebook](../../README.md) · [Installation](README.md) · [November 28](../../Build%20Log/2026-11-28.md) · [December 5](../../Build%20Log/2026-12-05.md)

I initially planned to keep tik until Tumbleweed used Agama by default and the installer could create multi-device Btrfs filesystems. On November 28 I decided that selecting package sets and following the upstream installation workflow justified moving earlier. The following record distinguishes the designs I tried from the [configuration I retained](README.md).

## Why I initially kept tik

On October 25 I evaluated Agama, the installer for SLES 16 and Leap 16. I could replace the Benchtop package selection modules for tik with `user_patterns` in an Agama product definition. Agama displayed these as checkboxes. It also supported LVM, reuse of existing MD RAID, LUKS2 with TPM unlock, unattended installation from JSON and installation from a browser on another machine.

My main concern was reproducibility. With tik I tested an image and copied that image to disk. Agama assembled the system from packages during installation. For offline use I would have to supply a repository on the medium. The configuration in KIWI’s `config.sh` would have to move into packages or installation scripts. I would also have to maintain a product definition and a branch of the live image as Agama’s formats changed.

I found few precedents in immutable desktops. Kalpa had a product definition, but its maintainer did not support installing it that way. Aeon used tik. At the time I found no date in the Agama 25 plans for Tumbleweed to adopt it.

On October 28 I decided to wait for Tumbleweed to make Agama the default and for Agama to support multi-device Btrfs. The planned `btrfsRaids` support was still absent. I also wanted to check RAID creation in the interface and compare TPM enrollment on systemd-boot with tik’s use of PCRs 4, 5, 7 and 9.

### Tumbleweed’s plans in November

On November 9 Dominique Leuenberger announced a move to Agama by the end of 2026. Joe Brockmeier reported the announcement and the work on openQA coverage in “Bringing the Agama installer to openSUSE Tumbleweed” (LWN, November 20). YaST development had ended. Tumbleweed offered a network installer and a second image with selected packages for offline use. The pattern selection and JSON package list suited Benchtop’s approach to software selection.

A reader reported that the May release supported the LVM layout they needed on RAID. I could not tell whether that included creating an array in the interface. I found no corresponding report for multi-device Btrfs. Another report concerned an unsuccessful Leap 16.0 installation with 2 GB of RAM.

## Moving system configuration into packages

A change in the image’s `config.sh` affected only new installations. A change to an RPM reached the systems I had already installed. I started moving those settings into packages on October 30.

### Services and package selection

I moved the presets for NetworkManager, systemd-resolved and zram swap into tc-benchtop-settings. The package applies them after the installation transaction and systemd applies them on first boot. I also moved the single RPM transaction setting for zypper and the `selinuxuser_execmod`, `execheap` and `execstack` booleans (`%selinux_set_booleans`). I added rtkit to the pattern.

I removed settings already supplied upstream. The openSUSE presets enabled chronyd, irqbalance and fstrim.timer. The SELinux policy package selected enforcing and targeted. The kernel already defaulted to `preempt=full` and systemd’s `default.target` pointed to `graphical.target`. That made `baseSetRunlevel graphical.target` redundant. I removed the duplicate import of the repo-tcbl key and the wicked DHCP host name setting, which had no effect with NetworkManager.

I replaced the image’s zypper locks with a conflict in the base pattern for `flatpak-remote-flathub`. That package supplements Flatpak and adds Flathub system-wide. I found no need for an `iwd` lock. Nothing in Tumbleweed recommended or supplemented it, and NetworkManager required wpa_supplicant.

I linked `openSUSE:Factory/000release-packages` into the Benchtop project and built only openSUSE-release. The patch in `_obs-meta/000release-packages` set NAME and PRETTY_NAME in os-release, replacing the sed command in `config.sh`. I verified that the link built in repo-tcbl.

The script fell from 1,089 to 992 lines on October 30 and to 325 after the installer moved to tik-config-benchtop. On November 6 I removed dead code, debug output and long comments. I counted 233 lines in `config.sh`, 24 in `disk.sh` and 69 in `config.kiwi`. I moved the only overlay file, ratbagd’s D-Bus policy, to tc-benchtop-settings.

### Kernel command line

On October 30 I moved the kernel options to `/usr/kernel/cmdline.d/90-tcbl.conf` in tc-benchtop-settings. Since March 2026 sdbootutil had added those options to every boot entry. I left only `ignition.platform.id` in `config.sh` and dropped `rcutree.enable_rcu_lazy=1`, which had no effect without `CONFIG_RCU_LAZY`.

The vendor path was undocumented. Issue 362 had requested `/usr/lib/kernel/cmdline.d` and the discussion also mentioned `/usr/etc/kernel/cmdline.d`. I made the file available under both `/usr/kernel/cmdline.d` and `/usr/lib/kernel/cmdline.d`. A package `%check` failed the build if sdbootutil read neither directory. OBS rebuilt the package when sdbootutil changed.

On November 28 I removed the compatibility link in `/usr/kernel/cmdline.d` and the check. Tumbleweed’s sdbootutil (`1+git20261111`) then read only `/usr/lib/kernel/cmdline.d` ([issue 467](https://github.com/openSUSE/sdbootutil/issues/467)). Whether a vendor drop-in counted as a configured command line during installation still mattered for Agama.

Earlier installations also had the options in `/etc/kernel/cmdline`, resulting in duplicate entries until I trimmed that file. The kernel measures its command line into PCR 9, which the TPM policy includes. I kept a recovery key available for these changes.

### Hardware clock

On November 5 I traced a five-hour error on the laptop to the interval between chronyd starting and its first synchronization. Since September 14 openSUSE had started chronyd with `-s` to set the system clock from the hardware clock. By default chrony interpreted it as local time.

In tc-benchtop-settings I added `rtconutc` and `hwclockfile /etc/adjtime` to `/usr/etc/chrony.d/90-tcbl-rtc.conf`. That selected UTC unless `/etc/adjtime` indicated otherwise, as it would after `timedatectl set-local-rtc 1` on a machine shared with Windows. I kept chrony and [reported the packaging issue to openSUSE](../../Reference/Upstream%20Reports.md).

### Installer-specific changes

KIWI installed `tc-benchtop-settings-rpm` during bootstrap. Its `%_netsharedpath` prevented RPM from installing launchers for terminal programs. With a single installation transaction I initially expected the package to arrive too late. RPM would leave any launchers already installed in place.

On November 28 I tried a `Hidden=true` file in a directory placed first in `XDG_DATA_DIRS` through `/etc/environment.d`. The setting also affected GDM. I lost the login screen on silversurfer before I could check the launcher. I recorded [how I restored the login screen](../../Personal/Workstation.md#missing-login-screen) on December 3. I reserved further experiments for a VM. The [RPM configuration in the installer](#rpm-exclusions) ultimately worked.

I also had to account for Snapper limits, the console font, build stamp, machine ID reset and ignition settings. Agama’s `user_patterns` and host name field replaced two tik modules. Package installation eliminated the image copy progress and live session cleanup. I still had to examine the mount options, discard and SELinux labels on the installed system.

## November 28 prototypes

I began with an offline installer and ended the day with a [network installer](#decision-to-use-the-network-installer). I initially wanted to avoid depending on Wi-Fi firmware and repository priority during installation. I planned to keep tik and the OEM image until I had tried Agama in a VM and on silversurfer. I revised that plan on [December 5](#december-installations-and-retirement-of-tik).

In the source I examined on November 27, the product file in `/usr/share/agama/products.d/` defined repositories, mandatory and optional patterns, disk layout and `boot: default_efi_bootloader`. Agama had supported systemd-boot since version 21. Kalpa and MicroOS provided read-only Btrfs examples. Product logos and stylesheets went in `/usr/share/agama/web_ui/assets/`.

I found two important limits in the product file. I could neither assign repository priorities nor suppress recommended packages. Agama read `installation_labels` but used the boot medium as a repository when it found `/run/initramfs/live/install`. It still added every reachable online product repository. I needed either a controlled local package list or a settings profile with `onlyRequired`.

I followed openSUSE’s `TW-offline-installer` build. The baseiso-containment hook wraps a flavored KIWI live image whose name starts with `agama-installer` into a `baseiso-<name>` RPM under `/usr/libexec/base-isos/`. The `.productcompose` build then uses `iso: base:` and `mksusecd` to copy a package tree into `/install`. Agama’s `config.sh` and `fix_bootconfig` require the boot volume label `Install-<profile>-<arch>`. I used `Install-TCBL-x86_64` and `baseiso-agama-installer-TCBL`. I had to resolve the dependencies myself.

### Product definition

On November 28 I built `agama-products-tcbl` from `agama-products-tcbl/` in benchtop-installer. It supplied the logo and `tcbl.yaml`, with product ID TCBL, mandatory `tc-benchtop_base`, optional admin and languages patterns, the initial MicroOS and Kalpa layout and systemd-boot. Following the SLES example, I omitted online repositories from this first version. That left the medium as the sole source and kept competing packages and unwanted recommendations out.

### Installer image

In `home:technicomp:benchtop:installer` I linked Factory’s `agama-installer` and added a `TCBL` flavor. The patch substituted `agama-products-tcbl` for `agama-products-opensuse`. I kept the source in `agama-installer/` in benchtop-installer and the link package on OBS.

I configured `images` for KIWI with baseiso-containment and `product` for product-composer in `_obs-meta/benchtop-installer.meta.xml` and `.prjconf`. I removed Factory’s inherited `productcompose-onlydirectrepos` to make packages behind `openSUSE:Factory/snapshot` visible.

The project’s `_buildconfig` showed that OBS evaluated each configuration in a repository path using that project’s own repository name. Factory’s `images` and `product` blocks did not apply to my project. In `BSSrcServer/Link.pm` I found that OBS applied link patches with `patch` without `-p`, taking file names without directories. Files in the link package replaced those in the target.

### Offline medium

I prepared `tc-benchtop-installer/` in benchtop-installer with `iso: base: agama-installer-TCBL` and `volume_id: Install-TCBL-x86_64`. The `update.sh` script used zypper to resolve the three patterns against Benchtop and Tumbleweed without recommended packages. Since OBS builds had no network access, I scheduled the package list generation daily in a GitHub workflow.

The schema for product-composer’s `installcheck` accepted only `ignore_errors`. The check reported problems, but the build failed if a named package was unavailable. I [tested the generator and the build](#first-build-results) later that day.

### Snapshot configuration

In Agama’s `Yast2::FsSnapshot` I found the same Snapper settings I had used in KIWI, `NUMBER_LIMIT=2-10`, `NUMBER_LIMIT_IMPORTANT=4-10` and `TIMELINE_CREATE=no`. Agama wrote the console font for the selected language to `/etc/vconsole.conf`. Nothing read my build stamp.

The fstab script (KIWI issue 945), `ro=vfs` and the `/etc` relabel were KIWI workarounds. I expected the read-only-root-fs scriptlets to create the `/etc` subvolume and `/boot/writable` and change `ro` to `ro=vfs`. On [Build15.8](../../Test%20Results/Agama%20VM/Build15.8.md#checks-on-the-installed-system) I found the EFI partition at `/boot` and no `/boot/writable`.

I listed the packages Agama added for booting and storage so I could check the offline medium. These were dracut, sdbootutil, systemd-boot, shim, btrfsprogs, e2fsprogs, dosfstools, snapper, cryptsetup, device-mapper and kernel-default.

### RPM exclusions

Agama’s libzypp installed into the target using the installer’s own RPM configuration. I added `tc-benchtop-settings-rpm` to the installer’s `TCBL` profile so that RPM would read `%_netsharedpath` before installing any packages. I kept it in the base pattern for updates. On [Build15.8](../../Test%20Results/Agama%20VM/Build15.8.md#checks-on-the-installed-system) I found htop installed without `htop.desktop`.

### Disk, accounts and repository keys

I changed the first layout in benchtop-installer `5c25e08`. I proposed one Btrfs root with `compress=zstd:1` and a 96 GiB minimum so that a 120 GB disk (111 GiB) could accommodate both the root and Agama’s choice of EFI partition. I [revised the minimum](#decision-to-use-the-network-installer) and [removed the compression option](#preview-of-build151) later that day.

I made openSUSE’s `selinux` pattern mandatory and added the home:technicomp public key to `agama-products-tcbl`, with refresh through `update.sh`. I left out the build stamp. Agama allowed the user to select encryption but did not issue a recovery key. I recorded `systemd-cryptenroll --recovery-key` for adding one later.

- Disk layout: Kalpa's and MicroOS's product files, which `tcbl.yaml` copies, list two default volumes, `/` (at most 25 GiB while `/var` exists) and a separate `/var` partition with the rest; `/home` is a subvolume of the small root. TCBL's layout today is one Btrfs for everything, with `compress=zstd:1`.

- SELinux: Agama adds `security=selinux` to `/etc/kernel/cmdline` when a pattern named `selinux` is among the product's or the user's patterns, and an empty `security=` otherwise, which switches SELinux and AppArmor off. TCBL's own `security=selinux` in `90-tcbl.conf` comes later on the command line and would win, by order alone. openSUSE's `selinux` pattern also brings selinux-autorelabel, which relabels at the first boot.

- Encryption: off unless chosen in Agama; a password is required, and "use the TPM" enrolls it with `sdbootutil enroll --method=tpm2` in the installed system (`Y2Storage::EncryptionProcesses::Sdboot`). No recovery key. A product file cannot preset encryption.

- Users: Agama requires a first user or a root password; the first user is put in wheel. GNOME's initial setup then has no account to create.

- Signatures: OBS signs the medium's repository with the home:technicomp key (expires December 2, 2028) and puts the public key beside it; Agama imports only the keys in its image's `/usr/lib/rpm/gnupg/keys/`, so it asks once whether to trust the key unless the image has it.

- The medium's repository stays in the installed system as a disabled repository (Agama removes online installation repositories and disables local ones).

- ignition-dracut, combustion and `ignition.platform.id=metal` served tik's image; nothing in Agama uses them.

### First build results

The generator produced a list of 2,596 packages, including `selinux-policy-targeted`. Of the packages Agama added itself, only kexec-tools was missing. OBS built the installer image and wrapped it as `baseiso-agama-installer-TCBL`.

The offline product build failed. I traced the restriction to `BSSched::BuildJob::ProductCompose`, which reads a repository’s OBS build results. The download-on-demand repository `openSUSE:Factory/snapshot` could not supply them. I could get the builds from `openSUSE:Factory/standard`, but that would give me the unreleased packages. I chose to stay with the released snapshots and dropped the offline medium.

### Installation workflows

Intended workflows, from Agama's documentation and openSUSE's own images (November 28):

- Agama is customized with a product file and a settings profile. A profile sets `software.onlyRequired` and `software.extraRepositories` with a `priority`. Agama looks for `autoinst.json` on a file system labeled OEMDRV, at the root of the installation medium and at the root of the installer image, and the documentation shows adding it to an ISO with xorriso. A found profile starts the installation at once unless the boot option `inst.install=0` is given; `agama config load` loads one without starting. Agama's boot menu is written by its own script with a fixed command line, so kiwi's `kernelcmdline` does not reach it; the documentation's tool for boot options is `mkmedia --boot`, after the build.

- Offline and downstream of the snapshots is image-based in openSUSE: kiwi's self-installing image (`installiso="true"`, MicroOS's SelfInstall flavor), with disk-encryption-tool encrypting at the first boot and sdbootutil's jeos-firstboot module enrolling the TPM; or tik, as Aeon and TCBL do.

### Decision to use the network installer

Decided November 28, after a review of every decision against upstream's own practice: the online Agama installer, configured as Agama's documentation intends (benchtop-installer `57ba66a`).

- `tcbl.yaml` names Tumbleweed's repositories (oss and update). A settings profile at the image's root (`/autoinst.json`, in `agama-products-tcbl`) adds TCBL's repository with priority 90 and sets `onlyRequired`; the dracut option `kernel_cmdline` puts `inst.install=0` into the initrd, the way Agama's image sets its own default options (dracut reads `/etc/cmdline.d` in the initrd, and Agama's hook copies `inst.` options from there), so that Agama waits for the user. Agama keeps the profile's repository in the installed system; its alias is that of tc-benchtop-settings' `repo-tcbl.repo`, which it replaces there.

- The offline medium, its package list generator and the `product` repository are removed.

- The root's minimum in `tcbl.yaml` is what an installation needs (32 GiB, provisional until measured), as upstream's product files use the field; the smallest supported disk is documentation (120 GB at first; 256 GB from November 28, in the README and the Distro Vision).

- The OBS project's key is in a package of its own, `tc-benchtop-build-key`, as openSUSE-build-key, and in the image's TCBL profile; refreshed once a week.

- Open: whether the image package can come through scmsync (a link), so that it has one source; a test package is prepared (`_obs-meta/agama-installer-scmsync.meta.xml`).

- Corrected: tik's modules are tik's intended extension mechanism, as in `tik-config-Aeon`; the deviations in TCBL's tik setup are the two replaced tik functions, the changed copy of Aeon's layout, and kiwi workarounds that Aeon's image has too.

- Root causes outside the installer, not decided: the repository priority is needed only because TCBL builds five packages under openSUSE's names (kvantum, health-checker, openSUSE-release, OpenRGB-udev-rules, nmap), where Aeon, Kalpa and SLES for NVIDIA have their own release packages and send other changes upstream; and TCBL's links take sources from Factory's current state while binaries come from the snapshot (`openSUSE-release` 20261127 against snapshot 20261126).

### Preview of Build15.1

On November 28 I booted Build15.1 under UEFI emulation with a TPM. Given the time required under emulation, I stopped at the installation summary.

- Works: the initrd has `inst.install=0` and Agama's log says "Not starting the auto-installation on user's request"; the profile is loaded from `/autoinst.json` (TCBL's repository with priority 90, `onlyRequired`, "Install only required packages: true"); TCBL is the only product and is selected; no question about a key ("Key is trusted" for the home:technicomp key); systemd-boot is proposed; admin and languages are offered; the solver has no problems and no package Agama asks for is missing; the only open issue is the user to define.

- Agama's estimate of the installed size: 10.3 GiB for the base, 16.6 GiB with every pattern.

- Proposed layout on a 64 GiB disk: a 1 GiB EFI partition mounted at `/boot`, and the Btrfs root with the subvolumes `@`, `var`, `usr/local`, `srv`, `root`, `opt`, `home`; no `boot/writable`, which the EFI partition's mount point covers.

- Agama 25 drops a product file's `mount_options` (its product parser has no such field; the volume template it reports has none), so `compress=zstd:1` did not arrive and is removed from `tcbl.yaml` (benchtop-installer). The same loss would hit the `/var` options in Kalpa's and MicroOS's files. Decided November 28: no compression; it was for the image.

- The snapshot’s Agama 25 wrote the profile repository with `autorefresh=0`. Upstream had changed that on November 11 (bsc#1279856). I later found [`autorefresh=1` on Build15.8](../../Test%20Results/Agama%20VM/Build15.8.md#checks-on-the-installed-system).

- Not tested: the installation itself, encryption with the TPM, the first boot, Wi-Fi. The test used HTTP repository URLs, because the test machine's network intercepts HTTPS.

## December installations and retirement of tik

I completed the [first](../../Test%20Results/Agama%20VM/Build15.8.md) and [second](../../Test%20Results/Agama%20VM/Build16.1.md) installations on December 4. Those records correspond to steps 11 and 12 in the original migration notes.

On December 5 I retired tik and the OEM image before testing Agama on physical hardware.

* I removed `tik-config-benchtop` from benchtop-installer (`728fd24`) and deleted its OBS package. In benchtop-image I documented the retirement and removed the OBS workflow (`8ed2c20`). I deleted `home:technicomp:benchtop:images` on OBS. The project description in `_obs-meta/benchtop.meta.xml` still needed to be applied.
* I updated the comments in tc-benchtop-settings (`f8fa65d`) and patterns-tc-benchtop (`a97221d`) and the installation instructions on the websites.
* I removed `ignition-dracut` and `combustion` from the base pattern (`23a62ed`) after both installations. Neither test covered that change.

I chose wolverine for the first hardware installation. I needed silversurfer for daily work, so I kept its [existing tik installation](../../Personal/Workstation.md) and continued to update it from the same repositories.
