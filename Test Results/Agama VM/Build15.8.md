# Build15.8 on December 4, 2026

[Notebook](../../README.md) · [Agama](../../System%20Design/Installation/README.md) · [Scripts and output](README.md) · [Build16.1](Build16.1.md)

I completed the installation in about 65 minutes under emulation. The installed system booted with Secure Boot enabled and the TPM unlocked the encrypted disk. I used this installation to check which settings took effect and to try two changes before I rebuilt the installer.

The first change allowed discard requests to pass through the encrypted device. The second gave the tuned log directory the expected SELinux label. I repeated the installation with [Build16.1](Build16.1.md) to determine whether both changes worked without manual intervention.

## Installation and first boot

I ran UTM on an Apple Silicon Mac and used the Mac’s display to operate the installer. QEMU emulated an x86_64 Q35 machine without hardware acceleration. I allocated four cores, 8 GiB of RAM and a 64 GiB disk. I configured a TPM 2.0 device and UEFI with the Secure Boot keys preloaded.

Agama selected the only product. The software page said “No desktops available” and offered the administration and language patterns. With a US keyboard and US English selected, Agama proposed Europe/Berlin. I enabled encryption and selected “Use the TPM”. I accepted the account defaults, which gave the first user administrative privileges through sudo and left root locked.

| Stage | Elapsed time under emulation |
|---|---|
| Download 2,054 packages | About 6 minutes |
| Install the packages | 45–50 minutes |
| Complete the last installer step | 5–14 minutes |
| Boot from disk to the login screen | At most 4 minutes |

The firmware booted the installer again after I selected “Reboot”. Removing the medium let me boot from disk. I later confirmed that the DVD drive preceded Benchtop in the firmware’s boot order. I still need to check the order on physical hardware.

I saw the Technicomp splash screen, reached the login screen without entering a disk password and logged in to GNOME with the Technicomp background. I checked the encryption and unlock policy from inside the running system.

## Branding and package selection

The installer still displayed the openSUSE boot menu and splash screen. Agama’s `fix_bootconfig` selects the GRUB theme named `SLE` or `openSUSE`. The TCBL profile included `grub2-branding-openSUSE` and the image used the openSUSE logos.

I prepared `grub2-branding-tc-benchtop` in benchtop-branding (`3f6b6d2`). I kept the upstream path and theme name so I could use Agama’s scripts unchanged. I adapted `theme.txt` to use the dark background, the Technicomp logo and its blue for the bars. The package copies the fonts from `grub2-branding-openSUSE` at build time.

I added the theme and `distribution-logos-tc-benchtop` to the installer profile in benchtop-installer (`41b9d5f`). At this point I still had to upload the patch to OBS and check the image. I saw the Technicomp theme on the [next installation](Build16.1.md#installation-and-first-boot).

I also saw `rocm-llvm-static` and `cmake-full` installed with the base pattern. I traced the dependencies [below](#authentication-network-and-packages).

## Checks on the installed system

I ran [`vm-diag.sh`](vm-diag.sh) over SSH and compared the [output](../Raw%20Data/Agama%20VM/vm-diag.txt) with the installer settings.

| Component | What I found |
|---|---|
| Boot entry | Secure Boot was enabled. The firmware entry “Technicomp Boot Manager (systemd-boot)” started the system through shim. |
| Kernel command line | The boot entry used a single `root=/dev/mapper/root` and one copy of the options from `90-tcbl.conf`. Agama’s `/etc/kernel/cmdline` still specified `root=/dev/sda2` and repeated `quiet`, `security=selinux` and a splash option. |
| Disk unlock | LUKS2 had one password slot and one TPM slot. The TPM used a systemd-pcrlock policy without a fixed PCR list. The journal recorded “TPM2 token unlocks volume”. |
| Filesystems | The root was read-only (`ro=vfs`). The snapshot contained an `/etc` subvolume. The EFI partition mounted at `/boot` and there was no `/boot/writable`. |
| Snapper | The regular and important limits were `2-10` and `4-10`. Timeline snapshots were off. |
| Repositories | The openSUSE repository service was present. `repo-tcbl` had priority 90 and `autorefresh=1`. |
| Packages | I counted 2,055 installed packages. The system used 15.2 GiB against Agama’s estimate of 10.3 GiB. |
| Desktop files | The installer’s `tc-benchtop-settings-rpm` exclusion worked. I found htop without `htop.desktop`. |
| Other settings | The user belonged to wheel, root was locked, the console font had been written and kexec-tools was installed. |

SELinux was enforcing. I initially found no denials in the journal. The audit log contained 23. Seven for tuned-ppd and three for hwclock writing in `/etc` were enforced. The remaining 13 came from permissive domains for sdbootutil and systemd-pcrlock. My first check also found incorrect or missing labels on `/var/lib/nfs/rpc_pipefs`, `/var/log/plymouth-debug.log` and `/var/tmp/zypp.tmp`.

## Storage, host name and services

### Discard through LUKS

The virtual disk supported discard. Agama wrote a crypttab entry without `discard`, the LUKS device reported no support and Btrfs mounted without `discard=async`. I found no crypttab options in Agama’s storage schema or writer. The kernel option `rd.luks.options=` did not apply to a device already in crypttab.

I [added the option by hand](vm-discard-test.sh) and ran `sdbootutil mkinitrd`. [After a restart](../Raw%20Data/Agama%20VM/vm-discard-after.txt) the LUKS device passed discards, Btrfs selected `discard=async` automatically and the TPM still unlocked the disk.

Changing crypttab after enrollment introduced another problem. The initrd rebuild warned that updating the PCR 15 prediction required the disk password. After reboot, `sdbootutil status` reported that PCR 15 had measured as predicted, but [`sdbootutil-update-predictions.service` failed](../Raw%20Data/Agama%20VM/vm-failed.txt). I had seen no such warning on the first boot. I ran `sdbootutil update-predictions --measure-pcr` and supplied the password. No failed unit remained. That check alone could not establish what would happen on the next boot.

I moved the change into a `postPartitioning` script in `/autoinst.json` in benchtop-installer. It had to run after Agama wrote crypttab and before the initrd build and TPM enrollment. If crypttab did not exist yet, the script would do nothing. I used `lsblk -D` to [check the timing on Build16.1](Build16.1.md#discard-power-profiles-and-time-zone).

### Host name

Agama’s System page left the host name transient. The system called itself `localhost` and Avahi announced `linux-3.local` after two conflicts. I decided to leave the choice to the user in Agama.

### Power profiles

Repeated failures of `tuned-ppd.service` left the VM in the degraded state. Each attempt to open the log failed with `PermissionError: [Errno 13] Permission denied: '/var/log/tuned/tuned-ppd.log'`.

The directory `/var/log/tuned` had the parent’s label, `var_log_t`, although `tuned.log` inside it had `tuned_log_t`. SELinux denied the `tuned_ppd_t` domain permission to write to that directory seven times. The package listed the directory as `%ghost`. RPM therefore left its creation to tuned. Its tmpfiles configuration created only `/run/tuned`.

I checked the expected label with `restorecon -n`. A [September Tumbleweed report](https://forums.opensuse.org/t/tuned-ppd-service-start-error/195986) described the same denial and a successful relabel. It did not identify a bug report. My scan with `restorecon -Rn /` found eight differences, including the tuned directory, `plymouth-debug.log` and runtime files under `/run`.

I [tested a tmpfiles.d entry](vm-tuned-test.sh) for the directory. It restored `tuned_log_t`, and tuned-ppd [started and returned the balanced profile](../Raw%20Data/Agama%20VM/vm-tuned-test.txt). I added `90-tcbl-tuned-log.conf` to tc-benchtop-settings. I still needed to compare the result with silversurfer. The remaining failed unit on the VM was the PCR prediction service described above.

### I/O scheduler

The emulated disk reported itself as rotational. The rotational disk rule in `90-tcbl-iosched.rules` also matched `dm-0`, which has no scheduler, and logged an error at each boot. I limited that rule to `sd*` as in CachyOS (benchtop-settings `3d80b94`). I had yet to push the change.

## Repository and EFI partition

Agama wrote `repo-tcbl.repo` before RPM installed the package’s `%config(noreplace)` file. The resulting file omitted `name`, `gpgcheck` and `gpgkey`. The key was in the RPM database and zypper displayed the alias as the name. The profile accepts a name, but `add_repository` in zypp-agama passed only the alias, URL, priority and autorefresh setting to libzypp.

I checked libzypp at `bbda1de` on December 4. Without a `gpgkey` line it used `<baseurl>/repodata/repomd.xml.key`, the same URL the package supplied. The key renewal tests (bsc#1284494 and bsc#1289557) covered renewal of a trusted key. Both configurations required a new trust decision if the fingerprint changed. The visible difference here was the name in zypper.

At every boot, `bootctl` warned that `/boot/loader/random-seed` was world accessible. Agama mounted the EFI partition with `dmask=0077` and no `fmask` (y2storage, bsc#1250510). The directory mask restricted access to the parent directory. The warning concerned the file mode. I found no corresponding setting in Agama.

## Encryption and boot order

I found PBKDF2 in both LUKS2 slots. The password in slot 0 used 509,016 iterations. The TPM in slot 1 used the 1,000 iterations set by systemd-cryptenroll.

The installer logged `cryptsetup --batch-mode --type luks2 --tries 1 --key-file - -- luksFormat /dev/sda2`. It passed no `--pbkdf` option. On the VM [`cryptsetup --help`](../Raw%20Data/Agama%20VM/vm-cryptsetup.txt) reported “Default PBKDF for LUKS2: pbkdf2”.

Agama’s interface supplied no function and I found an explicit selection in the code only for GRUB 2. The older proposal settings read `pbkd_function`, but the code that prepared the interface configuration did not. I kept `pbkd_function: argon2id` in `tcbl.yaml` for a future Agama release and [checked the result again with Build16.1](Build16.1.md#restart-and-disk-unlock).

The firmware order explained why I had to remove the installation medium. I could not determine whether the emulator imposed that order.

## Authentication, network and packages

At first login I saw `pam_unix(polkit-1:auth): auth could not identify password for [root]` and “Rejected unauthorized PC/SC client”. The `gdm-greeter` session had requested `org.debian.pcsc-lite.access_pcsc`. I initially interpreted the refusal as a problem accessing the smart-card reader.

On December 4 I compared the timing on silversurfer. The refusal occurred in the same second that logind removed the greeter session, eight seconds after the user session began. The action allows access for an active session. The request came as the greeter lost that status. I did not test a physical card.

I enabled sshd to collect the results. I decided to keep it disabled on a fresh installation.

This installation used tc-benchtop-settings 0.1.0-45.1, before the firewall and mDNS changes. The public zone allowed `ssh` and `dhcpv6-client`. Avahi and systemd-resolved both answered mDNS. I found dependencies on Avahi’s client libraries in cups, cups-client, libcups2, ipp-usb, sane-backends, sane-airscan, gvfs-backends, pipewire-modules, pipewire-pulseaudio, samba-client-libs, geoclue2, tinysparql and nss-mdns, among others.

The base pattern required `cmake-full` directly. The dependency on `rocm-llvm-static` came from `rocm-device-libs`.

## TPM policy

The policy bound PCRs 7 and 9. Even before the discard test, the log reported “no component matches the event log” for PCR 4 and omitted it from the policy. On silversurfer the policy included PCR 4. I suspected the VM firmware’s attempt to boot the empty DVD drive first, but I did not establish a cause.

I also checked the eight-value limit in sdbootutil (`77a75dc`). On silversurfer, PCRs 4 and 9 each had eight values, the limit for their components. If a PCR would require more than eight, the log warns that it was “dropped from the policy (PolicyOR)”. The disk can still unlock using the remaining PCRs.
